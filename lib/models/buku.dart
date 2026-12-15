class Buku {
  final int? id;
  final String judul;
  final String penulis;
  final String genre;
  final String statusBaca;
  final double? rating;

  const Buku({
    this.id,
    required this.judul,
    required this.penulis,
    required this.genre,
    required this.statusBaca,
    this.rating,
  });

  factory Buku.fromMap(Map<String, dynamic> map) {
    return Buku(
      id: map['id'] as int?,
      judul: map['judul'] as String,
      penulis: map['penulis'] as String,
      genre: map['genre'] as String,
      statusBaca: map['status_baca'] as String,
      rating: map['rating'] == null ? null : (map['rating'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'judul': judul,
      'penulis': penulis,
      'genre': genre,
      'status_baca': statusBaca,
      'rating': rating,
    };
  }

  Buku copyWith({
    int? id,
    String? judul,
    String? penulis,
    String? genre,
    String? statusBaca,
    double? rating,
  }) {
    return Buku(
      id: id ?? this.id,
      judul: judul ?? this.judul,
      penulis: penulis ?? this.penulis,
      genre: genre ?? this.genre,
      statusBaca: statusBaca ?? this.statusBaca,
      rating: rating ?? this.rating,
    );
  }
}
