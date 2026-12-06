import 'package:cloud_firestore/cloud_firestore.dart';

/// One class meeting, saved at sessions/{id}.
class ClassSession {
  final String id;
  final String courseId;
  final String courseName;
  final String lecturerId;
  final DateTime? startedAt;
  final bool isOpen;
  final int lateAfterMinutes;

  const ClassSession({
    required this.id,
    required this.courseId,
    required this.courseName,
    required this.lecturerId,
    required this.startedAt,
    required this.isOpen,
    required this.lateAfterMinutes,
  });

  /// After this time, a check-in counts as late.
  DateTime? get lateAt => startedAt?.add(Duration(minutes: lateAfterMinutes));

  factory ClassSession.fromMap(String id, Map<String, dynamic> map) {
    return ClassSession(
      id: id,
      courseId: map['courseId'] ?? '',
      courseName: map['courseName'] ?? '',
      lecturerId: map['lecturerId'] ?? '',
      startedAt: (map['startedAt'] as Timestamp?)?.toDate(),
      isOpen: map['isOpen'] ?? false,
      lateAfterMinutes: (map['lateAfterMinutes'] as num?)?.toInt() ?? 10,
    );
  }
}