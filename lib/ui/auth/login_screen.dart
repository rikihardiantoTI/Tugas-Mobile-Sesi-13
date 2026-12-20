import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/repositories/auth_repository.dart';

enum _ModeAuth { masuk, daftar }

const _tinta = Color(0xFF17213B);
const _koral = Color(0xFFFF5A5F);
const _kuning = Color(0xFFFFC531);
const _langit = Color(0xFF35B6FF);
const _mint = Color(0xFF2ED3A3);
const _ungu = Color(0xFF6C4CF1);
const _pink = Color(0xFFFF7AC8);

/// Halaman masuk dan daftar akun NusaTemu.
///
/// Arah visualnya adalah papan misi kampus: stiker barang melayang,
/// warna jenuh sebagai penanda makna, kartu berbingkai tinta tebal,
/// dan tombol chunky yang terasa ditekan seperti tombol game.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.authRepository});

  final AuthRepository authRepository;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordFocusNode = FocusNode();
  late final AnimationController _pengendaliLayang;

  _ModeAuth _mode = _ModeAuth.masuk;
  bool _passwordTerlihat = false;
  bool _sedangMemproses = false;
  bool _tombolDitekan = false;
  String? _pesanError;

  bool get _modeDaftar => _mode == _ModeAuth.daftar;

  @override
  void initState() {
    super.initState();
    _pengendaliLayang = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pengendaliLayang.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  Future<void> _kirimForm() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) {
      HapticFeedback.mediumImpact();
      return;
    }

    setState(() {
      _sedangMemproses = true;
      _pesanError = null;
    });

    try {
      if (_modeDaftar) {
        await widget.authRepository.daftar(
          email: _emailController.text,
          password: _passwordController.text,
        );
      } else {
        await widget.authRepository.masuk(
          email: _emailController.text,
          password: _passwordController.text,
        );
      }
      HapticFeedback.lightImpact();
      // AuthGate mendengarkan authStateChanges() dan otomatis
      // menampilkan Daftar Barang setelah masuk berhasil.
    } on AuthException catch (error) {
      HapticFeedback.heavyImpact();
      if (mounted) {
        setState(() => _pesanError = error.pesan);
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _pesanError =
              'Terjadi kendala yang tidak terduga. Silakan coba lagi.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _sedangMemproses = false);
      }
    }
  }

  void _gantiMode(_ModeAuth mode) {
    if (_sedangMemproses || mode == _mode) {
      return;
    }
    HapticFeedback.selectionClick();
    setState(() {
      _mode = mode;
      _pesanError = null;
    });
  }

  String? _validasiEmail(String? nilai) {
    final email = nilai?.trim() ?? '';
    if (email.isEmpty) {
      return 'Email wajib diisi.';
    }
    final polaEmail = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!polaEmail.hasMatch(email)) {
      return 'Format email belum benar, contoh: nama@kampus.ac.id';
    }
    return null;
  }

  String? _validasiPassword(String? nilai) {
    final password = nilai ?? '';
    if (password.isEmpty) {
      return 'Kata sandi wajib diisi.';
    }
    if (password.length < 6) {
      return 'Kata sandi minimal 6 karakter.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final warna = tema.colorScheme;
    final gelap = tema.brightness == Brightness.dark;

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _PelukisLatarPapanMisi(gelap: gelap),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final lebarKonten = constraints.maxWidth > 560
                    ? 480.0
                    : constraints.maxWidth - 40;

                return SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 24,
                  ),
                  child: Center(
                    child: SizedBox(
                      width: lebarKonten,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _AnimasiMasuk(
                            jeda: 0,
                            child: _KepalaLogin(
                              animasi: _pengendaliLayang,
                            ),
                          ),
                          const SizedBox(height: 26),
                          _AnimasiMasuk(
                            jeda: 120,
                            child: Container(
                              padding: const EdgeInsets.all(22),
                              decoration: BoxDecoration(
                                color: warna.surface,
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(
                                  color: gelap ? warna.outline : _tinta,
                                  width: 2.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: gelap
                                        ? Colors.black.withValues(alpha: 0.45)
                                        : _tinta,
                                    offset: const Offset(0, 7),
                                  ),
                                ],
                              ),
                              child: Form(
                                key: _formKey,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    _SakelarMode(
                                      mode: _mode,
                                      onGanti: _gantiMode,
                                    ),
                                    const SizedBox(height: 22),
                                    AnimatedSwitcher(
                                      duration:
                                          const Duration(milliseconds: 320),
                                      switchInCurve: Curves.easeOutBack,
                                      switchOutCurve: Curves.easeInCubic,
                                      transitionBuilder: (anak, animasi) {
                                        return FadeTransition(
                                          opacity: animasi,
                                          child: SlideTransition(
                                            position: Tween<Offset>(
                                              begin: const Offset(0.06, 0),
                                              end: Offset.zero,
                                            ).animate(animasi),
                                            child: anak,
                                          ),
                                        );
                                      },
                                      child: Column(
                                        key: ValueKey(_mode),
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            _modeDaftar
                                                ? 'Buat akun NusaTemu'
                                                : 'Selamat datang kembali',
                                            style: tema.textTheme.headlineSmall
                                                ?.copyWith(
                                              fontWeight: FontWeight.w900,
                                              letterSpacing: -0.5,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            _modeDaftar
                                                ? 'Daftar dengan email kampus atau email pribadi untuk mulai mengumumkan barang.'
                                                : 'Masuk untuk melihat laporan barang hilang dan temuan terbaru di kampus.',
                                            style: tema.textTheme.bodyMedium
                                                ?.copyWith(
                                              color: warna.onSurfaceVariant,
                                              height: 1.45,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 20),
                                    TextFormField(
                                      controller: _emailController,
                                      keyboardType: TextInputType.emailAddress,
                                      textInputAction: TextInputAction.next,
                                      autofillHints: const [
                                        AutofillHints.email,
                                      ],
                                      inputFormatters: [
                                        FilteringTextInputFormatter.deny(
                                          RegExp(r'\s'),
                                        ),
                                      ],
                                      validator: _validasiEmail,
                                      onFieldSubmitted: (_) =>
                                          _passwordFocusNode.requestFocus(),
                                      decoration: const InputDecoration(
                                        labelText: 'Email',
                                        hintText: 'nama@kampus.ac.id',
                                        prefixIcon: Icon(
                                          Icons.alternate_email_rounded,
                                          color: _ungu,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    TextFormField(
                                      controller: _passwordController,
                                      focusNode: _passwordFocusNode,
                                      obscureText: !_passwordTerlihat,
                                      textInputAction: TextInputAction.done,
                                      autofillHints: [
                                        _modeDaftar
                                            ? AutofillHints.newPassword
                                            : AutofillHints.password,
                                      ],
                                      validator: _validasiPassword,
                                      onFieldSubmitted: (_) => _kirimForm(),
                                      decoration: InputDecoration(
                                        labelText: 'Kata sandi',
                                        hintText: 'Minimal 6 karakter',
                                        prefixIcon: const Icon(
                                          Icons.lock_outline_rounded,
                                          color: _koral,
                                        ),
                                        suffixIcon: IconButton(
                                          tooltip: _passwordTerlihat
                                              ? 'Sembunyikan kata sandi'
                                              : 'Tampilkan kata sandi',
                                          onPressed: () {
                                            setState(
                                              () => _passwordTerlihat =
                                                  !_passwordTerlihat,
                                            );
                                          },
                                          icon: AnimatedSwitcher(
                                            duration: const Duration(
                                              milliseconds: 220,
                                            ),
                                            transitionBuilder: (anak, animasi) {
                                              return RotationTransition(
                                                turns: Tween<double>(
                                                  begin: 0.75,
                                                  end: 1,
                                                ).animate(animasi),
                                                child: FadeTransition(
                                                  opacity: animasi,
                                                  child: anak,
                                                ),
                                              );
                                            },
                                            child: Icon(
                                              _passwordTerlihat
                                                  ? Icons
                                                      .visibility_off_outlined
                                                  : Icons.visibility_outlined,
                                              key: ValueKey(
                                                _passwordTerlihat,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    AnimatedSize(
                                      duration:
                                          const Duration(milliseconds: 280),
                                      curve: Curves.easeOutBack,
                                      child: _pesanError == null
                                          ? const SizedBox.shrink()
                                          : Padding(
                                              padding: const EdgeInsets.only(
                                                top: 16,
                                              ),
                                              child: Semantics(
                                                liveRegion: true,
                                                child: Container(
                                                  padding:
                                                      const EdgeInsets.all(14),
                                                  decoration: BoxDecoration(
                                                    color: warna.errorContainer,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      18,
                                                    ),
                                                    border: Border.all(
                                                      color: warna.error,
                                                      width: 2,
                                                    ),
                                                  ),
                                                  child: Row(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Icon(
                                                        Icons
                                                            .error_outline_rounded,
                                                        color: warna
                                                            .onErrorContainer,
                                                      ),
                                                      const SizedBox(width: 10),
                                                      Expanded(
                                                        child: Text(
                                                          _pesanError!,
                                                          style: tema.textTheme
                                                              .bodyMedium
                                                              ?.copyWith(
                                                            color: warna
                                                                .onErrorContainer,
                                                            height: 1.4,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                    ),
                                    const SizedBox(height: 22),
                                    _TombolChunky(
                                      ditekan: _tombolDitekan,
                                      memproses: _sedangMemproses,
                                      ikon: _modeDaftar
                                          ? Icons.person_add_alt_1_rounded
                                          : Icons.rocket_launch_rounded,
                                      teks: _sedangMemproses
                                          ? 'Memproses...'
                                          : _modeDaftar
                                              ? 'Daftar dan masuk'
                                              : 'Masuk ke NusaTemu',
                                      onTekanBerubah: (ditekan) {
                                        setState(
                                          () => _tombolDitekan = ditekan,
                                        );
                                      },
                                      onTap:
                                          _sedangMemproses ? null : _kirimForm,
                                    ),
                                    const SizedBox(height: 14),
                                    Text(
                                      'Akun Anda hanya dipakai untuk menandai laporan yang Anda buat, agar hanya Anda yang dapat mengubah atau menghapusnya.',
                                      textAlign: TextAlign.center,
                                      style: tema.textTheme.bodySmall?.copyWith(
                                        color: warna.onSurfaceVariant,
                                        height: 1.45,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _AnimasiMasuk extends StatelessWidget {
  const _AnimasiMasuk({required this.jeda, required this.child});

  final int jeda;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 620 + jeda),
      curve: Curves.easeOutBack,
      builder: (context, nilai, anak) {
        final kemajuan = ((nilai * (620 + jeda) - jeda) / 620).clamp(0.0, 1.0);
        return Opacity(
          opacity: kemajuan,
          child: Transform.translate(
            offset: Offset(0, 28 * (1 - kemajuan)),
            child: Transform.scale(
              scale: 0.96 + 0.04 * kemajuan,
              child: anak,
            ),
          ),
        );
      },
      child: child,
    );
  }
}

class _KepalaLogin extends StatelessWidget {
  const _KepalaLogin({required this.animasi});

  final Animation<double> animasi;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final warna = tema.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _LogoNusaTemu(animasi: animasi),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'NusaTemu',
                    style: tema.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.8,
                    ),
                  ),
                  Text(
                    'Barang hilang, lebih mudah ditemukan.',
                    style: tema.textTheme.bodyMedium?.copyWith(
                      color: warna.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            Transform.rotate(
              angle: 0.12,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: _kuning,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: _tinta, width: 2),
                ),
                child: const Text(
                  'KAMPUS',
                  style: TextStyle(
                    color: _tinta,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.1,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        RichText(
          text: TextSpan(
            style: tema.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w900,
              height: 1.18,
              letterSpacing: -0.6,
              color: warna.onSurface,
            ),
            children: [
              const TextSpan(text: 'Hilang? '),
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: Transform.rotate(
                  angle: -0.03,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                    decoration: BoxDecoration(
                      color: _koral,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _tinta, width: 2),
                    ),
                    child: const Text(
                      'Temukan',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 27,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ),
                ),
              ),
              const TextSpan(text: ' di papan misi kampus.'),
            ],
          ),
        ),
        const SizedBox(height: 18),
        SizedBox(
          height: 58,
          child: AnimatedBuilder(
            animation: animasi,
            builder: (context, _) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _StikerBarang(
                    geserY: math.sin(animasi.value * math.pi) * 6,
                    putaran: -0.08,
                    warna: _kuning,
                    ikon: Icons.key_rounded,
                    label: 'Kunci',
                  ),
                  _StikerBarang(
                    geserY: math.cos(animasi.value * math.pi) * 6,
                    putaran: 0.07,
                    warna: _langit,
                    ikon: Icons.account_balance_wallet_rounded,
                    label: 'Dompet',
                  ),
                  _StikerBarang(
                    geserY: math.sin(animasi.value * math.pi + 1) * 6,
                    putaran: -0.05,
                    warna: _pink,
                    ikon: Icons.umbrella_rounded,
                    label: 'Payung',
                  ),
                  _StikerBarang(
                    geserY: math.cos(animasi.value * math.pi + 1) * 6,
                    putaran: 0.08,
                    warna: _mint,
                    ikon: Icons.headphones_rounded,
                    label: 'Headset',
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _LogoNusaTemu extends StatelessWidget {
  const _LogoNusaTemu({required this.animasi});

  final Animation<double> animasi;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animasi,
      builder: (context, anak) {
        final goyang = math.sin(animasi.value * math.pi * 2) * 0.045;
        return Transform.rotate(angle: goyang, child: anak);
      },
      child: Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          color: _ungu,
          borderRadius: BorderRadius.circular(21),
          border: Border.all(color: _tinta, width: 2.5),
          boxShadow: const [
            BoxShadow(color: _tinta, offset: Offset(0, 5)),
          ],
        ),
        child: const Icon(
          Icons.travel_explore_rounded,
          color: Colors.white,
          size: 38,
        ),
      ),
    );
  }
}

class _StikerBarang extends StatelessWidget {
  const _StikerBarang({
    required this.geserY,
    required this.putaran,
    required this.warna,
    required this.ikon,
    required this.label,
  });

  final double geserY;
  final double putaran;
  final Color warna;
  final IconData ikon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: Offset(0, geserY),
      child: Transform.rotate(
        angle: putaran,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
          decoration: BoxDecoration(
            color: warna,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: _tinta, width: 2),
            boxShadow: const [
              BoxShadow(color: _tinta, offset: Offset(0, 3)),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(ikon, size: 16, color: _tinta),
              const SizedBox(width: 4),
              Text(
                label,
                style: const TextStyle(
                  color: _tinta,
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SakelarMode extends StatelessWidget {
  const _SakelarMode({required this.mode, required this.onGanti});

  final _ModeAuth mode;
  final ValueChanged<_ModeAuth> onGanti;

  @override
  Widget build(BuildContext context) {
    final gelap = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: 58,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: gelap ? const Color(0xFF12172E) : const Color(0xFFFFF3D6),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: gelap ? Colors.white24 : _tinta, width: 2),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final lebarPilihan = constraints.maxWidth / 2;
          return Stack(
            children: [
              AnimatedPositioned(
                duration: const Duration(milliseconds: 340),
                curve: Curves.easeOutBack,
                left: mode == _ModeAuth.masuk ? 0 : lebarPilihan,
                top: 0,
                bottom: 0,
                width: lebarPilihan,
                child: Container(
                  decoration: BoxDecoration(
                    color: mode == _ModeAuth.masuk ? _ungu : _koral,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: _tinta, width: 2),
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: _PilihanMode(
                      teks: 'Masuk',
                      ikon: Icons.login_rounded,
                      aktif: mode == _ModeAuth.masuk,
                      onTap: () => onGanti(_ModeAuth.masuk),
                    ),
                  ),
                  Expanded(
                    child: _PilihanMode(
                      teks: 'Daftar',
                      ikon: Icons.person_add_alt_1_rounded,
                      aktif: mode == _ModeAuth.daftar,
                      onTap: () => onGanti(_ModeAuth.daftar),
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

class _PilihanMode extends StatelessWidget {
  const _PilihanMode({
    required this.teks,
    required this.ikon,
    required this.aktif,
    required this.onTap,
  });

  final String teks;
  final IconData ikon;
  final bool aktif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final warnaTeks =
        aktif ? Colors.white : Theme.of(context).colorScheme.onSurfaceVariant;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(ikon, size: 19, color: warnaTeks),
              const SizedBox(width: 7),
              Text(
                teks,
                style: TextStyle(
                  color: warnaTeks,
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TombolChunky extends StatelessWidget {
  const _TombolChunky({
    required this.ditekan,
    required this.memproses,
    required this.ikon,
    required this.teks,
    required this.onTekanBerubah,
    required this.onTap,
  });

  final bool ditekan;
  final bool memproses;
  final IconData ikon;
  final String teks;
  final ValueChanged<bool> onTekanBerubah;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final aktif = onTap != null;
    return GestureDetector(
      onTapDown: aktif ? (_) => onTekanBerubah(true) : null,
      onTapUp: aktif ? (_) => onTekanBerubah(false) : null,
      onTapCancel: aktif ? () => onTekanBerubah(false) : null,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOut,
        transform: Matrix4.translationValues(0, ditekan ? 5 : 0, 0),
        height: 62,
        decoration: BoxDecoration(
          color: aktif ? _ungu : Colors.grey,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _tinta, width: 2.5),
          boxShadow: ditekan
              ? const []
              : const [BoxShadow(color: _tinta, offset: Offset(0, 6))],
        ),
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (memproses)
                const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.6,
                    color: Colors.white,
                  ),
                )
              else
                Icon(ikon, color: Colors.white, size: 23),
              const SizedBox(width: 10),
              Text(
                teks,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16.5,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PelukisLatarPapanMisi extends CustomPainter {
  const _PelukisLatarPapanMisi({required this.gelap});

  final bool gelap;

  @override
  void paint(Canvas canvas, Size size) {
    final latar = Paint()
      ..color = gelap ? const Color(0xFF12172E) : const Color(0xFFFFF3D6);
    canvas.drawRect(Offset.zero & size, latar);

    final warnaTitik = [
      _koral.withValues(alpha: gelap ? 0.32 : 0.5),
      _langit.withValues(alpha: gelap ? 0.32 : 0.55),
      _mint.withValues(alpha: gelap ? 0.32 : 0.55),
      _pink.withValues(alpha: gelap ? 0.32 : 0.5),
      _kuning.withValues(alpha: gelap ? 0.4 : 0.75),
    ];

    for (var i = 0; i < 42; i++) {
      final x = (i * 83.0) % size.width;
      final y = (i * 137.0) % size.height;
      final cat = Paint()..color = warnaTitik[i % warnaTitik.length];
      if (i % 5 == 0) {
        _gambarBintang(canvas, Offset(x, y), 7, cat);
      } else if (i % 3 == 0) {
        canvas.save();
        canvas.translate(x, y);
        canvas.rotate(0.6);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-7, -3, 14, 6),
            const Radius.circular(3),
          ),
          cat,
        );
        canvas.restore();
      } else {
        canvas.drawCircle(Offset(x, y), i % 2 == 0 ? 4 : 6, cat);
      }
    }

    final lingkaran = Paint()
      ..color = (gelap ? _ungu : _langit).withValues(alpha: 0.16);
    canvas.drawCircle(Offset(size.width * 0.92, 70), 105, lingkaran);
    canvas.drawCircle(
      Offset(-35, size.height * 0.72),
      125,
      Paint()..color = _pink.withValues(alpha: 0.14),
    );
  }

  void _gambarBintang(Canvas canvas, Offset pusat, double radius, Paint cat) {
    final jalur = Path();
    for (var i = 0; i < 10; i++) {
      final sudut = -math.pi / 2 + i * math.pi / 5;
      final jarak = i.isEven ? radius : radius * 0.45;
      final titik = Offset(
        pusat.dx + math.cos(sudut) * jarak,
        pusat.dy + math.sin(sudut) * jarak,
      );
      if (i == 0) {
        jalur.moveTo(titik.dx, titik.dy);
      } else {
        jalur.lineTo(titik.dx, titik.dy);
      }
    }
    jalur.close();
    canvas.drawPath(jalur, cat);
  }

  @override
  bool shouldRepaint(covariant _PelukisLatarPapanMisi oldDelegate) {
    return oldDelegate.gelap != gelap;
  }
}
