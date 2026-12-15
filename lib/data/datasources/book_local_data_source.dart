import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as path;

import '../../models/book.dart';

/// Mengelola koneksi dan operasi SQLite untuk tabel buku.
class BookLocalDataSource {
  static const String _databaseName = 'koleksi_buku.db';
  static const int _databaseVersion = 1;
  static const String tableName = 'books';

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;

    final databaseDirectory = await getDatabasesPath();
    final databasePath = path.join(databaseDirectory, _databaseName);

    _database = await openDatabase(
      databasePath,
      version: _databaseVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $tableName (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            author TEXT NOT NULL,
            genre TEXT NOT NULL,
            status TEXT NOT NULL,
            rating REAL
          )
        ''');
      },
    );

    return _database!;
  }

  Future<List<Book>> getBooks() async {
    final db = await database;
    final result = await db.query(tableName, orderBy: 'id DESC');
    return result.map(Book.fromMap).toList();
  }

  Future<Book?> getBookById(int id) async {
    final db = await database;
    final result = await db.query(
      tableName,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isEmpty) return null;
    return Book.fromMap(result.first);
  }

  Future<int> insertBook(Book book) async {
    final db = await database;
    return db.insert(tableName, book.toMap());
  }

  Future<int> updateBook(Book book) async {
    if (book.id == null) {
      throw ArgumentError('ID buku wajib tersedia untuk proses update.');
    }

    final db = await database;
    return db.update(
      tableName,
      book.toMap(),
      where: 'id = ?',
      whereArgs: [book.id],
    );
  }

  Future<int> deleteBook(int id) async {
    final db = await database;
    return db.delete(
      tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}
