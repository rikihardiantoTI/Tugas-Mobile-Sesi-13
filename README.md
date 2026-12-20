# NusaTemu

**NusaTemu** membantu warga kampus mengumumkan barang hilang dan barang temuan. Pengguna dapat membuat akun, menerbitkan laporan, dan melihat perubahan laporan secara realtime melalui Firebase.

## Tampilan aplikasi

| Masuk | Daftar laporan | Form laporan |
|---|---|---|
| <img src="docs/screenshots/01-login.png" alt="Halaman masuk NusaTemu" width="240"> | <img src="docs/screenshots/02-daftar-barang.png" alt="Daftar laporan barang" width="240"> | <img src="docs/screenshots/04-tambah-barang.png" alt="Form tambah laporan" width="240"> |

| Keadaan kosong/filter | Firestore: Jam Tangan | Firestore: Dompet |
|---|---|---|
| <img src="docs/screenshots/03-daftar-kosong.png" alt="Daftar barang dalam keadaan kosong" width="240"> | <img src="docs/screenshots/05-firestore-jam-tangan.png" alt="Dokumen Jam Tangan pada koleksi Firestore" width="420"> | <img src="docs/screenshots/06-firestore-dompet.png" alt="Dokumen Dompet pada koleksi Firestore" width="420"> |

> **Bukti sinkronisasi dua perangkat:** screenshot yang tersedia belum menampilkan layar HP dan perangkat kedua secara bersamaan. Untuk melengkapi pengumpulan, ambil screenshot kedua perangkat saat laporan yang dibuat di satu perangkat muncul di perangkat lainnya, lalu simpan sebagai `docs/screenshots/07-dua-perangkat.png`.

## Fitur

- Daftar dan masuk dengan email/kata sandi melalui Firebase Authentication.
- Daftar laporan realtime menggunakan Cloud Firestore.
- Jenis laporan **Hilang** dan **Ditemukan**, pencarian, serta filter.
- Membuat, mengubah status kembali, dan menghapus laporan.
- Hanya pelapor yang dapat mengubah atau menghapus laporannya.
- Tampilan responsif dengan tema terang dan gelap.

## Teknologi

- Flutter dan Dart
- Firebase Core
- Firebase Authentication
- Cloud Firestore

## Menyiapkan Firebase

1. Buat project di [Firebase Console](https://console.firebase.google.com/).
2. Pada **Authentication → Sign-in method**, aktifkan **Email/Password**.
3. Buat database di **Firestore Database**. Pilih edisi **Standard**, pilih lokasi yang dekat dengan pengguna, dan gunakan aturan production.
4. Dari folder project, login ke Firebase dan konfigurasi platform yang akan digunakan:

   ```powershell
   firebase login
   dart pub global activate flutterfire_cli
   flutterfire configure --project=PROJECT_ID_ANDA --platforms=web
   ```

   Ganti `PROJECT_ID_ANDA` dengan Project ID dari Firebase Console. Jika perintah `flutterfire` tidak dikenali di Windows, tambahkan direktori executable Dart Pub ke `PATH` sesuai lokasi yang ditampilkan saat instalasi CLI.

   Untuk menjalankan aplikasi Android native juga, konfigurasi kedua platform:

   ```powershell
   flutterfire configure --project=PROJECT_ID_ANDA --platforms=android,web
   ```

5. Publikasikan aturan dari [firestore.rules](firestore.rules) melalui tab **Rules** di Firebase Console. Ganti aturan bawaan dengan seluruh isi file tersebut lalu klik **Publish**. Jangan gunakan Firestore test mode.
6. Ambil dependency:

   ```powershell
   flutter pub get
   ```

## Menjalankan aplikasi

Jalankan di Chrome:

```powershell
flutter run -d chrome
```

Jalankan di HP melalui browser (HP dan komputer harus menggunakan Wi-Fi yang sama):

```powershell
flutter run -d web-server --web-hostname=0.0.0.0 --web-port=8080
```

Cari **IPv4 Address** komputer dengan `ipconfig`, lalu buka `http://IP-KOMPUTER:8080` di browser HP. Contoh: `http://192.168.1.4:8080`. Jika diminta Windows Firewall, izinkan akses pada jaringan privat.

Untuk menjalankan sebagai aplikasi Android, aktifkan USB debugging, sambungkan HP, cek perangkat dengan `flutter devices`, lalu jalankan `flutter run -d ID_PERANGKAT`.

## Uji realtime dua perangkat

1. Jalankan aplikasi di dua perangkat dan login pada keduanya menggunakan project Firebase yang sama.
2. Buat laporan dari perangkat pertama.
3. Pastikan laporan muncul pada perangkat kedua tanpa refresh.
4. Ubah status laporan dan pastikan perubahannya juga terlihat pada perangkat lain.
5. Ambil screenshot yang memperlihatkan kedua perangkat untuk bukti pengumpulan.

## Struktur utama

```text
lib/
├── data/repositories/    # Firebase Authentication dan Firestore
├── domain/models/        # Model data laporan barang
├── ui/auth/              # Halaman masuk dan gerbang autentikasi
└── ui/barang/            # Daftar, form, dan pengelolaan laporan
firestore.rules           # Aturan keamanan Cloud Firestore
```

## Pengujian

```powershell
flutter analyze
flutter test
```

## Catatan keamanan

- Pengguna harus masuk untuk membaca atau menulis laporan.
- Jangan pernah memublikasikan kata sandi akun. Sebelum mengunggah screenshot ke repository publik, periksa dan samarkan UID atau informasi pribadi yang tidak perlu.
- Firebase Web config digunakan oleh aplikasi klien; keamanan data tetap bergantung pada Authentication dan Firestore Security Rules.
