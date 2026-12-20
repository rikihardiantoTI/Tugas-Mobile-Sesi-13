import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'data/repositories/auth_repository.dart';
import 'data/repositories/barang_repository.dart';
import 'firebase_options.dart';
import 'ui/auth/auth_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await SystemChrome.setPreferredOrientations(const [
    DeviceOrientation.portraitUp,
  ]);

  runApp(const NusaTemuApp());
}

/// Akar aplikasi NusaTemu.
class NusaTemuApp extends StatelessWidget {
  const NusaTemuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NusaTemu',
      debugShowCheckedModeBanner: false,
      theme: _temaNusaTemu(Brightness.light),
      darkTheme: _temaNusaTemu(Brightness.dark),
      themeMode: ThemeMode.system,
      home: AuthGate(
        authRepository: AuthRepository(),
        barangRepository: BarangRepository(),
      ),
    );
  }
}

/// Palet NusaTemu terinspirasi Material 3 Expressive dan aplikasi playful
/// seperti Duolingo: warna jenuh dipakai sebagai penanda makna, bukan hanya
/// dekorasi. Ungu untuk aksi utama, koral untuk barang hilang, hijau mint
/// untuk barang ditemukan, kuning untuk status menunggu, dan biru langit
/// untuk informasi.
ThemeData _temaNusaTemu(Brightness brightness) {
  final gelap = brightness == Brightness.dark;
  const tinta = Color(0xFF17213B);

  final skemaWarna = ColorScheme.fromSeed(
    seedColor: const Color(0xFF7C5CFF),
    brightness: brightness,
    primary: gelap ? const Color(0xFFB7A6FF) : const Color(0xFF6C4CF1),
    onPrimary: gelap ? const Color(0xFF24135F) : Colors.white,
    primaryContainer: gelap ? const Color(0xFF3D2A8F) : const Color(0xFFE3DCFF),
    onPrimaryContainer:
        gelap ? const Color(0xFFE3DCFF) : const Color(0xFF24135F),
    secondary: gelap ? const Color(0xFF5EE8C0) : const Color(0xFF00A878),
    onSecondary: gelap ? const Color(0xFF00382B) : Colors.white,
    secondaryContainer:
        gelap ? const Color(0xFF00513E) : const Color(0xFFB9F4DF),
    onSecondaryContainer:
        gelap ? const Color(0xFFB9F4DF) : const Color(0xFF00382B),
    tertiary: gelap ? const Color(0xFFFFD166) : const Color(0xFFF2A900),
    onTertiary: const Color(0xFF3A2700),
    tertiaryContainer:
        gelap ? const Color(0xFF5C4300) : const Color(0xFFFFE7A8),
    onTertiaryContainer:
        gelap ? const Color(0xFFFFE7A8) : const Color(0xFF3A2700),
    error: gelap ? const Color(0xFFFF8A8A) : const Color(0xFFE83E4D),
    errorContainer: gelap ? const Color(0xFF6E1420) : const Color(0xFFFFD9DC),
    onErrorContainer: gelap ? const Color(0xFFFFD9DC) : const Color(0xFF5C0A12),
    surface: gelap ? const Color(0xFF1D2440) : Colors.white,
    onSurface: gelap ? const Color(0xFFF4F1FF) : tinta,
    onSurfaceVariant: gelap ? const Color(0xFFC9C4E6) : const Color(0xFF59627F),
    outline: gelap ? const Color(0xFF8E94B8) : tinta,
    outlineVariant: gelap ? const Color(0xFF414A73) : const Color(0xFFD9DDF2),
  );

  final temaDasar = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: skemaWarna,
    scaffoldBackgroundColor:
        gelap ? const Color(0xFF12172E) : const Color(0xFFFFF3D6),
    visualDensity: VisualDensity.adaptivePlatformDensity,
  );

  return temaDasar.copyWith(
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: _TransisiNusaTemu(),
        TargetPlatform.iOS: _TransisiNusaTemu(),
        TargetPlatform.macOS: _TransisiNusaTemu(),
        TargetPlatform.windows: _TransisiNusaTemu(),
        TargetPlatform.linux: _TransisiNusaTemu(),
      },
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: skemaWarna.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: temaDasar.textTheme.titleLarge?.copyWith(
        color: skemaWarna.onSurface,
        fontWeight: FontWeight.w900,
        letterSpacing: -0.4,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: skemaWarna.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      labelStyle: const TextStyle(fontWeight: FontWeight.w700),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: skemaWarna.outline, width: 2),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: skemaWarna.outline, width: 2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: skemaWarna.primary, width: 3),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: skemaWarna.error, width: 2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: skemaWarna.error, width: 3),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        side: BorderSide(color: skemaWarna.outline, width: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(64, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontWeight: FontWeight.w800),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: const Color(0xFFFFC531),
      foregroundColor: tinta,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: tinta, width: 2),
      ),
      extendedTextStyle: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w900,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: skemaWarna.outline, width: 2),
      ),
    ),
    dialogTheme: DialogThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
        side: BorderSide(color: skemaWarna.outline, width: 2),
      ),
    ),
  );
}

/// Transisi halaman yang terasa seperti kartu misi meluncur masuk:
/// geser dari bawah, memudar, dan sedikit membesar dengan pegas lembut.
class _TransisiNusaTemu extends PageTransitionsBuilder {
  const _TransisiNusaTemu();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final kurva = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutBack,
      reverseCurve: Curves.easeInCubic,
    );

    return FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.08),
          end: Offset.zero,
        ).animate(kurva),
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.97, end: 1).animate(kurva),
          child: child,
        ),
      ),
    );
  }
}
