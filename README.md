# KostKu - Sistem Manajemen Kost

Aplikasi mobile dan web untuk mengelola properti kost secara digital. Dirancang untuk memudahkan pemilik kost dalam mengelola kamar, penyewa, pembayaran, dan laporan keuangan.

## Demo Aplikasi

### Video Demo & Download
| [Video Demo (YouTube)](https://youtu.be/EABOicJcVB8) | [Download APK](https://drive.google.com/file/d/1AK3F_jUTKIv7JBzbVZRyDBhLPZ3AQwMW/view?usp=sharing) |
|:---:|:---:|

### Screenshots
| Login | Dashboard | Properti |
|:---:|:---:|:---:|
| <img src="assets/images/screenshots/auth.png" width="200" /> | <img src="assets/images/screenshots/dashboard.png" width="200" /> | <img src="assets/images/screenshots/property.png" width="200" /> |

| Tambah Kamar | Detail Kamar | Edit Kamar |
|:---:|:---:|:---:|
| <img src="assets/images/screenshots/tambah-kamar.png" width="200" /> | <img src="assets/images/screenshots/detail-kamar.png" width="200" /> | <img src="assets/images/screenshots/edit-kamar.png" width="200" /> |

| Tambah Penyewa | Pembayaran | Analitik |
|:---:|:---:|:---:|
| <img src="assets/images/screenshots/tambah-penyewa.png" width="200" /> | <img src="assets/images/screenshots/payment.png" width="200" /> | <img src="assets/images/screenshots/analytics.png" width="200" /> |

## Tentang Aplikasi

KostKu adalah aplikasi manajemen kost yang menyediakan solusi lengkap untuk operasional harian pengelolaan rumah kost. Aplikasi ini membantu pemilik kost memantau properti, mencatat penyewa, melacak pembayaran, dan menghasilkan laporan.

## Fitur Utama

### Manajemen Properti dan Kamar
- Tambah, edit, lihat, dan hapus data kamar
- Catat detail kamar seperti tipe, harga, fasilitas, dan status ketersediaan
- Unggah dan kelola foto kamar
- Pembaruan status kamar secara real-time (tersedia, terisi, dalam perbaikan)
- Statistik dinamis menampilkan total kamar, kamar terisi, dan kamar tersedia

### Manajemen Penyewa
- Pendaftaran penyewa dengan informasi lengkap
- Unggah foto KTP dan foto profil
- Penugasan penyewa ke kamar tertentu
- Pencatatan tanggal check-in dan check-out dengan lokasi GPS
- Penyimpanan informasi kontak darurat
- Pemantauan tanggal berakhir kontrak dengan notifikasi otomatis
- Tampilan detail penyewa termasuk penugasan kamar dan riwayat pembayaran
- Integrasi panggilan telepon langsung

### Pencatatan Pembayaran
- Catat pembayaran sewa bulanan
- Perhitungan otomatis jumlah pembayaran berdasarkan harga kamar
- Pelacakan status pembayaran (lunas, tertunda, terlambat)
- Unggah foto bukti pembayaran
- Riwayat pembayaran untuk setiap penyewa
- Deteksi pembayaran terlambat dan notifikasi
- Statistik dinamis menampilkan total pendapatan, pembayaran tertunda, dan jumlah keterlambatan

### Analitik dan Laporan
- Visualisasi tingkat hunian dengan grafik
- Pelacakan pendapatan bulanan
- Pemantauan tingkat penagihan pembayaran
- Ringkasan keuangan dan statistik
- Ekspor laporan ke format PDF

### Notifikasi
- Pengingat otomatis untuk kontrak yang akan berakhir (7 hari dan 3 hari sebelumnya)
- Notifikasi pembayaran terlambat
- Penanganan izin notifikasi sistem

## Teknologi yang Digunakan

- Framework: Flutter 3.9.2
- Bahasa: Dart
- State Management: Riverpod 2.6.1
- Database Lokal: SQLite (sqflite)
- Desain UI: Material Design 3 dengan tema kustom
- Grafik: FL Chart 0.70.1
- Penanganan Gambar: Image Picker, Photo View
- Layanan Lokasi: Geolocator, Geocoding
- Notifikasi: Flutter Local Notifications
- Pembuatan PDF: PDF 3.11.1, Printing 5.13.3
- Tambahan: Google Fonts, URL Launcher, File Picker, Share Plus

## Skema Database 

**Tabel Rooms**
- id, number, type, price, status, facilities, description, photo_url, created_at

**Tabel Tenants**
- id, name, phone, email, emergency_contact_name, emergency_contact_phone, room_id, check_in_date, check_in_location, check_out_date, check_out_location, contract_end_date, ktp_photo_url, profile_photo_url, created_at

**Tabel Payments**
- id, tenant_id, amount, payment_date, month, year, status, notes, receipt_photo_url, created_at

## Struktur Proyek

```
lib/
├── core/
│   ├── constants/        # Konstanta aplikasi
│   ├── database/         # SQLite database helper
│   ├── theme/           # Konfigurasi tema aplikasi
│   └── utils/           # Fungsi utilitas (format mata uang, tanggal)
├── features/
│   ├── auth/            # Modul autentikasi
│   ├── property/        # Manajemen properti dan kamar
│   │   ├── data/        # Model dan repository
│   │   ├── providers/   # State provider Riverpod
│   │   └── presentation/ # Halaman UI dan widget
│   ├── tenant/          # Manajemen penyewa
│   │   ├── data/
│   │   ├── providers/
│   │   └── presentation/
│   ├── payment/         # Pencatatan pembayaran
│   │   ├── data/
│   │   ├── providers/
│   │   └── presentation/
│   └── notification/    # Layanan notifikasi
└── shared/              # Komponen UI bersama
```

## Instalasi dan Setup

### Persyaratan
- Flutter SDK 3.9.2 atau lebih tinggi
- Dart SDK 3.0 atau lebih tinggi
- Android Studio atau VS Code dengan ekstensi Flutter

### Langkah Instalasi

1. Clone repository
```bash
git clone https://github.com/NDh4anu/kostku
cd kostku
```

2. Install dependencies
```bash
flutter pub get
```

3. Jalankan aplikasi
```bash
# Untuk Chrome (web)
flutter run -d chrome

# Untuk macOS desktop
flutter run -d macos

# Untuk Android
flutter run -d android

# Untuk iOS
flutter run -d ios
```

## Cara Penggunaan

### Setup Pertama Kali
1. Jalankan aplikasi
2. Masukkan password default: admin123
3. Anda akan diarahkan ke dashboard utama

### Mengelola Kamar
- Navigasi ke tab "Property"
- Klik tombol floating action button (+) untuk menambah kamar baru
- Isi detail kamar dan unggah foto
- Edit atau hapus kamar dengan mengetuk kartu kamar

### Mengelola Penyewa
- Navigasi ke tab "Tenant"
- Klik tombol floating action button (+) untuk mendaftarkan penyewa baru
- Unggah dokumen yang diperlukan (KTP, foto profil)
- Aktifkan layanan lokasi saat check-in penyewa
- Lihat detail penyewa dengan mengetuk kartu mereka

### Mencatat Pembayaran
- Navigasi ke tab "Payment"
- Klik tombol floating action button (+) untuk mencatat pembayaran
- Pilih penyewa (kamar dan harga otomatis terisi)
- Unggah bukti pembayaran jika tersedia
- Status pembayaran akan diperbarui secara otomatis

## Platform yang Didukung

- Android (didukung penuh)
- iOS (didukung penuh)
- Web/Chrome (didukung penuh dengan adaptasi khusus platform)
- macOS (didukung, ada sedikit masalah pada image picker)
- Windows (belum diuji)
- Linux (belum diuji)

## Masalah yang Diketahui

- Image picker pada macOS desktop mungkin tidak bekerja dengan baik
- Platform web menggunakan mekanisme penyimpanan berbeda (IndexedDB daripada file system)

## Keamanan

- Autentikasi berbasis password sederhana
- Semua data disimpan secara lokal menggunakan SQLite
- Tidak ada sinkronisasi cloud (saat ini)
- Data pengguna tetap berada di perangkat