import 'package:firebase_auth/firebase_auth.dart';

/// Repository untuk seluruh operasi Firebase Authentication.
///
/// UI tidak memanggil FirebaseAuth secara langsung. Pemisahan ini membuat
/// kode lebih rapi, mudah diuji, dan pesan error dapat diterjemahkan ke
/// bahasa yang mudah dipahami pengguna.
class AuthRepository {
  AuthRepository({FirebaseAuth? firebaseAuth}) : _firebaseAuth = firebaseAuth;

  final FirebaseAuth? _firebaseAuth;

  FirebaseAuth get _auth => _firebaseAuth ?? FirebaseAuth.instance;

  User? get penggunaSaatIni => _auth.currentUser;

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  Future<void> masuk({required String email, required String password}) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (error) {
      throw AuthException(_pesanError(error));
    }
  }

  Future<void> daftar({required String email, required String password}) async {
    try {
      await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (error) {
      throw AuthException(_pesanError(error));
    }
  }

  Future<void> keluar() => _auth.signOut();

  String _pesanError(FirebaseAuthException error) {
    return switch (error.code) {
      'invalid-email' =>
        'Format email belum benar. Periksa kembali email Anda.',
      'user-disabled' =>
        'Akun ini telah dinonaktifkan. Hubungi pengelola kampus untuk bantuan.',
      'user-not-found' ||
      'invalid-credential' ||
      'wrong-password' =>
        'Email atau kata sandi salah. Periksa kembali, atau daftar jika belum memiliki akun.',
      'email-already-in-use' =>
        'Email ini sudah terdaftar. Silakan masuk menggunakan email tersebut.',
      'weak-password' =>
        'Kata sandi terlalu lemah. Gunakan minimal 6 karakter, lebih baik gabungan huruf dan angka.',
      'operation-not-allowed' =>
        'Metode masuk Email/Password belum diaktifkan di Firebase Console.',
      'network-request-failed' =>
        'Koneksi internet bermasalah. Periksa koneksi Anda lalu coba lagi.',
      'too-many-requests' =>
        'Terlalu banyak percobaan. Tunggu beberapa saat lalu coba lagi.',
      _ => 'Terjadi kendala saat memproses akun. Silakan coba lagi.',
    };
  }
}

/// Error autentikasi dengan pesan yang aman ditampilkan ke pengguna.
class AuthException implements Exception {
  const AuthException(this.pesan);

  final String pesan;

  @override
  String toString() => pesan;
}
