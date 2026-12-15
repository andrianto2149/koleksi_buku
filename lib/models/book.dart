/// Model utama untuk data koleksi buku.
class Book {
  final int? id;
  final String title;
  final String author;
  final String genre;
  final String status;
  final double? rating;

  const Book({
    this.id,
    required this.title,
    required this.author,
    required this.genre,
    required this.status,
    this.rating,
  });

  static const String statusUnread = 'Belum dibaca';
  static const String statusReading = 'Sedang dibaca';
  static const String statusFinished = 'Selesai';

  static const List<String> availableStatuses = [
    statusUnread,
    statusReading,
    statusFinished,
  ];

  /// Mengubah data dari database menjadi objek Book.
  factory Book.fromMap(Map<String, dynamic> map) {
    return Book(
      id: map['id'] as int?,
      title: map['title'] as String,
      author: map['author'] as String,
      genre: map['genre'] as String,
      status: map['status'] as String,
      rating: map['rating'] == null
          ? null
          : (map['rating'] as num).toDouble(),
    );
  }

  /// Mengubah objek Book menjadi data yang dapat disimpan.
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'author': author,
      'genre': genre,
      'status': status,
      'rating': rating,
    };
  }

  Book copyWith({
    int? id,
    String? title,
    String? author,
    String? genre,
    String? status,
    double? rating,
    bool clearRating = false,
  }) {
    return Book(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      genre: genre ?? this.genre,
      status: status ?? this.status,
      rating: clearRating ? null : (rating ?? this.rating),
    );
  }
}
