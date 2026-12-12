# Inventaris Lab Komputer

**Aplikasi Inventaris Laboratorium Komputer berbasis Flutter**

APK ini merupakan pengembangan aplikasi Inventaris Lab Komputer untuk membantu menampilkan dan memeriksa data perangkat laboratorium komputer (TUGAS yang telah lalau). Aplikasi ini juga dikembangkan sebagai implementasi Praktikum 3: **Menampilkan Data dari Internet (Web Service atau Cloud) dengan Flutter**.

## Tujuan Proyek

Menerapkan pengambilan data dari internet menggunakan HTTP, mengolah data JSON menjadi objek Dart, mengelola state menggunakan Provider, dan menampilkan data secara dinamis pada aplikasi Flutter.

## Sumber Data

Data inventaris disediakan dalam format JSON melalui repository GitHub:

- Repository sumber data: https://github.com/tantotan69/inventaris-lab-api
- File JSON: `inventaris.json`
- Akses data: GitHub Raw
- Metode request: HTTP GET

Aplikasi mengambil data inventaris secara online dari sumber JSON tersebut.

## Arsitektur Aplikasi

Aplikasi menerapkan pola **Model – Provider – UI**.

### 1. Model

File: `lib/models/barang_model.dart`

Berfungsi untuk:
- Mendefinisikan struktur data kategori inventaris.
- Mendefinisikan struktur data setiap unit barang.
- Melakukan parsing JSON menjadi objek Dart.

### 2. Provider

File: `lib/providers/barang_provider.dart`

Berfungsi untuk:
- Mengirim HTTP GET ke sumber data GitHub Raw.
- Mengolah respons JSON menggunakan Model.
- Menyimpan data inventaris dalam state aplikasi.
- Mengelola status loading dan error.
- Memberitahukan perubahan state menggunakan `notifyListeners()`.

### 3. UI (User Interface)

File: `lib/pages/daftar_barang_page.dart`

Berfungsi untuk:
- Menampilkan data inventaris menggunakan `Consumer`.
- Menampilkan indikator loading.
- Menampilkan pesan kesalahan ketika pengambilan data gagal.
- Menyediakan tombol refresh dan coba lagi.
- Menampilkan kategori inventaris dalam bentuk GridView.

## Fitur Aplikasi

1. Login pengguna.
2. Menampilkan kategori Komputer PC, Monitor, Keyboard, dan Mouse.
3. Mengambil data inventaris dari GitHub Raw.
4. Parsing data JSON menggunakan Model.
5. State management menggunakan Provider.
6. Menampilkan data secara dinamis menggunakan Consumer.
7. Indikator loading ketika mengambil data.
8. Penanganan kesalahan koneksi internet.
9. Refresh data dari sumber internet.
10. Pemeriksaan kondisi komponen perangkat.
11. Perhitungan rating hasil pemeriksaan perangkat.
12. Menampilkan status kondisi setiap unit inventaris.

## Teknologi yang Digunakan

| Teknologi | Kegunaan |
|---|---|
| Flutter | Framework pengembangan aplikasi |
| Dart | Bahasa pemrograman |
| HTTP | Mengambil data dari internet |
| JSON | Format pertukaran data |
| Provider | State management |
| ChangeNotifier | Notifikasi perubahan state |
| GitHub Raw | Sumber data JSON |
| Firebase Authentication | Autentikasi pengguna |
| Rive | Animasi pada halaman login |

## Struktur Folder Utama

```text
lib/
├── models/
│   └── barang_model.dart
│
├── providers/
│   └── barang_provider.dart
│
├── pages/
│   ├── login_page.dart
│   ├── daftar_barang_page.dart
│   ├── detail_barang_page.dart
│   ├── pemeriksaan_pc_page.dart
│   ├── pemeriksaan_perangkat_page.dart
│   └── rating_utils.dart
│
├── main.dart
└── firebase_options.dart
```

## Alur Pengambilan Data

1. Pengguna membuka halaman daftar inventaris.
2. Aplikasi memanggil fungsi `fetchBarang()` pada Provider.
3. Provider mengirim HTTP GET ke GitHub Raw.
4. Server mengembalikan data JSON.
5. Model melakukan parsing JSON menjadi objek Dart.
6. Provider menyimpan hasil pengambilan data.
7. Provider memanggil `notifyListeners()`.
8. Consumer mendeteksi perubahan state dan memperbarui tampilan aplikasi.

## Pengujian

Pengujian dilakukan langsung pada perangkat Android dengan beberapa skenario:

- Pengujian pengambilan data ketika internet aktif.
- Pengujian tombol refresh.
- Pengujian ketika koneksi internet terputus menggunakan Mode Pesawat.
- Pengujian pesan kesalahan dan tombol Coba Lagi.
- Pengujian pemulihan koneksi dan pengambilan data kembali.
- Pengujian tampilan kategori dan detail inventaris.

## Tujuan Pembelajaran Praktikum

Melalui proyek ini, mahasiswa diharapkan memahami proses pengambilan data dari internet, parsing JSON, penggunaan Model, pengelolaan state menggunakan Provider, serta rendering data secara dinamis pada aplikasi Flutter.

## Identitas Proyek

- **Nama Proyek:** Inventaris Lab Komputer
- **Platform:** Android
- **Framework:** Flutter
- **Jenis Praktikum:** Praktikum 3 – Menampilkan Data dari Internet
- **Repository:** https://github.com/tantotan69/inventaris-lab-komputer

---

**Catatan:** Data rating hasil pemeriksaan perangkat pada implementasi saat ini masih disimpan sementara di memori aplikasi dan belum menggunakan penyimpanan database permanen.
