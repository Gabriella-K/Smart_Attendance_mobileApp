import 'package:cloud_firestore/cloud_firestore.dart';

/// One student present at one class, saved at checkins/{sessionId}_{studentUid}.
class CheckIn {
  final String id;
  final String sessionId;
  final String courseId;
  final String courseName;
  final String studentId;     // Firebase uid
  final String studentName;
  final String studentNumber; // "27673"
  final DateTime? checkedInAt;     // server time
  final DateTime? sessionStartedAt;
  final int lateAfterMinutes;

  const CheckIn({
    required this.id,
    required this.sessionId,
    required this.courseId,
    required this.courseName,
    required this.studentId,
    required this.studentName,
    required this.studentNumber,
    required this.checkedInAt,
    required this.sessionStartedAt,
    required this.lateAfterMinutes,
  });

  /// Late = checked in more than [lateAfterMinutes] after the session started.
  bool get isLate {
    final time = checkedInAt;
    final start = sessionStartedAt;
    if (time == null || start == null) return false;
    return time.isAfter(start.add(Duration(minutes: lateAfterMinutes)));
  }

  factory CheckIn.fromMap(String id, Map<String, dynamic> map) {
    return CheckIn(
      id: id,
      sessionId: map['sessionId'] ?? '',
      courseId: map['courseId'] ?? '',
      courseName: map['courseName'] ?? '',
      studentId: map['studentId'] ?? '',
      studentName: map['studentName'] ?? '',
      studentNumber: map['studentNumber'] ?? '',
      checkedInAt: (map['checkedInAt'] as Timestamp?)?.toDate(),
      sessionStartedAt: (map['sessionStartedAt'] as Timestamp?)?.toDate(),
      lateAfterMinutes: (map['lateAfterMinutes'] as num?)?.toInt() ?? 10,
    );
  }
}