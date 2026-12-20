import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/barang_repository.dart';
import '../barang/daftar_barang_screen.dart';
import 'login_screen.dart';

/// Pintu utama aplikasi.
///
/// `authStateChanges()` memancarkan pengguna saat ini ketika aplikasi
/// dibuka, lalu memancarkan nilai baru setiap kali pengguna masuk atau
/// keluar. Karena itu, perpindahan halaman terjadi otomatis tanpa perlu
/// navigasi manual setelah login berhasil.
class AuthGate extends StatelessWidget {
  const AuthGate({
    super.key,
    required this.authRepository,
    required this.barangRepository,
  });

  final AuthRepository authRepository;
  final BarangRepository barangRepository;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: authRepository.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _LayarMemuat();
        }

        if (snapshot.hasError) {
          return _LayarErrorAuth(
            pesan: 'Sesi masuk tidak dapat diperiksa. '
                'Periksa koneksi internet Anda lalu buka kembali aplikasi.',
          );
        }

        final pengguna = snapshot.data;
        if (pengguna == null) {
          return LoginScreen(authRepository: authRepository);
        }

        return DaftarBarangScreen(
          pengguna: pengguna,
          authRepository: authRepository,
          barangRepository: barangRepository,
        );
      },
    );
  }
}

class _LayarMemuat extends StatelessWidget {
  const _LayarMemuat();

  @override
  Widget build(BuildContext context) {
    final warna = Theme.of(context).colorScheme;

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: const Color(0xFF6C4CF1),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFF17213B), width: 2.5),
                boxShadow: const [
                  BoxShadow(color: Color(0xFF17213B), offset: Offset(0, 6)),
                ],
              ),
              child: Icon(
                Icons.travel_explore_rounded,
                color: Colors.white,
                size: 42,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'NusaTemu',
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.4),
            ),
            const SizedBox(height: 8),
            Text(
              'Memeriksa sesi masuk Anda...',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: warna.onSurfaceVariant),
            ),
            const SizedBox(height: 24),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}

class _LayarErrorAuth extends StatelessWidget {
  const _LayarErrorAuth({required this.pesan});

  final String pesan;

  @override
  Widget build(BuildContext context) {
    final warna = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.cloud_off_rounded, size: 64, color: warna.error),
                const SizedBox(height: 18),
                Text(
                  'Tidak dapat terhubung',
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                Text(
                  pesan,
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .bodyLarge
                      ?.copyWith(color: warna.onSurfaceVariant, height: 1.45),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
