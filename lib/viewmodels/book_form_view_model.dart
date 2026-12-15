import 'package:flutter/foundation.dart';

import '../data/repositories/book_repository.dart';
import '../models/book.dart';

/// ViewModel untuk form tambah / ubah buku.
///
/// Dibuat per-screen oleh View: `BookFormViewModel(repo)` untuk tambah,
/// `BookFormViewModel(repo, book: book)` untuk ubah.
/// Method `validateXxx` dapat dipasang langsung pada `validator` TextFormField.
class BookFormViewModel extends ChangeNotifier {
  BookFormViewModel(this._repository, {Book? book}) : _book = book;

  static const int maxTitleLength = 100;
  static const double minRating = 0;
  static const double maxRating = 5;

  final BookRepository _repository;
  final Book? _book;

  bool _isSaving = false;
  String? _errorMessage;
  bool _disposed = false;

  bool get isEditing => _book != null;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;

  // Nilai awal form (kosong saat tambah, terisi saat ubah).
  String get initialTitle => _book?.title ?? '';
  String get initialAuthor => _book?.author ?? '';
  String get initialGenre => _book?.genre ?? '';
  String get initialStatus => _book?.status ?? Book.statusUnread;
  double? get initialRating => _book?.rating;

  // ----------------------------------------------------------- validation
  // Mengembalikan pesan error, atau null jika valid.

  String? validateTitle(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Judul buku wajib diisi';
    if (text.length > maxTitleLength) {
      return 'Judul maksimal $maxTitleLength karakter';
    }
    return null;
  }

  String? validateAuthor(String? value) {
    if ((value?.trim() ?? '').isEmpty) return 'Penulis wajib diisi';
    return null;
  }

  String? validateGenre(String? value) {
    if ((value?.trim() ?? '').isEmpty) return 'Genre wajib diisi';
    return null;
  }

  String? validateStatus(String? value) {
    if (value == null || !Book.availableStatuses.contains(value)) {
      return 'Status baca tidak valid';
    }
    return null;
  }

  /// Rating bersifat opsional; jika diisi harus angka 0 - 5.
  String? validateRating(double? value) {
    if (value == null) return null;
    if (value.isNaN || value < minRating || value > maxRating) {
      return 'Rating harus antara 0 sampai 5';
    }
    return null;
  }

  /// Versi teks untuk TextFormField: kosong dianggap tidak ada rating.
  String? validateRatingText(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    final parsed = double.tryParse(text.replaceAll(',', '.'));
    if (parsed == null) return 'Rating harus berupa angka';
    return validateRating(parsed);
  }

  /// Mengubah teks rating menjadi angka; null jika kosong / tidak valid.
  static double? parseRating(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    return double.tryParse(text.replaceAll(',', '.'));
  }

  // --------------------------------------------------------------- action

  /// Memvalidasi lalu menyimpan (tambah atau ubah). True jika berhasil.
  /// Jika gagal, alasan tersedia di [errorMessage].
  Future<bool> save({
    required String title,
    required String author,
    required String genre,
    required String status,
    double? rating,
  }) async {
    if (_isSaving) return false;

    final invalid = validateTitle(title) ??
        validateAuthor(author) ??
        validateGenre(genre) ??
        validateStatus(status) ??
        validateRating(rating);
    if (invalid != null) {
      _errorMessage = invalid;
      _notify();
      return false;
    }

    _isSaving = true;
    _errorMessage = null;
    _notify();

    try {
      final book = Book(
        id: _book?.id,
        title: title.trim(),
        author: author.trim(),
        genre: genre.trim(),
        status: status,
        rating: rating,
      );
      if (isEditing) {
        await _repository.updateBook(book);
      } else {
        await _repository.addBook(book);
      }
      _isSaving = false;
      _notify();
      return true;
    } catch (e) {
      _isSaving = false;
      _errorMessage = 'Gagal menyimpan buku: $e';
      _notify();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    _notify();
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
