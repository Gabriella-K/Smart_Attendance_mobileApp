import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';

/// Everything about accounts. Screens call these; they never talk to Firebase directly.
class AuthService {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  Future<AppUser> signUp({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String role,
    String? studentId,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);

    final user = AppUser(
      uid: cred.user!.uid,
      firstName: firstName,
      lastName: lastName,
      email: email,
      role: role,
      studentId: studentId,
    );
    await _db.collection('users').doc(user.uid).set({
      ...user.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
    return user;
  }

  Future<AppUser> logIn(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(email: email, password: password);
    final profile = await getProfile(cred.user!.uid);
    if (profile == null) throw Exception('No profile found for this account.');
    return profile;
  }

  Future<AppUser?> getProfile(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    return AppUser.fromMap(doc.id, doc.data()!);
  }

  /// Who is logged in right now? Waits for Firebase to restore a saved login.
  Future<AppUser?> currentUser() async {
    final user = await _auth.authStateChanges().first;
    if (user == null) return null;
    return getProfile(user.uid);
  }

  Future<void> resetPassword(String email) => _auth.sendPasswordResetEmail(email: email);

  Future<void> logOut() => _auth.signOut();
}

/// Turns Firebase error codes into sentences a person understands.
String authErrorMessage(Object e) {
  if (e is FirebaseAuthException) {
    switch (e.code) {
      case 'invalid-email':
        return 'That email address doesn\'t look right.';
      case 'email-already-in-use':
        return 'An account already exists with this email. Try logging in.';
      case 'weak-password':
        return 'Your password needs at least 6 characters.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Wrong email or password.';
      case 'too-many-requests':
        return 'Too many attempts. Wait a minute and try again.';
      case 'network-request-failed':
        return 'No internet connection.';
      case 'operation-not-allowed':
        return 'Sign-up is not available right now. Please contact the admin.';
    }
    return e.message ?? 'Something went wrong. Please try again.';
  }
  return 'Something went wrong. Please try again.';
}