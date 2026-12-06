/// A course, saved at courses/{id}.
/// Students join with [code]; their uids are stored in [studentIds].
class Course {
  final String id;
  final String name;
  final String code;
  final String lecturerId;
  final String lecturerName;
  final List<String> studentIds;

  const Course({
    required this.id,
    required this.name,
    required this.code,
    required this.lecturerId,
    required this.lecturerName,
    required this.studentIds,
  });

  factory Course.fromMap(String id, Map<String, dynamic> map) {
    return Course(
      id: id,
      name: map['name'] ?? '',
      code: map['code'] ?? '',
      lecturerId: map['lecturerId'] ?? '',
      lecturerName: map['lecturerName'] ?? '',
      studentIds: List<String>.from(map['studentIds'] ?? const []),
    );
  }
}