import '../../models/book.dart';
import 'book_repository.dart';

/// Repository dengan data sementara untuk pengembangan dan unit test.
/// Data akan kembali ke kondisi awal ketika aplikasi dibuat ulang.
class FakeBookRepository implements BookRepository {
  final List<Book> _books = [];
  int _nextId = 1;

  FakeBookRepository({List<Book>? initialBooks}) {
    if (initialBooks != null) {
      for (final book in initialBooks) {
        final newBook = book.copyWith(id: book.id ?? _nextId);
        _books.add(newBook);
        if (newBook.id != null && newBook.id! >= _nextId) {
          _nextId = newBook.id! + 1;
        }
      }
    }
  }

  @override
  Future<List<Book>> getBooks() async {
    return List<Book>.unmodifiable(_books);
  }

  @override
  Future<Book?> getBookById(int id) async {
    for (final book in _books) {
      if (book.id == id) return book;
    }
    return null;
  }

  @override
  Future<void> addBook(Book book) async {
    _books.add(book.copyWith(id: _nextId++));
  }

  @override
  Future<void> updateBook(Book book) async {
    final index = _books.indexWhere((item) => item.id == book.id);
    if (index == -1) {
      throw StateError('Buku dengan ID ${book.id} tidak ditemukan.');
    }
    _books[index] = book;
  }

  @override
  Future<void> deleteBook(int id) async {
    _books.removeWhere((book) => book.id == id);
  }
}
