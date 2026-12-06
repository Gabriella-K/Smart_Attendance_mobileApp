/// A user saved in Firestore at users/{uid}.
class AppUser {
  final String uid;
  final String firstName;  // "Gabriella"
  final String lastName;   // "Ucyeye"
  final String email;
  final String role;       // 'student' or 'lecturer'
  final String? studentId; // only students

  const AppUser({
    required this.uid,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.role,
    this.studentId,
  });

  bool get isLecturer => role == 'lecturer';

  String get fullName => '$firstName $lastName'.trim();

  String get initial => firstName.isEmpty ? '?' : firstName[0].toUpperCase();

  factory AppUser.fromMap(String uid, Map<String, dynamic> map) {
    return AppUser(
      uid: uid,
      firstName: map['firstName'] ?? '',
      lastName: map['lastName'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] ?? 'student',
      studentId: map['studentId'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'firstName': firstName,
      'lastName': lastName,
      'name': fullName, // kept for lists (course report)
      'email': email,
      'role': role,
      if (studentId != null) 'studentId': studentId,
    };
  }
}