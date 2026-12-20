import 'dart:math' as math;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';

import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/barang_repository.dart';
import '../../domain/models/barang.dart';
import 'barang_view_model.dart';
import 'tambah_barang_screen.dart';

const _tinta = Color(0xFF17213B);
const _koral = Color(0xFFFF5A5F);
const _kuning = Color(0xFFFFC531);
const _langit = Color(0xFF35B6FF);
const _mint = Color(0xFF2ED3A3);
const _ungu = Color(0xFF6C4CF1);
const _pink = Color(0xFFFF7AC8);

/// Halaman utama berisi daftar barang hilang dan barang temuan.
///
/// Daftar diperbarui secara realtime melalui `snapshots()` dari Firestore
/// dan ditampilkan dengan `StreamBuilder`.
class DaftarBarangScreen extends StatefulWidget {
  const DaftarBarangScreen({
    super.key,
    required this.pengguna,
    required this.authRepository,
    required this.barangRepository,
  });

  final User pengguna;
  final AuthRepository authRepository;
  final BarangRepository barangRepository;

  @override
  State<DaftarBarangScreen> createState() => _DaftarBarangScreenState();
}

class _DaftarBarangScreenState extends State<DaftarBarangScreen>
    with SingleTickerProviderStateMixin {
  late final BarangViewModel _viewModel;
  final _pencarianController = TextEditingController();
  late final AnimationController _pengendaliDenyut;

  @override
  void initState() {
    super.initState();
    _viewModel = BarangViewModel(repository: widget.barangRepository);
    _pengendaliDenyut = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pengendaliDenyut.dispose();
    _pencarianController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _bukaTambahBarang() async {
    final berhasil = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => TambahBarangScreen(
          pelaporId: widget.pengguna.uid,
          barangRepository: widget.barangRepository,
        ),
      ),
    );

    if (berhasil == true && mounted) {
      _tampilkanPesan('Laporan barang berhasil diterbitkan.');
    }
  }

  Future<void> _konfirmasiKeluar() async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: const Icon(Icons.logout_rounded),
          title: const Text('Keluar dari NusaTemu?'),
          content: const Text(
            'Anda harus masuk kembali untuk melihat dan membuat laporan barang.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );

    if (yakin == true) {
      await widget.authRepository.keluar();
      // AuthGate otomatis kembali ke Login Screen.
    }
  }

  Future<void> _ubahStatus(Barang barang) async {
    HapticFeedback.mediumImpact();
    try {
      await _viewModel.ubahStatusKembali(barang);
      if (!mounted) return;
      _tampilkanPesan(
        barang.sudahKembali
            ? 'Status dikembalikan menjadi belum kembali.'
            : 'Barang ditandai sudah kembali ke pemiliknya.',
      );
    } catch (_) {
      if (!mounted) return;
      _tampilkanPesan(
        'Status tidak dapat diubah. Periksa koneksi dan izin akun Anda.',
        error: true,
      );
    }
  }

  Future<void> _konfirmasiHapus(Barang barang) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final warna = Theme.of(dialogContext).colorScheme;
        return AlertDialog(
          icon: Icon(Icons.delete_outline_rounded, color: warna.error),
          title: const Text('Hapus laporan ini?'),
          content: Text(
            'Laporan “${barang.nama}” akan dihapus permanen dari daftar barang.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Batal'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: warna.error,
                foregroundColor: warna.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (yakin != true) {
      return;
    }

    try {
      await _viewModel.hapusBarang(barang);
      if (!mounted) return;
      _tampilkanPesan('Laporan barang berhasil dihapus.');
    } catch (_) {
      if (!mounted) return;
      _tampilkanPesan(
        'Laporan tidak dapat dihapus. Periksa koneksi dan izin akun Anda.',
        error: true,
      );
    }
  }

  void _tampilkanPesan(String pesan, {bool error = false}) {
    final warna = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(pesan),
          backgroundColor: error ? warna.error : null,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final warna = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _viewModel,
          builder: (context, _) {
            return StreamBuilder<List<Barang>>(
              stream: _viewModel.streamBarang,
              builder: (context, snapshot) {
                final semuaBarang = snapshot.data ?? const <Barang>[];
                final daftarTampil = _viewModel.saringDenganKataKunci(
                  semuaBarang,
                );

                return CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: _KepalaDaftar(
                        email: widget.pengguna.email ?? 'Pengguna NusaTemu',
                        onKeluar: _konfirmasiKeluar,
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _RingkasanDaftar(
                              total: semuaBarang.length,
                              belumKembali: semuaBarang
                                  .where((barang) => !barang.sudahKembali)
                                  .length,
                              sudahKembali: semuaBarang
                                  .where((barang) => barang.sudahKembali)
                                  .length,
                              memuat: snapshot.connectionState ==
                                      ConnectionState.waiting &&
                                  !snapshot.hasData,
                            ),
                            const SizedBox(height: 18),
                            SearchBar(
                              controller: _pencarianController,
                              hintText: 'Cari nama barang atau lokasi...',
                              leading: const Icon(Icons.search_rounded),
                              trailing: [
                                if (_pencarianController.text.isNotEmpty)
                                  IconButton(
                                    tooltip: 'Bersihkan pencarian',
                                    onPressed: () {
                                      _pencarianController.clear();
                                      _viewModel.gantiKataKunci('');
                                    },
                                    icon: const Icon(Icons.close_rounded),
                                  ),
                              ],
                              onChanged: _viewModel.gantiKataKunci,
                              elevation: const WidgetStatePropertyAll(0),
                              backgroundColor: WidgetStatePropertyAll(
                                warna.surface,
                              ),
                              side: WidgetStatePropertyAll(
                                BorderSide(color: warna.outlineVariant),
                              ),
                              shape: WidgetStatePropertyAll(
                                RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            _FilterAnimasi(
                              filterAktif: _viewModel.filter,
                              onGanti: (filter) {
                                HapticFeedback.selectionClick();
                                _viewModel.gantiFilter(filter);
                              },
                            ),
                            const SizedBox(height: 20),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    _judulDaftar(_viewModel.filter),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: -0.3,
                                        ),
                                  ),
                                ),
                                _LencanaRealtime(),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Daftar berubah otomatis ketika ada laporan baru dari perangkat lain.',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(color: warna.onSurfaceVariant),
                            ),
                            const SizedBox(height: 14),
                          ],
                        ),
                      ),
                    ),
                    _isiDaftar(snapshot: snapshot, daftarTampil: daftarTampil),
                    const SliverToBoxAdapter(child: SizedBox(height: 96)),
                  ],
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: AnimatedBuilder(
        animation: _pengendaliDenyut,
        builder: (context, anak) {
          final skala = 1 + math.sin(_pengendaliDenyut.value * math.pi) * 0.035;
          return Transform.scale(scale: skala, child: anak);
        },
        child: FloatingActionButton.extended(
          onPressed: () {
            HapticFeedback.lightImpact();
            _bukaTambahBarang();
          },
          icon: const Icon(Icons.add_rounded),
          label: const Text('Buat laporan'),
        ),
      ),
    );
  }

  String _judulDaftar(FilterBarang filter) {
    return switch (filter) {
      FilterBarang.semua => 'Semua laporan',
      FilterBarang.hilang => 'Barang hilang',
      FilterBarang.ditemukan => 'Barang ditemukan',
    };
  }

  Widget _isiDaftar({
    required AsyncSnapshot<List<Barang>> snapshot,
    required List<Barang> daftarTampil,
  }) {
    if (snapshot.hasError) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: _KeadaanKosong(
          icon: Icons.cloud_off_rounded,
          judul: 'Daftar barang tidak dapat dimuat',
          pesan:
              'Periksa koneksi internet, konfigurasi Firebase, dan Security Rules Firestore Anda.',
        ),
      );
    }

    if (snapshot.connectionState == ConnectionState.waiting &&
        !snapshot.hasData) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (daftarTampil.isEmpty) {
      final sedangMencari = _viewModel.kataKunci.isNotEmpty;
      return SliverFillRemaining(
        hasScrollBody: false,
        child: _KeadaanKosong(
          icon: sedangMencari
              ? Icons.search_off_rounded
              : Icons.inventory_2_outlined,
          judul: sedangMencari
              ? 'Tidak ada hasil pencarian'
              : 'Belum ada laporan barang',
          pesan: sedangMencari
              ? 'Coba gunakan nama barang atau lokasi yang berbeda.'
              : 'Jadilah yang pertama mengumumkan barang hilang atau barang temuan di kampus.',
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverList.separated(
        itemCount: daftarTampil.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final barang = daftarTampil[index];
          final milikSendiri = barang.pelaporId == widget.pengguna.uid;

          return _AnimasiKartu(
            indeks: index,
            child: _KartuBarang(
              barang: barang,
              milikSendiri: milikSendiri,
              onUbahStatus: milikSendiri ? () => _ubahStatus(barang) : null,
              onHapus: milikSendiri ? () => _konfirmasiHapus(barang) : null,
            ),
          );
        },
      ),
    );
  }
}

class _KepalaDaftar extends StatelessWidget {
  const _KepalaDaftar({required this.email, required this.onKeluar});

  final String email;
  final VoidCallback onKeluar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final warna = tema.colorScheme;
    final inisial = email.trim().isEmpty ? 'N' : email.trim()[0].toUpperCase();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: _ungu,
              borderRadius: BorderRadius.circular(17),
              border: Border.all(color: _tinta, width: 2.5),
              boxShadow: const [BoxShadow(color: _tinta, offset: Offset(0, 4))],
            ),
            child: Icon(
              Icons.travel_explore_rounded,
              color: Colors.white,
              size: 30,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'NusaTemu',
                  style: tema.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                  ),
                ),
                Text(
                  'Papan barang hilang dan temuan kampus',
                  style: tema.textTheme.bodyMedium?.copyWith(
                    color: warna.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          CircleAvatar(
            radius: 21,
            backgroundColor: _kuning,
            foregroundColor: _tinta,
            child: Text(
              inisial,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(width: 6),
          IconButton.filledTonal(
            tooltip: 'Keluar',
            onPressed: onKeluar,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
    );
  }
}

class _RingkasanDaftar extends StatelessWidget {
  const _RingkasanDaftar({
    required this.total,
    required this.belumKembali,
    required this.sudahKembali,
    required this.memuat,
  });

  final int total;
  final int belumKembali;
  final int sudahKembali;
  final bool memuat;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _ungu,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: _tinta, width: 2.5),
        boxShadow: const [BoxShadow(color: _tinta, offset: Offset(0, 6))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.campaign_rounded, color: _kuning, size: 28),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  'Bantu barang kembali ke pemiliknya',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 19,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Periksa laporan terbaru, cocokkan lokasi, lalu tandai barang yang sudah kembali.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.9),
                  height: 1.4,
                ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _AngkaRingkasan(
                  label: 'Laporan',
                  nilai: memuat ? '...' : '$total',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _AngkaRingkasan(
                  label: 'Belum kembali',
                  nilai: memuat ? '...' : '$belumKembali',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _AngkaRingkasan(
                  label: 'Sudah kembali',
                  nilai: memuat ? '...' : '$sudahKembali',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AngkaRingkasan extends StatelessWidget {
  const _AngkaRingkasan({required this.label, required this.nilai});

  final String label;
  final String nilai;

  @override
  Widget build(BuildContext context) {
    final warnaTile = switch (label) {
      'Laporan' => _kuning,
      'Belum kembali' => _pink,
      _ => _mint,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: warnaTile,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _tinta, width: 2),
      ),
      child: Column(
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: double.tryParse(nilai) ?? 0),
            duration: const Duration(milliseconds: 650),
            curve: Curves.easeOutBack,
            builder: (context, angka, _) {
              return Text(
                nilai == '...' ? nilai : angka.round().toString(),
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(color: _tinta, fontWeight: FontWeight.w900),
              );
            },
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}

class _LencanaRealtime extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final warna = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: warna.secondaryContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: warna.secondary,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 7),
          Text(
            'Realtime',
            style: TextStyle(
              color: warna.onSecondaryContainer,
              fontWeight: FontWeight.w800,
              fontSize: 12.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _KartuBarang extends StatelessWidget {
  const _KartuBarang({
    required this.barang,
    required this.milikSendiri,
    required this.onUbahStatus,
    required this.onHapus,
  });

  final Barang barang;
  final bool milikSendiri;
  final VoidCallback? onUbahStatus;
  final VoidCallback? onHapus;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final warna = tema.colorScheme;
    final hilang = barang.jenis == JenisBarang.hilang;

    final warnaJenisLatar =
        hilang ? warna.errorContainer : warna.secondaryContainer;
    final warnaJenisTeks =
        hilang ? warna.onErrorContainer : warna.onSecondaryContainer;

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: warna.surface,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: Theme.of(context).brightness == Brightness.dark
              ? warna.outline
              : _tinta,
          width: 2.2,
        ),
        boxShadow: [
          BoxShadow(color: hilang ? _koral : _mint, offset: const Offset(0, 5)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Transform.rotate(
                angle: hilang ? -0.07 : 0.07,
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: hilang ? _koral : _mint,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: _tinta, width: 2),
                    boxShadow: const [
                      BoxShadow(color: _tinta, offset: Offset(0, 3)),
                    ],
                  ),
                  child: Icon(
                    hilang
                        ? Icons.search_off_rounded
                        : Icons.inventory_2_outlined,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      barang.nama,
                      style: tema.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.place_outlined,
                          size: 18,
                          color: warna.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            barang.lokasi,
                            style: tema.textTheme.bodyMedium?.copyWith(
                              color: warna.onSurfaceVariant,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _LencanaStatus(sudahKembali: barang.sudahKembali),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _ChipInfo(
                icon: hilang
                    ? Icons.help_outline_rounded
                    : Icons.check_circle_outline_rounded,
                teks: barang.jenis.label,
                warnaLatar: warnaJenisLatar,
                warnaTeks: warnaJenisTeks,
              ),
              _ChipInfo(
                icon: Icons.schedule_rounded,
                teks: _waktuRelatif(barang.dibuatPada),
                warnaLatar: warna.surfaceContainerHighest,
                warnaTeks: warna.onSurfaceVariant,
              ),
              _ChipInfo(
                icon: milikSendiri
                    ? Icons.person_outline_rounded
                    : Icons.groups_outlined,
                teks: milikSendiri ? 'Laporan Anda' : 'Laporan pengguna lain',
                warnaLatar: warna.surfaceContainerHighest,
                warnaTeks: warna.onSurfaceVariant,
              ),
            ],
          ),
          if (milikSendiri) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: onUbahStatus,
                    icon: Icon(
                      barang.sudahKembali
                          ? Icons.undo_rounded
                          : Icons.task_alt_rounded,
                    ),
                    label: Text(
                      barang.sudahKembali
                          ? 'Tandai belum kembali'
                          : 'Sudah kembali',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton.outlined(
                  tooltip: 'Hapus laporan',
                  onPressed: onHapus,
                  color: warna.error,
                  icon: const Icon(Icons.delete_outline_rounded),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  String _waktuRelatif(DateTime waktu) {
    final selisih = DateTime.now().difference(waktu);

    if (selisih.inMinutes < 1) {
      return 'Baru saja';
    }
    if (selisih.inMinutes < 60) {
      return '${selisih.inMinutes} menit lalu';
    }
    if (selisih.inHours < 24) {
      return '${selisih.inHours} jam lalu';
    }
    if (selisih.inDays < 7) {
      return '${selisih.inDays} hari lalu';
    }

    final tanggal = waktu.day.toString().padLeft(2, '0');
    final bulan = waktu.month.toString().padLeft(2, '0');
    return '$tanggal/$bulan/${waktu.year}';
  }
}

class _LencanaStatus extends StatelessWidget {
  const _LencanaStatus({required this.sudahKembali});

  final bool sudahKembali;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: sudahKembali ? -0.05 : 0.04,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: sudahKembali ? _mint : _kuning,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: _tinta, width: 1.8),
        ),
        child: Text(
          sudahKembali ? 'Sudah kembali' : 'Belum kembali',
          style: const TextStyle(
            color: _tinta,
            fontSize: 12,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

class _ChipInfo extends StatelessWidget {
  const _ChipInfo({
    required this.icon,
    required this.teks,
    required this.warnaLatar,
    required this.warnaTeks,
  });

  final IconData icon;
  final String teks;
  final Color warnaLatar;
  final Color warnaTeks;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: warnaLatar,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: warnaTeks),
          const SizedBox(width: 6),
          Text(
            teks,
            style: TextStyle(
              color: warnaTeks,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _KeadaanKosong extends StatelessWidget {
  const _KeadaanKosong({
    required this.icon,
    required this.judul,
    required this.pesan,
  });

  final IconData icon;
  final String judul;
  final String pesan;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final warna = tema.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 24, 32, 48),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 82,
              height: 82,
              decoration: BoxDecoration(
                color: warna.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Icon(icon, size: 42, color: warna.onSurfaceVariant),
            ),
            const SizedBox(height: 18),
            Text(
              judul,
              textAlign: TextAlign.center,
              style: tema.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              pesan,
              textAlign: TextAlign.center,
              style: tema.textTheme.bodyMedium?.copyWith(
                color: warna.onSurfaceVariant,
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Filter berbentuk rel stiker dengan indikator berwarna yang meluncur
/// dan sedikit memantul ketika pilihan berubah.
class _FilterAnimasi extends StatelessWidget {
  const _FilterAnimasi({required this.filterAktif, required this.onGanti});

  final FilterBarang filterAktif;
  final ValueChanged<FilterBarang> onGanti;

  @override
  Widget build(BuildContext context) {
    final gelap = Theme.of(context).brightness == Brightness.dark;
    const pilihan = FilterBarang.values;
    final indeksAktif = pilihan.indexOf(filterAktif);
    final warnaAktif = switch (filterAktif) {
      FilterBarang.semua => _langit,
      FilterBarang.hilang => _koral,
      FilterBarang.ditemukan => _mint,
    };

    return Container(
      height: 60,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: gelap ? const Color(0xFF1D2440) : Colors.white,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(color: gelap ? Colors.white24 : _tinta, width: 2.2),
        boxShadow: gelap
            ? const []
            : const [BoxShadow(color: _tinta, offset: Offset(0, 4))],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final lebar = constraints.maxWidth / pilihan.length;
          return Stack(
            children: [
              AnimatedPositioned(
                duration: const Duration(milliseconds: 380),
                curve: Curves.easeOutBack,
                left: indeksAktif * lebar,
                top: 0,
                bottom: 0,
                width: lebar,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  decoration: BoxDecoration(
                    color: warnaAktif,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _tinta, width: 2),
                  ),
                ),
              ),
              Row(
                children: [
                  for (final filter in pilihan)
                    Expanded(
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => onGanti(filter),
                          borderRadius: BorderRadius.circular(16),
                          child: Center(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  switch (filter) {
                                    FilterBarang.semua =>
                                      Icons.grid_view_rounded,
                                    FilterBarang.hilang =>
                                      Icons.search_off_rounded,
                                    FilterBarang.ditemukan =>
                                      Icons.inventory_2_outlined,
                                  },
                                  size: 18,
                                  color: filter == filterAktif
                                      ? (filter == FilterBarang.hilang
                                          ? Colors.white
                                          : _tinta)
                                      : Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  filter.label,
                                  style: TextStyle(
                                    color: filter == filterAktif
                                        ? (filter == FilterBarang.hilang
                                            ? Colors.white
                                            : _tinta)
                                        : Theme.of(context)
                                            .colorScheme
                                            .onSurfaceVariant,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 13.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Kartu laporan masuk berurutan seperti stiker ditempel ke papan misi.
class _AnimasiKartu extends StatelessWidget {
  const _AnimasiKartu({required this.indeks, required this.child});

  final int indeks;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final jeda = (indeks.clamp(0, 6)) * 70;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 560 + jeda),
      curve: Curves.easeOutBack,
      builder: (context, nilai, anak) {
        final kemajuan = ((nilai * (560 + jeda) - jeda) / 560).clamp(0.0, 1.0);
        return Opacity(
          opacity: kemajuan,
          child: Transform.translate(
            offset: Offset(34 * (1 - kemajuan), 18 * (1 - kemajuan)),
            child: Transform.rotate(
              angle: -0.018 * (1 - kemajuan),
              child: Transform.scale(
                scale: 0.95 + 0.05 * kemajuan,
                child: anak,
              ),
            ),
          ),
        );
      },
      child: child,
    );
  }
}
