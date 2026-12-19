# 📚 Aplikasi Koleksi Buku

## Deskripsi
Aplikasi Koleksi Buku adalah aplikasi berbasis Flutter yang dibuat untuk membantu pengguna mengelola koleksi buku secara digital. Aplikasi ini dikembangkan menggunakan bahasa Dart dengan menerapkan arsitektur Model-View-ViewModel (MVVM).

## Fitur Aplikasi
- Menampilkan daftar koleksi buku.
- Mencari buku.
- Memfilter buku.
- Melihat detail informasi buku.
- Menambahkan buku baru.
- Mengubah informasi buku.
- Menghapus buku dengan konfirmasi.
- Mengatur status membaca dan rating buku.
- Validasi pada form buku.
- Menampilkan kondisi loading, error, dan data kosong.

## Teknologi
- Flutter
- Dart
- Provider
- SQLite (implementasi repository lokal)
- Arsitektur MVVM

## Struktur Project

```text
lib/
├── data/
│   ├── datasources/
│   └── repositories/
├── models/
├── viewmodels/
├── views/
│   ├── screens/
│   └── widgets/
└── main.dart

test/
├── data/
├── view/
└── viewmodels/
```

## Arsitektur MVVM

1. **Model:** Mengatur struktur dan data buku.
2. **View:** Menampilkan halaman dan menangani interaksi pengguna.
3. **ViewModel:** Mengelola state dan logika aplikasi.
4. **Repository:** Menjadi penghubung antara ViewModel dan sumber data.

## Pembagian Tugas Kelompok

| Role | Bagian | Tanggung Jawab |
|---|---|---|
| Role 1 | Model dan Data | Mengelola model dan sumber data |
| Role 2 | ViewModel | Mengelola logika dan state aplikasi |
| Role 3 | View | Membuat tampilan dan widget testing |

## Cara Menjalankan Project

1. Clone repository:

```bash
git clone https://github.com/andrianto2149/koleksi_buku.git
```

2. Masuk ke folder project:

```bash
cd koleksi_buku
```

3. Instal dependency:

```bash
flutter pub get
```

4. Jalankan aplikasi:

```bash
flutter run
```

Untuk menjalankan melalui Chrome:

```bash
flutter run -d chrome
```

## Pengujian

Menjalankan seluruh pengujian:

```bash
flutter test
```

Memeriksa kode:

```bash
flutter analyze
```

## Dokumentasi Penggunaan AI

Catatan penggunaan AI selama pengerjaan proyek terdapat pada file `AI_LOG.md`.

## Repository GitHub

https://github.com/andrianto2149/koleksi_buku

## Anggota Kelompok

1. Nama: Andrianto – NIM: 362558302149
2. Nama: M. Madany Ifkar – NIM: 362558302071
3. Nama: Novia Syahrani – NIM: 362558302144

