import 'package:cloud_firestore/cloud_firestore.dart';

/// Jenis laporan barang pada aplikasi NusaTemu.
enum JenisBarang {
  hilang('hilang', 'Hilang'),
  ditemukan('ditemukan', 'Ditemukan');

  const JenisBarang(this.nilai, this.label);

  /// Nilai yang disimpan di Cloud Firestore.
  final String nilai;

  /// Label yang ditampilkan kepada pengguna.
  final String label;

  static JenisBarang dariNilai(String? nilai) {
    return JenisBarang.values.firstWhere(
      (jenis) => jenis.nilai == nilai,
      orElse: () => JenisBarang.hilang,
    );
  }
}

/// Model satu dokumen pada koleksi `barang` di Cloud Firestore.
class Barang {
  const Barang({
    required this.id,
    required this.nama,
    required this.lokasi,
    required this.jenis,
    required this.sudahKembali,
    required this.pelaporId,
    required this.dibuatPada,
  });

  final String id;
  final String nama;
  final String lokasi;
  final JenisBarang jenis;
  final bool sudahKembali;
  final String pelaporId;
  final DateTime dibuatPada;

  factory Barang.fromFirestore(DocumentSnapshot<Map<String, dynamic>> dokumen) {
    final data = dokumen.data() ?? <String, dynamic>{};
    final timestamp = data['dibuatPada'];

    return Barang(
      id: dokumen.id,
      nama: (data['nama'] as String?)?.trim() ?? 'Barang tanpa nama',
      lokasi: (data['lokasi'] as String?)?.trim() ?? 'Lokasi tidak diketahui',
      jenis: JenisBarang.dariNilai(data['jenis'] as String?),
      sudahKembali: data['sudahKembali'] as bool? ?? false,
      pelaporId: data['pelaporId'] as String? ?? '',
      // Saat dokumen baru ditulis, serverTimestamp dapat sesaat bernilai
      // null pada snapshot lokal. Waktu perangkat dipakai sebagai cadangan
      // agar UI tetap dapat menampilkan laporan tersebut.
      dibuatPada: timestamp is Timestamp ? timestamp.toDate() : DateTime.now(),
    );
  }

  /// Data untuk dokumen baru. `dibuatPada` memakai waktu server Firebase
  /// agar urutan laporan konsisten di semua perangkat.
  Map<String, dynamic> toMapUntukDokumenBaru() {
    return <String, dynamic>{
      'nama': nama.trim(),
      'lokasi': lokasi.trim(),
      'jenis': jenis.nilai,
      'sudahKembali': sudahKembali,
      'pelaporId': pelaporId,
      'dibuatPada': FieldValue.serverTimestamp(),
    };
  }

  Barang copyWith({
    String? id,
    String? nama,
    String? lokasi,
    JenisBarang? jenis,
    bool? sudahKembali,
    String? pelaporId,
    DateTime? dibuatPada,
  }) {
    return Barang(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      lokasi: lokasi ?? this.lokasi,
      jenis: jenis ?? this.jenis,
      sudahKembali: sudahKembali ?? this.sudahKembali,
      pelaporId: pelaporId ?? this.pelaporId,
      dibuatPada: dibuatPada ?? this.dibuatPada,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Barang &&
            runtimeType == other.runtimeType &&
            id == other.id &&
            nama == other.nama &&
            lokasi == other.lokasi &&
            jenis == other.jenis &&
            sudahKembali == other.sudahKembali &&
            pelaporId == other.pelaporId &&
            dibuatPada == other.dibuatPada;
  }

  @override
  int get hashCode =>
      Object.hash(id, nama, lokasi, jenis, sudahKembali, pelaporId, dibuatPada);
}
