import 'package:flutter/foundation.dart';

import '../data/repositories/book_repository.dart';
import '../models/book.dart';
import 'view_state.dart';

/// ViewModel untuk halaman detail satu buku.
///
/// Dibuat per-screen oleh View: `BookDetailViewModel(repo, bookId)..loadBook()`.
/// State `empty` berarti buku dengan ID tersebut tidak ditemukan.
class BookDetailViewModel extends ChangeNotifier {
  BookDetailViewModel(this._repository, this.bookId);

  final BookRepository _repository;
  final int bookId;

  Book? _book;
  ViewState _state = ViewState.loading;
  String? _errorMessage;
  bool _disposed = false;

  Book? get book => _book;
  ViewState get state => _state;
  bool get isLoading => _state == ViewState.loading;
  bool get isNotFound => _state == ViewState.empty;
  bool get hasError => _state == ViewState.error;
  String? get errorMessage => _errorMessage;

  /// Memuat (atau memuat ulang, mis. setelah diubah) data buku.
  Future<void> loadBook() async {
    _state = ViewState.loading;
    _errorMessage = null;
    _notify();

    try {
      _book = await _repository.getBookById(bookId);
      _state = _book == null ? ViewState.empty : ViewState.success;
    } catch (e) {
      _errorMessage = 'Gagal memuat detail buku: $e';
      _state = ViewState.error;
    }
    _notify();
  }

  /// Menghapus buku ini. True jika berhasil.
  Future<bool> deleteBook() async {
    try {
      await _repository.deleteBook(bookId);
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menghapus buku: $e';
      _notify();
      return false;
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
