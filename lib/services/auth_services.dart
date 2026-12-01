import 'package:firebase_auth/firebase_auth.dart';

/// Layanan untuk mengelola autentikasi pengguna menggunakan Firebase Authentication.
class AuthServices {
  final FirebaseAuth _auth;

  AuthServices({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  /// Stream perubahan status autentikasi pengguna.
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Mendapatkan pengguna yang sedang aktif saat ini.
  User? get currentUser => _auth.currentUser;

  /// Mendaftarkan pengguna baru dengan email dan kata sandi.
  Future<UserCredential> registerWithEmailAndPassword(
    String email,
    String password,
  ) async {
    return await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// Masuk dengan email dan kata sandi yang sudah terdaftar.
  Future<UserCredential> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    return await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// Keluar dari sesi autentikasi saat ini.
  Future<void> signOut() async {
    await _auth.signOut();
  }
}
