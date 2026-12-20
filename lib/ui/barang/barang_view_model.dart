import 'package:flutter/foundation.dart';

import '../../data/repositories/barang_repository.dart';
import '../../domain/models/barang.dart';

/// Pilihan filter pada halaman daftar barang.
enum FilterBarang {
  semua('Semua', null),
  hilang('Hilang', JenisBarang.hilang),
  ditemukan('Ditemukan', JenisBarang.ditemukan);

  const FilterBarang(this.label, this.jenis);

  final String label;
  final JenisBarang? jenis;
}

/// ViewModel halaman daftar barang.
///
/// ViewModel menyimpan keadaan UI (filter dan pencarian) dan meneruskan
/// operasi data ke [BarangRepository]. Widget hanya bertugas menampilkan
/// keadaan dan mengirim aksi pengguna.
class BarangViewModel extends ChangeNotifier {
  BarangViewModel({required BarangRepository repository})
      : _repository = repository;

  final BarangRepository _repository;

  FilterBarang _filter = FilterBarang.semua;
  String _kataKunci = '';
  Stream<List<Barang>>? _streamBarang;
  FilterBarang? _filterStreamTerakhir;

  FilterBarang get filter => _filter;
  String get kataKunci => _kataKunci;

  /// Stream dibuat ulang hanya ketika filter berubah, bukan setiap kali
  /// widget dibangun ulang.
  Stream<List<Barang>> get streamBarang {
    if (_streamBarang == null || _filterStreamTerakhir != _filter) {
      _filterStreamTerakhir = _filter;
      _streamBarang = _repository.streamBarang(jenis: _filter.jenis);
    }
    return _streamBarang!;
  }

  void gantiFilter(FilterBarang filterBaru) {
    if (_filter == filterBaru) {
      return;
    }
    _filter = filterBaru;
    notifyListeners();
  }

  void gantiKataKunci(String nilai) {
    final kataKunciBaru = nilai.trim().toLowerCase();
    if (_kataKunci == kataKunciBaru) {
      return;
    }
    _kataKunci = kataKunciBaru;
    notifyListeners();
  }

  /// Pencarian dilakukan pada data yang sudah diterima dari stream,
  /// sehingga tidak menambah query atau biaya baca Firestore.
  List<Barang> saringDenganKataKunci(List<Barang> daftar) {
    if (_kataKunci.isEmpty) {
      return daftar;
    }

    return daftar.where((barang) {
      return barang.nama.toLowerCase().contains(_kataKunci) ||
          barang.lokasi.toLowerCase().contains(_kataKunci);
    }).toList();
  }

  Future<void> ubahStatusKembali(Barang barang) {
    return _repository.ubahStatusKembali(
      barangId: barang.id,
      sudahKembali: !barang.sudahKembali,
    );
  }

  Future<void> hapusBarang(Barang barang) {
    return _repository.hapusBarang(barang.id);
  }
}
