# CV Artha Techno — Aplikasi Manajemen Stok Barang (Android / Flutter)

Aplikasi manajemen stok barang masuk dan barang keluar secara **offline** untuk toko **CV Artha Techno** (Laptop, PC, Printer, Aksesori, dan Sparepart), dibangun dengan **Flutter**, **Dart**, **Riverpod**, **Drift (SQLite)**, dan **Material 3**.

---

## Akun PIN Bawaan (Default)

| Peran | PIN Default | Hak Akses |
|---|---|---|
| **Admin** | `123456` | Akses penuh: lihat/edit **harga beli**, margin, laporan pembelian, kelola pengguna, restore database |
| **Karyawan** | `111111` | Scan barcode, kelola barang & transaksi masuk/keluar/koreksi, laporan penjualan, backup database (harga beli disembunyikan) |

> Segera ubah PIN bawaan melalui menu **Pengaturan → Kelola Pengguna & PIN**.

---

## Fitur Utama

1. **Login PIN Multi-Pengguna** (Admin & Karyawan, PIN di-hash SHA-256).
2. **Dashboard**: Total unit stok, jumlah jenis barang, barang masuk/keluar hari ini, peringatan stok menipis, garansi/expired ≤ 30 hari, serta **tombol Scan Barcode besar**.
3. **Scan Barcode (`mobile_scanner`)**:
   - Jika barcode/nomor seri sudah terdaftar → langsung buka **Detail Barang** dengan tombol **Barang Masuk** & **Barang Keluar**.
   - Jika belum terdaftar → buka **Form Barang Baru** dengan barcode terisi otomatis; setelah disimpan langsung ke Detail Barang.
   - Tersedia **Input Barcode Manual** dan penanganan izin kamera ditolak.
4. **Master Data Barang**: Barcode/SKU, nama, kategori (`Laptop`, `PC`, `Printer`, `Aksesori`, `Sparepart`), merek, tipe, spesifikasi (prosesor, RAM, penyimpanan, lainnya), kondisi (`Baru`, `Bekas`, `Refurbished`, `Rusak`), tanggal masuk, tanggal expired/garansi opsional, harga beli/jual (Rupiah), stok & stok minimum, supplier, lokasi rak, foto, catatan, dan **nomor seri per unit** untuk Laptop/PC/Printer.
5. **Transaksi Atomik & Riwayat Permanen**:
   - **Barang Masuk** (menambah stok & mendaftarkan nomor seri).
   - **Barang Keluar** (alasan: `Terjual`, `Retur`, `Rusak`, `Dipakai Toko`; stok tidak boleh minus; nomor seri yang sudah keluar tidak bisa dikeluarkan lagi).
   - **Koreksi Stok** (mengoreksi kesalahan tanpa menghapus riwayat lama).
6. **Laporan**: Filter rentang tanggal & jenis transaksi, ekspor ke **Excel (`.xlsx`)** dan **PDF (`.pdf`)** lalu bagikan.
7. **Pengaturan**: Kelola pengguna & PIN (khusus Admin), **Backup** database `.sqlite`, dan **Restore** database dengan validasi header SQLite.

---

## Cara Menjalankan di Windows PowerShell

Ekstrak file zip ini ke folder kerja Anda, misalnya `C:\src\cv_artha_techno_stok`, lalu jalankan perintah berikut satu per satu:

```powershell
# 1. Masuk ke folder proyek
cd C:\src\cv_artha_techno_stok

# 2. Generate folder platform Android (file lib/ dan pubspec.yaml tetap aman)
flutter create . --platforms=android --org com.cvartatechno --project-name cv_artha_techno_stok

# 3. Unduh semua package
flutter pub get

# 4. Generate file kode database Drift (app_database.g.dart)
dart run build_runner build --delete-conflicting-outputs
```

### 5. Tambahkan Izin Kamera di Android

Buka file `android/app/src/main/AndroidManifest.xml`, lalu salin tag `<uses-permission>` dan `<uses-feature>` dari file [`android_setup/AndroidManifest_permissions.xml`](android_setup/AndroidManifest_permissions.xml) tepat di atas tag `<application ...>`.

Pastikan juga `minSdk` pada `android/app/build.gradle.kts` (atau `build.gradle`) minimal **21** (disarankan **23**).

### 6. Jalankan Aplikasi

Hubungkan HP Android (USB Debugging aktif) atau jalankan emulator, lalu:

```powershell
flutter run
```

### 7. Build File APK

Untuk membuat APK release yang siap dipasang di HP toko:

```powershell
flutter build apk --release
```

File APK akan tersedia di:
`build\app\outputs\flutter-apk\app-release.apk`

Atau APK per arsitektur (ukuran lebih kecil):

```powershell
flutter build apk --release --split-per-abi
```

---

## Struktur Folder

```text
lib/
├── main.dart
├── app.dart
├── core/
│   ├── constants/app_constants.dart
│   ├── database/
│   │   ├── app_database.dart
│   │   ├── database_provider.dart
│   │   └── daos/
│   │       ├── user_dao.dart
│   │       ├── item_dao.dart
│   │       ├── transaction_dao.dart
│   │       └── report_dao.dart
│   ├── theme/app_theme.dart
│   ├── utils/
│   │   ├── file_storage.dart
│   │   ├── formatters.dart
│   │   ├── security_utils.dart
│   │   └── validators.dart
│   └── widgets/
│       ├── app_scaffold.dart
│       ├── confirm_dialog.dart
│       └── empty_state.dart
└── features/
    ├── auth/
    ├── dashboard/
    ├── scanner/
    ├── items/
    ├── transactions/
    ├── reports/
    └── settings/
```
