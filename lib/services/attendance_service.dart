import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';

import '../core/constants.dart';
import '../core/utils.dart';
import '../models/app_user.dart';
import '../models/check_in.dart';
import '../models/class_session.dart';
import '../models/course.dart';

class CourseStats {
  final int attended;
  final int total;

  const CourseStats(this.attended, this.total);

  int? get percent => total == 0 ? null : (attended * 100 / total).round();
}

class StudentReport {
  final String name;
  final String studentId;
  final CourseStats stats;

  const StudentReport(this.name, this.studentId, this.stats);
}

class AttendanceService {
  final _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _users => _db.collection('users');
  CollectionReference<Map<String, dynamic>> get _courses => _db.collection('courses');
  CollectionReference<Map<String, dynamic>> get _sessions => _db.collection('sessions');
  CollectionReference<Map<String, dynamic>> get _codes => _db.collection('sessionCodes');
  CollectionReference<Map<String, dynamic>> get _checkIns => _db.collection('checkins');
  CollectionReference<Map<String, dynamic>> get _locks => _db.collection('deviceLocks');

  // ───────────── Courses ─────────────

  Future<void> createCourse(String name, AppUser lecturer) async {
    await _courses.add({
      'name': name,
      'code': randomCode(6),
      'lecturerId': lecturer.uid,
      'lecturerName': lecturer.fullName,
      'studentIds': <String>[],
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<String?> joinCourse(String code, AppUser student) async {
    final result = await _courses.where('code', isEqualTo: code.trim().toUpperCase()).limit(1).get();
    if (result.docs.isEmpty) return 'No course found with code "$code".';

    final course = Course.fromMap(result.docs.first.id, result.docs.first.data());
    if (course.studentIds.contains(student.uid)) return 'You are already in ${course.name}.';

    await _courses.doc(course.id).update({
      'studentIds': FieldValue.arrayUnion([student.uid]),
    });
    return null;
  }

  Stream<List<Course>> watchLecturerCourses(String lecturerId) =>
      _courses.where('lecturerId', isEqualTo: lecturerId).snapshots().map(_toCourses);

  Stream<List<Course>> watchStudentCourses(String studentId) =>
      _courses.where('studentIds', arrayContains: studentId).snapshots().map(_toCourses);

  List<Course> _toCourses(QuerySnapshot<Map<String, dynamic>> snap) {
    final list = snap.docs.map((d) => Course.fromMap(d.id, d.data())).toList();
    list.sort((a, b) => a.name.compareTo(b.name));
    return list;
  }

  // ───────────── Sessions (lecturer) ─────────────

  Future<String> startSession(Course course) async {
    final ref = await _sessions.add({
      'courseId': course.id,
      'courseName': course.name,
      'lecturerId': course.lecturerId,
      'startedAt': FieldValue.serverTimestamp(),
      'closedAt': null,
      'isOpen': true,
      'lateAfterMinutes': AppConstants.lateAfterMinutes,
    });
    return ref.id;
  }

  /// New secret code for the QR. The old one stays valid for 10 s (prevCode),
  /// so a student who scanned just before the change is not refused.
  Future<String> showNewCode(String sessionId, String? oldCode) async {
    final code = randomCode(8);
    await _codes.doc(sessionId).set({
      'code': code,
      'prevCode': oldCode ?? code,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return code;
  }

  Future<void> closeSession(String sessionId) => _sessions.doc(sessionId).update({
    'isOpen': false,
    'closedAt': FieldValue.serverTimestamp(),
  });

  Stream<ClassSession> watchSession(String sessionId) =>
      _sessions.doc(sessionId).snapshots().map((d) => ClassSession.fromMap(d.id, d.data()!));

  Stream<List<ClassSession>> watchOpenSessions(String lecturerId) => _sessions
      .where('lecturerId', isEqualTo: lecturerId)
      .where('isOpen', isEqualTo: true)
      .snapshots()
      .map(_toSessions);

  /// Lecturer History: all my sessions, newest first.
  Stream<List<ClassSession>> watchAllSessions(String lecturerId) =>
      _sessions.where('lecturerId', isEqualTo: lecturerId).snapshots().map(_toSessions);

  Stream<List<ClassSession>> watchOpenSessionsForCourses(List<String> courseIds) {
    if (courseIds.isEmpty) return Stream.value(const <ClassSession>[]);
    return _sessions
        .where('courseId', whereIn: courseIds.take(30).toList())
        .where('isOpen', isEqualTo: true)
        .snapshots()
        .map(_toSessions);
  }

  List<ClassSession> _toSessions(QuerySnapshot<Map<String, dynamic>> snap) {
    final list = snap.docs.map((d) => ClassSession.fromMap(d.id, d.data())).toList();
    list.sort((a, b) => (b.startedAt ?? DateTime.now()).compareTo(a.startedAt ?? DateTime.now()));
    return list;
  }

  // ───────────── Check-ins: reading ─────────────

  /// The live list on the lecturer's screen, newest first.
  Stream<List<CheckIn>> watchCheckIns(String sessionId, String lecturerId) => _checkIns
      .where('sessionId', isEqualTo: sessionId)
      .where('lecturerId', isEqualTo: lecturerId) // the rules need this filter
      .snapshots()
      .map(_toCheckIns);

  /// Student History: all my check-ins, newest first.
  Stream<List<CheckIn>> watchMyHistory(String studentId) =>
      _checkIns.where('studentId', isEqualTo: studentId).snapshots().map(_toCheckIns);

  List<CheckIn> _toCheckIns(QuerySnapshot<Map<String, dynamic>> snap) {
    final list = snap.docs.map((d) => CheckIn.fromMap(d.id, d.data())).toList();
    list.sort((a, b) => (b.checkedInAt ?? DateTime.now()).compareTo(a.checkedInAt ?? DateTime.now()));
    return list;
  }

  Stream<DateTime?> watchMyCheckIn(String sessionId, String studentId) {
    return _checkIns.doc('${sessionId}_$studentId').snapshots().map((doc) {
      if (!doc.exists) return null;
      final time = doc.data()?['checkedInAt'] as Timestamp?;
      return time?.toDate() ?? DateTime.now();
    });
  }

  Stream<int> watchCheckInCount(String sessionId, String lecturerId) => _checkIns
      .where('sessionId', isEqualTo: sessionId)
      .where('lecturerId', isEqualTo: lecturerId)
      .snapshots()
      .map((snap) => snap.size);

  // ───────────── Check-in: the student scans ─────────────

  /// Returns null if the student is checked in, otherwise a clear reason.
  /// The same checks run AGAIN in the Firestore rules, so a modified app can't skip them.
  Future<String?> checkIn(String qrText, AppUser student) async {
    // 1. Is this our QR? Format: NDAHARI|sessionId|code
    final parts = qrText.split('|');
    if (parts.length != 3 || parts[0] != 'NDAHARI') {
      return 'This is not a Ndahari attendance code.';
    }
    final sessionId = parts[1];
    final code = parts[2];

    // 2. Is the session still open?
    final sessionDoc = await _sessions.doc(sessionId).get();
    if (!sessionDoc.exists) return 'This class session does not exist.';
    final sessionData = sessionDoc.data()!;
    final session = ClassSession.fromMap(sessionDoc.id, sessionData);
    if (!session.isOpen) return 'The lecturer has already closed this session.';

    // 3. Am I in this course?
    final courseDoc = await _courses.doc(session.courseId).get();
    final studentIds = List<String>.from(courseDoc.data()?['studentIds'] ?? const []);
    if (!studentIds.contains(student.uid)) {
      return 'You are not in ${session.courseName}. Join it with the course code first.';
    }

    // 4. Already checked in? (one check-in per student per session)
    final checkInRef = _checkIns.doc('${sessionId}_${student.uid}');
    if ((await checkInRef.get()).exists) return 'You are already checked in for this class.';

    // 5. Was this phone already used by someone else?
    final deviceId = await getDeviceId();
    final lockRef = _locks.doc('${sessionId}_$deviceId');
    final lock = await lockRef.get();
    if (lock.exists && lock.data()?['studentId'] != student.uid) {
      return 'This phone was already used to check in another student.';
    }

    // 6. Am I on campus?
    final Position position;
    try {
      position = await _getPosition();
    } catch (e) {
      return e.toString().replaceFirst('Exception: ', '');
    }
    final distance = Geolocator.distanceBetween(
      position.latitude,
      position.longitude,
      AppConstants.campusLat,
      AppConstants.campusLng,
    );
    final margin = position.accuracy.clamp(0, 100); // forgive weak GPS (max 100 m)
    if (distance - margin > AppConstants.campusRadiusMeters) {
      return 'You seem to be ${distance.round()} m from campus. Check in from the classroom.';
    }

    // 7. Save the phone lock + the check-in TOGETHER (both succeed or both fail)
    final batch = _db.batch();
    if (!lock.exists) {
      batch.set(lockRef, {'studentId': student.uid, 'sessionId': sessionId, 'deviceId': deviceId});
    }
    batch.set(checkInRef, {
      'sessionId': sessionId,
      'courseId': session.courseId,
      'courseName': session.courseName,
      'lecturerId': session.lecturerId,
      'studentId': student.uid,
      'studentName': student.fullName,
      'studentNumber': student.studentId ?? '',
      'code': code,
      'deviceId': deviceId,
      'lat': position.latitude,
      'lng': position.longitude,
      'sessionStartedAt': sessionData['startedAt'], // exact copy, the rules compare it
      'lateAfterMinutes': session.lateAfterMinutes,
      'checkedInAt': FieldValue.serverTimestamp(),  // server time, the phone clock can't cheat
    });

    try {
      await batch.commit();
      return null;
    } on FirebaseException catch (e) {
      // Everything else was checked above, so a refusal here means the code changed.
      if (e.code == 'permission-denied') {
        return 'This QR code has expired. Scan the code on the screen again.';
      }
      return 'Check-in failed: ${e.message}';
    }
  }

  Future<Position> _getPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw Exception('Turn on location so we can confirm you are on campus.');
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      throw Exception('Allow location access so we can confirm you are on campus.');
    }
    return Geolocator.getCurrentPosition();
  }

  // ───────────── Attendance % ─────────────

  Future<CourseStats> studentStats(String courseId, String studentId) async {
    final sessions = await _sessions.where('courseId', isEqualTo: courseId).get();
    final mine = await _checkIns
        .where('studentId', isEqualTo: studentId)
        .where('courseId', isEqualTo: courseId)
        .get();
    return CourseStats(mine.docs.length, sessions.docs.length);
  }

  Future<List<StudentReport>> courseReport(Course course) async {
    final sessions = await _sessions.where('courseId', isEqualTo: course.id).get();
    final checks = await _checkIns
        .where('courseId', isEqualTo: course.id)
        .where('lecturerId', isEqualTo: course.lecturerId)
        .get();

    final counts = <String, int>{};
    for (final doc in checks.docs) {
      final id = doc.data()['studentId'] as String;
      counts[id] = (counts[id] ?? 0) + 1;
    }

    final reports = <StudentReport>[];
    for (final id in course.studentIds) {
      final user = await _users.doc(id).get();
      final data = user.data() ?? {};
      reports.add(StudentReport(
        data['name'] ?? 'Unknown student',
        data['studentId'] ?? '',
        CourseStats(counts[id] ?? 0, sessions.docs.length),
      ));
    }
    reports.sort((a, b) => (a.stats.percent ?? 101).compareTo(b.stats.percent ?? 101));
    return reports;
  }
}

/// "Export a session list as text" (Go beyond).
String exportSessionText(ClassSession session, List<CheckIn> list) {
  final ordered = list.reversed.toList(); // oldest first
  final late = list.where((c) => c.isLate).length;

  final buffer = StringBuffer()
    ..writeln('${session.courseName} – attendance')
    ..writeln('Date: ${formatDate(session.startedAt)}   Started: ${formatTime(session.startedAt)}')
    ..writeln('Checked in: ${list.length} ($late late)')
    ..writeln();
  for (var i = 0; i < ordered.length; i++) {
    final c = ordered[i];
    final number = c.studentNumber.isEmpty ? '' : ' (${c.studentNumber})';
    buffer.writeln('${i + 1}. ${c.studentName}$number – ${formatTime(c.checkedInAt)} – '
        '${c.isLate ? 'LATE' : 'Present'}');
  }
  return buffer.toString();
}