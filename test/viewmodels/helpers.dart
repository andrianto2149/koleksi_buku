import 'package:koleksi_buku/data/repositories/fake_book_repository.dart';
import 'package:koleksi_buku/models/book.dart';

/// Repository yang selalu melempar error, untuk menguji state error.
class FailingBookRepository extends FakeBookRepository {
  @override
  Future<List<Book>> getBooks() async => throw Exception('gagal');

  @override
  Future<Book?> getBookById(int id) async => throw Exception('gagal');

  @override
  Future<void> addBook(Book book) async => throw Exception('gagal');

  @override
  Future<void> updateBook(Book book) async => throw Exception('gagal');

  @override
  Future<void> deleteBook(int id) async => throw Exception('gagal');
}

const bukuFlutter = Book(
  title: 'Belajar Flutter',
  author: 'Andi',
  genre: 'Teknologi',
  status: Book.statusReading,
  rating: 4,
);

const bukuLaskar = Book(
  title: 'Laskar Pelangi',
  author: 'Andrea Hirata',
  genre: 'Novel',
  status: Book.statusFinished,
  rating: 5,
);

const bukuDart = Book(
  title: 'Dasar Dart',
  author: 'Budi',
  genre: 'Teknologi',
  status: Book.statusUnread,
);
