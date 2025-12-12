// lib/src/auth/auth_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// LOGIN USER DAN KEMBALIKAN ROLE
  Future<String> loginUser(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = credential.user!.uid;

      final doc = await _firestore.collection('users').doc(uid).get();
      if (!doc.exists) {
        throw Exception('Data pengguna tidak ditemukan di Firestore!');
      }

      final role = doc['role'] ?? 'user';
      return role as String;
    } on FirebaseAuthException catch (e) {
      throw Exception(e.message ?? 'Terjadi kesalahan saat login');
    }
  }

  /// REGISTER USER BARU – default role = user
  Future<void> registerUser(String email, String password) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = credential.user!.uid;

      // Simpan role & email ke Firestore
      await _firestore.collection('users').doc(uid).set({
        'email': email,
        'role': 'user',
        'createdAt': FieldValue.serverTimestamp(),
      });

      // (Opsional) Kirim email verifikasi
      await credential.user!.sendEmailVerification();
    } on FirebaseAuthException catch (e) {
      throw Exception(e.message ?? 'Gagal registrasi');
    }
  }

  /// DAPATKAN ROLE USER YANG SEDANG LOGIN (untuk AuthGate)
  Future<String?> getCurrentUserRole() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    final doc = await _firestore.collection('users').doc(user.uid).get();
    if (!doc.exists) return null;

    return (doc['role'] ?? 'user') as String;
  }

  /// KIRIM EMAIL RESET PASSWORD
  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw Exception(e.message ?? 'Gagal mengirim email reset password');
    }
  }

  /// LOGOUT
  Future<void> logout() async {
    await _auth.signOut();
  }
}
