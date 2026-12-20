import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/repositories/barang_repository.dart';
import '../../domain/models/barang.dart';

const _tinta = Color(0xFF17213B);
const _koral = Color(0xFFFF5A5F);
const _kuning = Color(0xFFFFC531);
const _langit = Color(0xFF35B6FF);
const _mint = Color(0xFF2ED3A3);
const _ungu = Color(0xFF6C4CF1);
const _pink = Color(0xFFFF7AC8);

/// Form untuk membuat laporan barang hilang atau barang temuan.
class TambahBarangScreen extends StatefulWidget {
  const TambahBarangScreen({
    super.key,
    required this.pelaporId,
    required this.barangRepository,
  });

  final String pelaporId;
  final BarangRepository barangRepository;

  @override
  State<TambahBarangScreen> createState() => _TambahBarangScreenState();
}

class _TambahBarangScreenState extends State<TambahBarangScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _lokasiController = TextEditingController();
  final _lokasiFocusNode = FocusNode();

  JenisBarang _jenis = JenisBarang.hilang;
  bool _tombolDitekan = false;

  @override
  void initState() {
    super.initState();
    _namaController.addListener(_perbaruiPratinjau);
    _lokasiController.addListener(_perbaruiPratinjau);
  }

  void _perbaruiPratinjau() {
    if (mounted) {
      setState(() {});
    }
  }

  bool _sedangMenyimpan = false;
  String? _pesanError;

  @override
  void dispose() {
    _namaController.removeListener(_perbaruiPratinjau);
    _lokasiController.removeListener(_perbaruiPratinjau);
    _namaController.dispose();
    _lokasiController.dispose();
    _lokasiFocusNode.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    FocusScope.of(context).unfocus();

    if (!(_formKey.currentState?.validate() ?? false)) {
      HapticFeedback.mediumImpact();
      return;
    }

    setState(() {
      _sedangMenyimpan = true;
      _pesanError = null;
    });

    try {
      await widget.barangRepository.tambahBarang(
        nama: _namaController.text,
        lokasi: _lokasiController.text,
        jenis: _jenis,
        pelaporId: widget.pelaporId,
      );

      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _pesanError =
            'Laporan tidak dapat disimpan. Periksa koneksi internet dan Security Rules Firestore, lalu coba lagi.';
      });
    } finally {
      if (mounted) {
        setState(() => _sedangMenyimpan = false);
      }
    }
  }

  String? _validasiNama(String? nilai) {
    final nama = nilai?.trim() ?? '';
    if (nama.isEmpty) {
      return 'Nama barang wajib diisi.';
    }
    if (nama.length < 3) {
      return 'Nama barang minimal 3 karakter.';
    }
    if (nama.length > 80) {
      return 'Nama barang maksimal 80 karakter.';
    }
    return null;
  }

  String? _validasiLokasi(String? nilai) {
    final lokasi = nilai?.trim() ?? '';
    if (lokasi.isEmpty) {
      return 'Lokasi wajib diisi.';
    }
    if (lokasi.length < 3) {
      return 'Lokasi minimal 3 karakter.';
    }
    if (lokasi.length > 120) {
      return 'Lokasi maksimal 120 karakter.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final warna = tema.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Buat laporan barang'),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final lebarKonten =
                constraints.maxWidth > 640 ? 560.0 : constraints.maxWidth - 40;

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              child: Center(
                child: SizedBox(
                  width: lebarKonten,
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Ceritakan barangnya dengan jelas',
                          style: tema.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.45,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Nama barang dan lokasi yang spesifik membantu pemilik atau penemu mengenali laporan ini dengan cepat.',
                          style: tema.textTheme.bodyLarge?.copyWith(
                            color: warna.onSurfaceVariant,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'Jenis laporan',
                          style: tema.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _PilihanJenis(
                                jenis: JenisBarang.hilang,
                                terpilih: _jenis == JenisBarang.hilang,
                                icon: Icons.search_off_rounded,
                                judul: 'Barang hilang',
                                keterangan: 'Saya kehilangan barang ini',
                                onTap: _sedangMenyimpan
                                    ? null
                                    : () {
                                        HapticFeedback.selectionClick();
                                        setState(
                                          () => _jenis = JenisBarang.hilang,
                                        );
                                      },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _PilihanJenis(
                                jenis: JenisBarang.ditemukan,
                                terpilih: _jenis == JenisBarang.ditemukan,
                                icon: Icons.inventory_2_outlined,
                                judul: 'Barang ditemukan',
                                keterangan: 'Saya menemukan barang ini',
                                onTap: _sedangMenyimpan
                                    ? null
                                    : () => setState(
                                          () => _jenis = JenisBarang.ditemukan,
                                        ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        TextFormField(
                          controller: _namaController,
                          textInputAction: TextInputAction.next,
                          textCapitalization: TextCapitalization.sentences,
                          maxLength: 80,
                          validator: _validasiNama,
                          onFieldSubmitted: (_) =>
                              _lokasiFocusNode.requestFocus(),
                          decoration: const InputDecoration(
                            labelText: 'Nama barang',
                            hintText: 'Contoh: Dompet kulit cokelat',
                            helperText:
                                'Sertakan warna atau ciri khas bila ada.',
                            prefixIcon: Icon(Icons.shopping_bag_outlined),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _lokasiController,
                          focusNode: _lokasiFocusNode,
                          textInputAction: TextInputAction.done,
                          textCapitalization: TextCapitalization.sentences,
                          maxLength: 120,
                          validator: _validasiLokasi,
                          onFieldSubmitted: (_) => _simpan(),
                          decoration: InputDecoration(
                            labelText: _jenis == JenisBarang.hilang
                                ? 'Lokasi terakhir terlihat'
                                : 'Lokasi barang ditemukan',
                            hintText:
                                'Contoh: Perpustakaan lantai 2, dekat tangga',
                            helperText:
                                'Tulis gedung, ruangan, atau titik patokan terdekat.',
                            prefixIcon: const Icon(Icons.place_outlined),
                          ),
                        ),
                        const SizedBox(height: 20),
                        _PratinjauLaporan(
                          nama: _namaController.text.trim(),
                          lokasi: _lokasiController.text.trim(),
                          jenis: _jenis,
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: _kuning,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: _tinta, width: 2),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.lightbulb_outline_rounded,
                                color: _tinta,
                              ),
                              const SizedBox(width: 11),
                              Expanded(
                                child: Text(
                                  'Jangan menulis nomor identitas, kata sandi, atau data pribadi sensitif pada laporan. Cukup nama barang dan lokasinya.',
                                  style: tema.textTheme.bodyMedium?.copyWith(
                                    color: _tinta,
                                    height: 1.45,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_pesanError != null) ...[
                          const SizedBox(height: 16),
                          Semantics(
                            liveRegion: true,
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: warna.errorContainer,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.error_outline_rounded,
                                    color: warna.onErrorContainer,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      _pesanError!,
                                      style:
                                          tema.textTheme.bodyMedium?.copyWith(
                                        color: warna.onErrorContainer,
                                        height: 1.4,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 24),
                        GestureDetector(
                          onTapDown: _sedangMenyimpan
                              ? null
                              : (_) => setState(() => _tombolDitekan = true),
                          onTapUp: _sedangMenyimpan
                              ? null
                              : (_) => setState(() => _tombolDitekan = false),
                          onTapCancel: _sedangMenyimpan
                              ? null
                              : () => setState(() => _tombolDitekan = false),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 110),
                            transform: Matrix4.translationValues(
                              0,
                              _tombolDitekan ? 5 : 0,
                              0,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: _tombolDitekan
                                  ? const []
                                  : const [
                                      BoxShadow(
                                        color: _tinta,
                                        offset: Offset(0, 6),
                                      ),
                                    ],
                            ),
                            child: FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: _ungu,
                                foregroundColor: Colors.white,
                                side: const BorderSide(
                                  color: _tinta,
                                  width: 2.5,
                                ),
                              ),
                              onPressed: _sedangMenyimpan ? null : _simpan,
                              icon: _sedangMenyimpan
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.4,
                                      ),
                                    )
                                  : const Icon(Icons.campaign_outlined),
                              label: Text(
                                _sedangMenyimpan
                                    ? 'Menerbitkan laporan...'
                                    : 'Terbitkan laporan',
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextButton(
                          onPressed: _sedangMenyimpan
                              ? null
                              : () => Navigator.of(context).pop(false),
                          child: const Text('Batal'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _PilihanJenis extends StatelessWidget {
  const _PilihanJenis({
    required this.jenis,
    required this.terpilih,
    required this.icon,
    required this.judul,
    required this.keterangan,
    required this.onTap,
  });

  final JenisBarang jenis;
  final bool terpilih;
  final IconData icon;
  final String judul;
  final String keterangan;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final warna = tema.colorScheme;
    final hilang = jenis == JenisBarang.hilang;

    final warnaLatar = terpilih
        ? hilang
            ? _koral
            : _mint
        : warna.surface;
    final warnaTeks = terpilih
        ? hilang
            ? Colors.white
            : _tinta
        : warna.onSurface;
    final warnaGaris = terpilih ? _tinta : warna.outlineVariant;

    return Semantics(
      button: true,
      selected: terpilih,
      label: judul,
      child: AnimatedScale(
        scale: terpilih ? 1.03 : 0.98,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutBack,
        child: Material(
          color: warnaLatar,
          borderRadius: BorderRadius.circular(22),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(22),
            child: Container(
              constraints: const BoxConstraints(minHeight: 132),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: warnaGaris,
                  width: terpilih ? 2.5 : 1.5,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(icon, color: warnaTeks, size: 30),
                      const Spacer(),
                      Icon(
                        terpilih
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        color: warnaTeks,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    judul,
                    style: tema.textTheme.titleMedium?.copyWith(
                      color: warnaTeks,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    keterangan,
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: warnaTeks.withValues(alpha: 0.82),
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pratinjau tiket laporan yang berubah langsung saat pengguna mengetik.
/// Ini memberi umpan balik visual sebelum laporan diterbitkan.
class _PratinjauLaporan extends StatelessWidget {
  const _PratinjauLaporan({
    required this.nama,
    required this.lokasi,
    required this.jenis,
  });

  final String nama;
  final String lokasi;
  final JenisBarang jenis;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final hilang = jenis == JenisBarang.hilang;
    final warnaJenis = hilang ? _koral : _mint;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeOutBack,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: hilang ? const Color(0xFFFFE1E2) : const Color(0xFFD8F8EA),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: _tinta, width: 2.5),
        boxShadow: [
          BoxShadow(color: warnaJenis, offset: const Offset(0, 6)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.confirmation_number_outlined, color: _tinta),
              const SizedBox(width: 8),
              Text(
                'PRATINJAU LAPORAN',
                style: tema.textTheme.labelLarge?.copyWith(
                  color: _tinta,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.1,
                ),
              ),
              const Spacer(),
              Transform.rotate(
                angle: hilang ? -0.06 : 0.06,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: warnaJenis,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: _tinta, width: 2),
                  ),
                  child: Text(
                    jenis.label.toUpperCase(),
                    style: TextStyle(
                      color: hilang ? Colors.white : _tinta,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (anak, animasi) {
                  return ScaleTransition(
                    scale: CurvedAnimation(
                      parent: animasi,
                      curve: Curves.easeOutBack,
                    ),
                    child: FadeTransition(opacity: animasi, child: anak),
                  );
                },
                child: Container(
                  key: ValueKey(jenis),
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: warnaJenis,
                    borderRadius: BorderRadius.circular(19),
                    border: Border.all(color: _tinta, width: 2),
                    boxShadow: const [
                      BoxShadow(color: _tinta, offset: Offset(0, 3)),
                    ],
                  ),
                  child: Icon(
                    hilang
                        ? Icons.search_off_rounded
                        : Icons.inventory_2_outlined,
                    color: hilang ? Colors.white : _tinta,
                    size: 31,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nama.isEmpty ? 'Nama barangmu' : nama,
                      style: tema.textTheme.titleLarge?.copyWith(
                        color: _tinta,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.place_rounded,
                          size: 19,
                          color: _ungu,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            lokasi.isEmpty
                                ? 'Lokasi akan muncul di sini'
                                : lokasi,
                            style: tema.textTheme.bodyMedium?.copyWith(
                              color: _tinta.withValues(alpha: 0.72),
                              height: 1.35,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _ChipPratinjau(
                ikon: Icons.bolt_rounded,
                teks: 'Langsung tampil realtime',
                warna: _kuning,
              ),
              _ChipPratinjau(
                ikon: Icons.shield_outlined,
                teks: 'Hanya kamu yang bisa mengubah',
                warna: _langit,
              ),
              _ChipPratinjau(
                ikon: Icons.celebration_outlined,
                teks: 'Siap ditemukan',
                warna: _pink,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChipPratinjau extends StatelessWidget {
  const _ChipPratinjau({
    required this.ikon,
    required this.teks,
    required this.warna,
  });

  final IconData ikon;
  final String teks;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: warna,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: _tinta, width: 1.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(ikon, size: 16, color: _tinta),
          const SizedBox(width: 6),
          Text(
            teks,
            style: const TextStyle(
              color: _tinta,
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
