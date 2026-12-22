
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<User?> get authStateChanges {
    return _auth.authStateChanges();
  }

  User? get currentUser => _auth.currentUser;

  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(
      email: email.trim(),
    );
  }

Future<bool> isAdmin(User user) async {
  final document = await FirebaseFirestore.instance
      .collection('admins')
      .doc(user.uid)
      .get();

  if (!document.exists) return false;

  final data = document.data();

  return data?['role'] == 'admin' &&
      data?['active'] == true &&
      data?['email'] == user.email;
}
}
