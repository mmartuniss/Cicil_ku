# Cicilku (`cicil_ku`)

**Cicilku** adalah aplikasi Flutter satu halaman (*single-page application*) untuk simulasi dan formulir pengajuan cicilan barang elektronik. Aplikasi ini dikembangkan menggunakan pendekatan **Input – Proses – Output (IPO)** serta pengelolaan formulir dan *local state handling* pada Flutter (`StatefulWidget`, `GlobalKey<FormState>`, `TextEditingController`, dan `FocusNode`).

## Tujuan Aplikasi

Aplikasi ini dibuat untuk memenuhi **Modul Praktikum & Tugas Individual 04** mata kuliah Pemrograman Perangkat Bergerak, dengan tujuan menyediakan antarmuka formulir pengajuan cicilan elektronik yang interaktif, tervalidasi secara *real-time*, mampu menghitung simulasi angsuran secara otomatis, serta bebas *RenderFlex overflow* saat *soft keyboard* aktif.

## Daftar Fitur (16 Fitur Unik)

### Fitur Utama
1. **Input Data Pemohon & Pembiayaan**: Formulir 4 field (`NIK`, `Nomor WhatsApp`, `Harga Barang`, dan `Uang Muka (DP)`).
2. **Pilihan Tenor Cicilan**: Pemilihan lama cicilan `3`, `6`, atau `12` bulan menggunakan widget `ChoiceChip`.
3. **Kalkulasi Cicilan Real-Time**: Perhitungan otomatis **Pokok Pinjaman** (`Harga Barang - DP`), **Total Bunga** (`1,5%` flat per bulan × Tenor), dan **Cicilan per Bulan** tanpa tombol hitung.
4. **Submit & Validasi Formulir**: Tombol **Hitung Simulasi & Ajukan** untuk memvalidasi seluruh input sebelum menampilkan hasil pengajuan.

### Subfitur
5. **Validasi NIK 16 Digit**: Validasi *real-time* menggunakan Regex `r'^[0-9]{16}$'` dengan `TextInputType.number`.
6. **Validasi Nomor WhatsApp**: Validasi *real-time* format seluler Indonesia (`08...` / `+628...`) menggunakan Regex `r'^(\+62|0)8[1-9][0-9]{7,10}$'`.
7. **Validasi Harga Barang Minimum**: Memastikan harga barang berupa angka valid minimal `Rp1.000.000`.
8. **Validasi Silang (*Cross-Field*) Uang Muka (DP)**: Memastikan DP minimal `20%` dari Harga Barang dan harus lebih kecil dari Harga Barang, serta otomatis diperbarui saat Harga Barang berubah.
9. **Penanganan Input Kosong & Tidak Valid**: Menampilkan `-` pada panel ringkasan ketika input kosong atau belum valid sehingga aplikasi tidak mengalami *crash*.
10. **Navigasi Fokus Keyboard (`Next` & `Done`)**: Perpindahan fokus berurutan (`NIK` → `Nomor WhatsApp` → `Harga Barang` → `Uang Muka (DP)`) melalui tombol `Next`, dan menutup keyboard pada `Done`.
11. **Validasi Terpadu Sebelum Submit**: Pengecekan ulang seluruh validator melalui `_formKey.currentState?.validate()` saat tombol pengajuan ditekan.

### Fitur Pendukung
12. **Dialog Konfirmasi (`AlertDialog`)**: Menampilkan dialog **Pengajuan Berhasil!** berisi ringkasan NIK, WhatsApp, Tenor, Pokok, Bunga, dan Cicilan per Bulan beserta tombol `Tutup`.
13. **Parsing & Format Mata Uang Rupiah**: Membersihkan pemisah ribuan pada input angka dan memformat output ke format `Rp1.000.000`.
14. **Smart Keyboard Dismiss**: Menutup keyboard saat mengetuk area kosong di luar form (`GestureDetector`) maupun saat menggulir layar (`ScrollViewKeyboardDismissBehavior.onDrag`).
15. **Auto-Scroll & Anti-Overflow**: Menggunakan `SafeArea`, `resizeToAvoidBottomInset: true`, `SingleChildScrollView`, dan `scrollPadding` agar field tetap terlihat saat keyboard muncul.
16. **Manajemen Siklus Hidup Memori (`dispose`)**: Melepas *listener* serta membersihkan seluruh 4 `TextEditingController` dan 4 `FocusNode` pada `dispose()`.

> **Catatan**: Seluruh data pada aplikasi ini bersifat sementara di memori (*local state*). Aplikasi tidak menggunakan database, backend, REST API, Firebase, autentikasi, maupun penyimpanan riwayat permanen.

## Teknologi yang Digunakan

- **Framework**: Flutter `3.47.4` (`stable`)
- **Bahasa Pemrograman**: Dart `3.13.3` (`sdk: ^3.13.3`)
- **UI & State**: Material Design 3 (`useMaterial3: true`), `StatefulWidget` + `setState`
- **Aset Font Lokal**: `Roboto` (`roboto-regular.ttf`, `roboto-medium.ttf`, `roboto-bold.ttf`)
- **Konfigurasi Web**: CanvasKit lokal (`web/flutter_bootstrap.js`)

## Struktur Folder Project

```text
cicil_ku/
├── assets/
│   └── fonts/
│       ├── roboto-bold.ttf
│       ├── roboto-medium.ttf
│       └── roboto-regular.ttf
├── lib/
│   ├── main.dart
│   └── pages/
│       └── installment_application_page.dart
├── test/
│   └── widget_test.dart
├── android/
├── web/
│   ├── flutter_bootstrap.js
│   └── index.html
├── pubspec.yaml
└── README.md
```

## Persyaratan & Cara Menjalankan

### 1. Instalasi Dependensi
Pastikan Flutter SDK sudah terinstal dan berjalan normal (`flutter doctor`), lalu jalankan:

```bash
flutter pub get
```

### 2. Menjalankan Aplikasi
Untuk menjalankan pada emulator Android atau perangkat yang terhubung:

```bash
flutter run
```

Atau tentukan target perangkat secara spesifik (misalnya emulator Android atau Chrome):

```bash
flutter run -d emulator-5554
flutter run -d chrome
```

### 3. Menjalankan Analisis & Pengujian
Untuk memeriksa kualitas kode dan menjalankan seluruh 7 *widget test*:

```bash
flutter analyze
flutter test
```

### 4. Membangun APK (Debug & Release)
Untuk membangun APK versi Debug:

```bash
flutter build apk --debug
```

Untuk membangun APK versi Release:

```bash
flutter build apk --release
```

*(Catatan: Konfigurasi `release` pada `android/app/build.gradle.kts` saat ini menggunakan debug signing bawaan Flutter untuk keperluan pengujian/demo lokal).*
