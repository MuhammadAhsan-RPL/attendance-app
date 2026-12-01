# Presensi Digital (Attendance App)

Aplikasi mobile Android untuk mencatat kehadiran harian pribadi: pengguna mendaftar atau masuk menggunakan akun Firebase Authentication, mencatat presensi **Masuk** dan **Pulang** wajib disertai bukti foto kamera, serta melihat riwayat presensi miliknya sendiri.

Repositori ini merupakan repositori awal pembelajaran (proyek kelas Flutter) dengan arsitektur bersih, terpisah per tanggung jawab, dan mudah dipelajari oleh pemula.

---

## Informasi Aplikasi
* **Nama Paket / Aplikasi:** `attendance_app`
* **Nama Tampilan (Android):** `Presensi Digital`
* **Application ID Android:** `com.example.attendance_app`
  > *Gunakan Application ID ini saat mendaftarkan aplikasi di Firebase Console atau via FlutterFire CLI.*

---

## Layar Konfigurasi Firebase

Secara bawaan repositori ini **tidak memuat kredensial Firebase** apapun. Saat pertama kali dijalankan, aplikasi akan menampilkan layar **"Firebase belum dikonfigurasi"** (`ConfigErrorScreen`) yang memandu Anda menghubungkan Firebase ke aplikasi.

Untuk menghubungkan ke project Firebase Anda:
1. Pastikan Firebase CLI terpasang di komputer Anda.
2. Masuk ke akun Firebase:
   ```bash
   firebase login
   ```
3. Aktifkan FlutterFire CLI:
   ```bash
   dart pub global activate flutterfire_cli
   ```
4. Jalankan konfigurasi dengan Project ID Firebase Anda:
   ```bash
   flutterfire configure --project=ID_PROJECT_ANDA
   ```
5. File `lib/firebase_options.dart` akan otomatis tertimpa oleh konfigurasi resmi Anda, dan aplikasi akan langsung masuk ke alur autentikasi tanpa perlu mengubah kode lainnya.

---

## Cara Menjalankan

1. **Periksa kesiapan lingkungan Flutter:**
   ```bash
   flutter doctor
   ```
2. **Unduh seluruh dependensi:**
   ```bash
   flutter pub get
   ```
3. **Cek perangkat yang terhubung (emulator / smartphone Android):**
   ```bash
   flutter devices
   ```
4. **Jalankan aplikasi:**
   ```bash
   flutter run
   ```

---

## Peta Struktur Proyek

```text
attendance_app/
├── android/                   # Konfigurasi platform Android (izin CAMERA, namespace, label)
├── lib/
│   ├── main.dart              # Titik masuk utama, inisialisasi intl locale id_ID & theme seed
│   ├── firebase_options.dart  # Placeholder / stub DefaultFirebaseOptions
│   ├── models/
│   │   ├── attendance_record.dart  # Model catatan presensi (immutable, JSON serialization)
│   │   └── user_profile.dart       # Model profil pengguna
│   ├── services/
│   │   ├── auth_services.dart      # Pembungkus Firebase Authentication
│   │   ├── attendance_service.dart # Logika data presensi (cache memori + SharedPreferences)
│   │   ├── firestore_service.dart  # Adapter tipis ke AttendanceService
│   │   ├── storage_services.dart   # PhotoStorage & StorageServices (kompresi & simpan lokal)
│   │   └── permission_service.dart # Pembungkus izin kamera (permission_handler)
│   ├── wrapper/
│   │   └── auth_wrapper.dart       # Pengarah navigasi berdasarkan authStateChanges
│   └── screens/
│       ├── config_error/
│       │   └── config_error_screen.dart # Layar petunjuk jika Firebase belum terkonfigurasi
│       ├── auth/
│       │   ├── login_screen.dart        # Layar masuk
│       │   ├── register_screen.dart     # Layar pendaftaran akun baru
│       │   └── widgets/
│       │       └── auth_text_field.dart # Komponen input teks autentikasi
│       ├── home/
│       │   ├── home_screen.dart         # Layar beranda (3 status: belum masuk, sudah masuk, pulang)
│       │   └── widgets/
│       │       ├── attendance_card.dart # Kartu status presensi harian
│       │       ├── action_button.dart   # Tombol dinamis Masuk / Pulang
│       │       ├── profile_card.dart    # Kartu info akun pengguna
│       │       ├── camera_button.dart   # Pengambil foto bukti presensi & dialog izin
│       │       ├── photo_viewer.dart    # Penampil foto layar penuh (InteractiveViewer zoom)
│       │       └── logout_dialog.dart   # Dialog konfirmasi keluar akun
│       └── history/
│           ├── history_screen.dart      # Layar daftar riwayat presensi
│           └── widgets/
│               └── record_card.dart     # Kartu item riwayat presensi & thumbnail
├── test/
│   ├── models/
│   │   ├── attendance_record_test.dart  # Pengujian model presensi & kalkulasi total jam
│   │   └── user_profile_test.dart       # Pengujian serialisasi model profil
│   └── widgets/
│       └── logout_dialog_test.dart      # Pengujian dialog konfirmasi keluar tanpa Firebase
└── README.md
```

---

## Batasan dan Ruang Lingkup Saat Ini

Aplikasi ini sengaja dibuat ringkas untuk tujuan pembelajaran:
* **Penyimpanan Presensi:** Lokal di perangkat menggunakan `SharedPreferences` dan cache memori (belum tersinkronisasi ke Cloud Firestore).
* **Penyimpanan Foto:** Disimpan secara lokal di direktori `attendance_photos` perangkat (tidak menggunakan Firebase Storage). Foto akan hilang jika data aplikasi dihapus atau aplikasi di-uninstall.
* **Fitur yang Sengaja Tidak Dibuat (Non-tujuan):**
  - Dashboard admin atau rekap seluruh pengguna.
  - Geofencing / validasi GPS lokasi presensi.
  - Verifikasi biometrik / wajah otomatis (face recognition).
  - Sistem shift kerja, penggajian, atau persetujuan izin cuti/sakit.
  - Ekspor laporan PDF/Excel.
  - Mode gelap khusus atau multi-bahasa (seluruh antarmuka menggunakan Bahasa Indonesia).
