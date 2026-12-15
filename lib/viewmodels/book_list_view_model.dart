import 'package:flutter/foundation.dart';

import '../data/repositories/book_repository.dart';
import '../models/book.dart';
import 'view_state.dart';

/// ViewModel untuk halaman daftar buku.
///
/// Tanggung jawab: memuat data, menghapus data, serta pencarian (kata kunci)
/// dan filter (status baca / genre). Tidak memuat kode widget / BuildContext.
class BookListViewModel extends ChangeNotifier {
  BookListViewModel(this._repository);

  final BookRepository _repository;

  List<Book> _books = [];
  ViewState _state = ViewState.loading;
  String? _errorMessage;
  String _searchQuery = '';
  String? _statusFilter;
  String? _genreFilter;
  bool _disposed = false;

  // ---------------------------------------------------------------- state

  ViewState get state => _state;
  bool get isLoading => _state == ViewState.loading;
  bool get isEmpty => _state == ViewState.empty;
  bool get hasError => _state == ViewState.error;
  String? get errorMessage => _errorMessage;

  /// Seluruh buku tanpa pencarian/filter.
  List<Book> get allBooks => List<Book>.unmodifiable(_books);

  /// Buku yang sudah dikenai pencarian dan filter. Gunakan ini di View.
  List<Book> get books {
    final query = _searchQuery.trim().toLowerCase();
    return List<Book>.unmodifiable(_books.where((book) {
      if (_statusFilter != null && book.status != _statusFilter) return false;
      if (_genreFilter != null && book.genre != _genreFilter) return false;
      if (query.isEmpty) return true;
      return book.title.toLowerCase().contains(query) ||
          book.author.toLowerCase().contains(query);
    }));
  }

  String get searchQuery => _searchQuery;
  String? get statusFilter => _statusFilter;
  String? get genreFilter => _genreFilter;

  bool get hasActiveFilter =>
      _searchQuery.trim().isNotEmpty ||
      _statusFilter != null ||
      _genreFilter != null;

  /// True jika ada buku tetapi tidak ada yang cocok dengan pencarian/filter.
  bool get hasNoResults =>
      _state == ViewState.success && hasActiveFilter && books.isEmpty;

  /// Daftar genre unik (urut abjad) untuk pilihan filter.
  List<String> get availableGenres {
    final genres = _books.map((book) => book.genre).toSet().toList()..sort();
    return genres;
  }

  // -------------------------------------------------------------- actions

  /// Memuat ulang data dari repository. Juga dipakai sebagai tombol "coba lagi".
  Future<void> loadBooks() async {
    _state = ViewState.loading;
    _errorMessage = null;
    _notify();

    try {
      _books = await _repository.getBooks();
      _state = _books.isEmpty ? ViewState.empty : ViewState.success;
    } catch (e) {
      _errorMessage = 'Gagal memuat data buku: $e';
      _state = ViewState.error;
    }
    _notify();
  }

  /// Menghapus buku lalu memuat ulang daftar.
  /// Mengembalikan false (dan mengisi [errorMessage]) jika gagal.
  Future<bool> deleteBook(int id) async {
    try {
      await _repository.deleteBook(id);
    } catch (e) {
      _errorMessage = 'Gagal menghapus buku: $e';
      _notify();
      return false;
    }
    await loadBooks();
    return true;
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    _notify();
  }

  void setStatusFilter(String? status) {
    _statusFilter = status;
    _notify();
  }

  void setGenreFilter(String? genre) {
    _genreFilter = genre;
    _notify();
  }

  void clearFilters() {
    _searchQuery = '';
    _statusFilter = null;
    _genreFilter = null;
    _notify();
  }

  // ------------------------------------------------------------- internal

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
