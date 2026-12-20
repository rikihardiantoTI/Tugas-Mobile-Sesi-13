import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// File ini akan ditimpa otomatis oleh perintah:
///
/// ```bash
/// flutterfire configure
/// ```
///
/// Jalankan perintah tersebut dari folder utama project dan pilih project
/// Firebase milik Anda sendiri. Jangan mengisi API key secara manual dan
/// jangan memakai konfigurasi Firebase milik orang lain.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
      case TargetPlatform.fuchsia:
        throw UnsupportedError(
          'Firebase belum dikonfigurasi. Jalankan flutterfire configure '
          'dari folder project nusa_temu, lalu jalankan ulang aplikasi.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAUEB30hTvivOghg2HXbx0Iqip4RUNtAlc',
    appId: '1:309359604061:web:7de14515b1f213e8c878b4',
    messagingSenderId: '309359604061',
    projectId: 'tugas-mobile-bd676',
    authDomain: 'tugas-mobile-bd676.firebaseapp.com',
    storageBucket: 'tugas-mobile-bd676.firebasestorage.app',
    measurementId: 'G-SRJSLYCM0M',
  );
}
