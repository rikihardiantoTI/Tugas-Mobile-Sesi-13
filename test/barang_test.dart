import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nusa_temu/domain/models/barang.dart';

void main() {
  group('JenisBarang', () {
    test('mengubah nilai Firestore menjadi enum yang benar', () {
      expect(JenisBarang.dariNilai('hilang'), JenisBarang.hilang);
      expect(JenisBarang.dariNilai('ditemukan'), JenisBarang.ditemukan);
    });

    test('nilai tidak dikenal memakai hilang sebagai cadangan', () {
      expect(JenisBarang.dariNilai('lainnya'), JenisBarang.hilang);
      expect(JenisBarang.dariNilai(null), JenisBarang.hilang);
    });
  });

  group('Barang', () {
    test('membuat map dokumen baru dengan server timestamp', () {
      final barang = Barang(
        id: '',
        nama: '  Dompet cokelat  ',
        lokasi: '  Perpustakaan lantai 2  ',
        jenis: JenisBarang.ditemukan,
        sudahKembali: false,
        pelaporId: 'uid-pelapor',
        dibuatPada: DateTime(2026, 12, 20),
      );

      final map = barang.toMapUntukDokumenBaru();

      expect(map['nama'], 'Dompet cokelat');
      expect(map['lokasi'], 'Perpustakaan lantai 2');
      expect(map['jenis'], 'ditemukan');
      expect(map['sudahKembali'], isFalse);
      expect(map['pelaporId'], 'uid-pelapor');
      expect(map['dibuatPada'], isA<FieldValue>());
    });

    test('copyWith hanya mengubah status kembali', () {
      final awal = Barang(
        id: 'barang-1',
        nama: 'Kunci motor',
        lokasi: 'Parkiran B',
        jenis: JenisBarang.hilang,
        sudahKembali: false,
        pelaporId: 'uid-pelapor',
        dibuatPada: DateTime(2026, 12, 20),
      );

      final berubah = awal.copyWith(sudahKembali: true);

      expect(berubah.sudahKembali, isTrue);
      expect(berubah.nama, awal.nama);
      expect(berubah.pelaporId, awal.pelaporId);
    });
  });
}
