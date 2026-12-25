import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  static final _auth = FirebaseAuth.instance;

  static Stream<User?> get userChanges => _auth.authStateChanges();

  static Future<void> register(
      String name, String email, String password) async {
    final result = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await result.user!.updateDisplayName(name);
    await _saveProfile(result.user!, name);
  }

  static Future<void> login(String email, String password) async {
    final result = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    await _saveProfile(result.user!, result.user!.displayName ?? '');
  }

  // Creates the profile only if it does not exist yet
  static Future<void> _saveProfile(User user, String name) async {
    final doc = FirebaseFirestore.instance.collection('users').doc(user.uid);
    if ((await doc.get()).exists) return;
    await doc.set({
      'name': name,
      'email': user.email,
      'role': 'customer',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<void> logout() => _auth.signOut();
}