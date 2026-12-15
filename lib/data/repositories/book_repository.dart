import '../../models/book.dart';

/// Kontrak akses data buku.
/// ViewModel hanya berkomunikasi dengan repository ini,
/// bukan langsung dengan database.
abstract class BookRepository {
  Future<List<Book>> getBooks();

  Future<Book?> getBookById(int id);

  Future<void> addBook(Book book);

  Future<void> updateBook(Book book);

  Future<void> deleteBook(int id);
}
