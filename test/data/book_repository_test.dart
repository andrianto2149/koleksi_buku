import 'package:flutter_test/flutter_test.dart';
import 'package:koleksi_buku/data/repositories/fake_book_repository.dart';
import 'package:koleksi_buku/models/book.dart';

void main() {
  late FakeBookRepository repository;

  setUp(() {
    repository = FakeBookRepository();
  });

  Book contohBuku({
    String title = 'Belajar Flutter',
    String author = 'Andi',
    String genre = 'Teknologi',
    String status = Book.statusUnread,
    double? rating,
  }) {
    return Book(
      title: title,
      author: author,
      genre: genre,
      status: status,
      rating: rating,
    );
  }

  group('Pengujian FakeBookRepository', () {
    test('Mengambil daftar buku saat masih kosong', () async {
      expect(await repository.getBooks(), isEmpty);
    });

    test('Menambahkan buku baru dan memberi ID otomatis', () async {
      await repository.addBook(contohBuku());

      final hasil = await repository.getBooks();

      expect(hasil.length, 1);
      expect(hasil.first.id, 1);
      expect(hasil.first.title, 'Belajar Flutter');
    });

    test('ID buku bertambah untuk setiap buku baru', () async {
      await repository.addBook(contohBuku());
      await repository.addBook(contohBuku(title: 'Buku Kedua'));

      final hasil = await repository.getBooks();

      expect(hasil.map((b) => b.id), [1, 2]);
    });

    test('Mengambil buku berdasarkan ID', () async {
      await repository.addBook(contohBuku());

      final hasil = await repository.getBookById(1);

      expect(hasil, isNotNull);
      expect(hasil!.title, 'Belajar Flutter');
    });

    test('Mengembalikan null jika ID tidak ditemukan', () async {
      expect(await repository.getBookById(999), isNull);
    });

    test('Mengubah data buku', () async {
      await repository.addBook(contohBuku());

      await repository.updateBook(const Book(
        id: 1,
        title: 'Belajar Dart',
        author: 'Budi',
        genre: 'Pemrograman',
        status: Book.statusFinished,
        rating: 5,
      ));

      final hasil = await repository.getBookById(1);
      expect(hasil!.title, 'Belajar Dart');
      expect(hasil.status, Book.statusFinished);
      expect(hasil.rating, 5);
    });

    test('Mengubah buku yang tidak ada melempar StateError', () async {
      const buku = Book(
        id: 999,
        title: 'Buku Tidak Ada',
        author: 'Andi',
        genre: 'Umum',
        status: Book.statusUnread,
      );

      expect(() => repository.updateBook(buku), throwsStateError);
    });

    test('Menghapus buku', () async {
      await repository.addBook(contohBuku());

      await repository.deleteBook(1);

      expect(await repository.getBooks(), isEmpty);
    });

    test('Menghapus ID yang tidak ada tidak mengubah data', () async {
      await repository.addBook(contohBuku());

      await repository.deleteBook(999);

      expect((await repository.getBooks()).length, 1);
    });
  });
}
