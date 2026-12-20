import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nusa_temu/data/repositories/auth_repository.dart';
import 'package:nusa_temu/ui/auth/login_screen.dart';

class _AuthRepositoryPalsu extends AuthRepository {
  int jumlahMasuk = 0;
  int jumlahDaftar = 0;

  @override
  Future<void> masuk({required String email, required String password}) async {
    jumlahMasuk++;
  }

  @override
  Future<void> daftar({required String email, required String password}) async {
    jumlahDaftar++;
  }
}

void main() {
  testWidgets('form login menampilkan validasi email dan kata sandi', (
    tester,
  ) async {
    final repository = _AuthRepositoryPalsu();

    await tester.pumpWidget(
      MaterialApp(home: LoginScreen(authRepository: repository)),
    );

    await tester.ensureVisible(find.text('Masuk ke NusaTemu'));
    await tester.tap(find.text('Masuk ke NusaTemu'));
    await tester.pump();

    expect(find.text('Email wajib diisi.'), findsOneWidget);
    expect(find.text('Kata sandi wajib diisi.'), findsOneWidget);
    expect(repository.jumlahMasuk, 0);
  });

  testWidgets('form login memanggil repository saat data valid', (
    tester,
  ) async {
    final repository = _AuthRepositoryPalsu();

    await tester.pumpWidget(
      MaterialApp(home: LoginScreen(authRepository: repository)),
    );

    await tester.enterText(
      find.byType(TextFormField).first,
      'riki@kampus.ac.id',
    );
    await tester.enterText(find.byType(TextFormField).last, 'rahasia123');

    await tester.ensureVisible(find.text('Masuk ke NusaTemu'));
    await tester.tap(find.text('Masuk ke NusaTemu'));
    await tester.pump();

    expect(repository.jumlahMasuk, 1);
    expect(repository.jumlahDaftar, 0);
  });
}
