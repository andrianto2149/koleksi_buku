import 'package:flutter_test/flutter_test.dart';
import 'package:koleksi_buku/data/fake_buku_repository.dart';
import 'package:koleksi_buku/models/buku.dart';

void main() {
  late FakeBukuRepository repository;

  setUp(() {
    repository = FakeBukuRepository();
  });

  Buku contohBuku({
    String judul = 'Belajar Flutter',
    String penulis = 'Andi',
    String genre = 'Teknologi',
    String statusBaca = 'Belum dibaca',
    double? rating,
  }) {
    return Buku(
      judul: judul,
      penulis: penulis,
      genre: genre,
      statusBaca: statusBaca,
      rating: rating,
    );
  }

  group('Pengujian Fake Buku Repository', () {
    test('Mengambil daftar buku saat masih kosong', () async {
      final hasil = await repository.getAll();

      expect(hasil, isEmpty);
    });

    test('Menambahkan buku baru', () async {
      final id = await repository.insert(contohBuku());

      final hasil = await repository.getAll();

      expect(id, 1);
      expect(hasil.length, 1);
      expect(hasil.first.judul, 'Belajar Flutter');
    });

    test('Mengambil buku berdasarkan ID', () async {
      final id = await repository.insert(contohBuku());

      final hasil = await repository.getById(id);

      expect(hasil, isNotNull);
      expect(hasil!.judul, 'Belajar Flutter');
    });

    test('Mengembalikan null jika ID tidak ditemukan', () async {
      final hasil = await repository.getById(999);

      expect(hasil, isNull);
    });

    test('Mengubah data buku', () async {
      final id = await repository.insert(contohBuku());

      final bukuBaru = Buku(
        id: id,
        judul: 'Belajar Dart',
        penulis: 'Budi',
        genre: 'Pemrograman',
        statusBaca: 'Selesai',
        rating: 5,
      );

      final jumlahDiubah = await repository.update(bukuBaru);

      final hasil = await repository.getById(id);

      expect(jumlahDiubah, 1);
      expect(hasil!.judul, 'Belajar Dart');
      expect(hasil.rating, 5);
    });

    test('Tidak mengubah buku jika ID tidak ditemukan', () async {
      final buku = Buku(
        id: 999,
        judul: 'Buku Tidak Ada',
        penulis: 'Andi',
        genre: 'Umum',
        statusBaca: 'Belum dibaca',
      );

      final hasil = await repository.update(buku);

      expect(hasil, 0);
    });

    test('Menghapus buku', () async {
      final id = await repository.insert(contohBuku());

      final jumlahDihapus = await repository.delete(id);

      final hasil = await repository.getAll();

      expect(jumlahDihapus, 1);
      expect(hasil, isEmpty);
    });

    test('Tidak menghapus buku jika ID tidak ditemukan', () async {
      final hasil = await repository.delete(999);

      expect(hasil, 0);
    });
  });
}
