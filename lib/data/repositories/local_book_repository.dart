import '../../models/book.dart';
import '../datasources/book_local_data_source.dart';
import 'book_repository.dart';

/// Implementasi repository yang menyimpan data secara permanen
/// pada perangkat menggunakan SQLite.
class LocalBookRepository implements BookRepository {
  final BookLocalDataSource _dataSource;

  LocalBookRepository(this._dataSource);

  @override
  Future<List<Book>> getBooks() {
    return _dataSource.getBooks();
  }

  @override
  Future<Book?> getBookById(int id) {
    return _dataSource.getBookById(id);
  }

  @override
  Future<void> addBook(Book book) async {
    await _dataSource.insertBook(book);
  }

  @override
  Future<void> updateBook(Book book) async {
    final affectedRows = await _dataSource.updateBook(book);
    if (affectedRows == 0) {
      throw StateError('Buku dengan ID ${book.id} tidak ditemukan.');
    }
  }

  @override
  Future<void> deleteBook(int id) async {
    await _dataSource.deleteBook(id);
  }
}
