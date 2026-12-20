import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/models/barang.dart';

/// Repository untuk koleksi `barang` pada Cloud Firestore.
class BarangRepository {
  BarangRepository({FirebaseFirestore? firestore}) : _firestore = firestore;

  final FirebaseFirestore? _firestore;

  FirebaseFirestore get _db => _firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _koleksiBarang =>
      _db.collection('barang');

  /// Mengamati daftar barang secara realtime.
  ///
  /// Jika [jenis] diisi, query memakai `where` sehingga Firestore hanya
  /// mengirim dokumen dengan jenis tersebut. Pengurutan dilakukan di sisi
  /// aplikasi agar tugas ini tidak membutuhkan composite index tambahan
  /// untuk kombinasi `where` dan `orderBy`.
  Stream<List<Barang>> streamBarang({JenisBarang? jenis}) {
    Query<Map<String, dynamic>> query = _koleksiBarang;

    if (jenis != null) {
      query = query.where('jenis', isEqualTo: jenis.nilai);
    }

    return query.snapshots().map((snapshot) {
      final daftar = snapshot.docs.map(Barang.fromFirestore).toList();
      daftar.sort((a, b) => b.dibuatPada.compareTo(a.dibuatPada));
      return daftar;
    });
  }

  /// Menambah dokumen baru dengan ID otomatis dari Firestore.
  Future<void> tambahBarang({
    required String nama,
    required String lokasi,
    required JenisBarang jenis,
    required String pelaporId,
  }) async {
    final barang = Barang(
      id: '',
      nama: nama.trim(),
      lokasi: lokasi.trim(),
      jenis: jenis,
      sudahKembali: false,
      pelaporId: pelaporId,
      dibuatPada: DateTime.now(),
    );

    await _koleksiBarang.add(barang.toMapUntukDokumenBaru());
  }

  /// Mengubah status barang menjadi sudah atau belum kembali.
  Future<void> ubahStatusKembali({
    required String barangId,
    required bool sudahKembali,
  }) {
    return _koleksiBarang.doc(barangId).update(<String, dynamic>{
      'sudahKembali': sudahKembali,
    });
  }

  /// Menghapus dokumen barang berdasarkan ID.
  Future<void> hapusBarang(String barangId) {
    return _koleksiBarang.doc(barangId).delete();
  }
}
