import 'package:flutter_test/flutter_test.dart';
import 'package:koleksi_buku/data/repositories/fake_book_repository.dart';
import 'package:koleksi_buku/models/book.dart';
import 'package:koleksi_buku/viewmodels/book_form_view_model.dart';

import 'helpers.dart';

void main() {
  group('validasi', () {
    final vm = BookFormViewModel(FakeBookRepository());

    test('judul wajib diisi dan maksimal 100 karakter', () {
      expect(vm.validateTitle(''), isNotNull);
      expect(vm.validateTitle('   '), isNotNull);
      expect(vm.validateTitle(null), isNotNull);
      expect(vm.validateTitle('a' * 101), isNotNull);
      expect(vm.validateTitle('a' * 100), isNull);
      expect(vm.validateTitle('Flutter'), isNull);
    });

    test('penulis dan genre wajib diisi', () {
      expect(vm.validateAuthor(' '), isNotNull);
      expect(vm.validateAuthor('Andi'), isNull);
      expect(vm.validateGenre(''), isNotNull);
      expect(vm.validateGenre('Novel'), isNull);
    });

    test('status harus salah satu status yang tersedia', () {
      expect(vm.validateStatus('Asal'), isNotNull);
      expect(vm.validateStatus(null), isNotNull);
      for (final s in Book.availableStatuses) {
        expect(vm.validateStatus(s), isNull);
      }
    });

    test('rating opsional dan harus 0 sampai 5', () {
      expect(vm.validateRating(null), isNull);
      expect(vm.validateRating(0), isNull);
      expect(vm.validateRating(5), isNull);
      expect(vm.validateRating(-0.1), isNotNull);
      expect(vm.validateRating(5.1), isNotNull);
    });

    test('rating teks: kosong ok, bukan angka ditolak, koma diterima', () {
      expect(vm.validateRatingText(''), isNull);
      expect(vm.validateRatingText('abc'), isNotNull);
      expect(vm.validateRatingText('9'), isNotNull);
      expect(vm.validateRatingText('4,5'), isNull);
      expect(BookFormViewModel.parseRating('4,5'), 4.5);
      expect(BookFormViewModel.parseRating(''), isNull);
    });
  });

  group('mode tambah', () {
    test('nilai awal kosong dan bukan mode edit', () {
      final vm = BookFormViewModel(FakeBookRepository());

      expect(vm.isEditing, isFalse);
      expect(vm.initialTitle, '');
      expect(vm.initialStatus, Book.statusUnread);
    });

    test('save valid menambah buku (data di-trim)', () async {
      final repo = FakeBookRepository();
      final vm = BookFormViewModel(repo);

      final ok = await vm.save(
        title: '  Belajar Flutter ',
        author: ' Andi ',
        genre: ' Teknologi ',
        status: Book.statusReading,
        rating: 4,
      );

      final books = await repo.getBooks();
      expect(ok, isTrue);
      expect(books.length, 1);
      expect(books.first.title, 'Belajar Flutter');
      expect(books.first.author, 'Andi');
      expect(books.first.genre, 'Teknologi');
      expect(vm.errorMessage, isNull);
    });

    test('save dengan judul kosong ditolak dan tidak menyimpan', () async {
      final repo = FakeBookRepository();
      final vm = BookFormViewModel(repo);

      final ok = await vm.save(
        title: '',
        author: 'Andi',
        genre: 'Novel',
        status: Book.statusUnread,
      );

      expect(ok, isFalse);
      expect(vm.errorMessage, isNotNull);
      expect(await repo.getBooks(), isEmpty);
    });

    test('save dengan rating di luar rentang ditolak', () async {
      final repo = FakeBookRepository();
      final vm = BookFormViewModel(repo);

      final ok = await vm.save(
        title: 'A',
        author: 'B',
        genre: 'C',
        status: Book.statusUnread,
        rating: 6,
      );

      expect(ok, isFalse);
      expect(await repo.getBooks(), isEmpty);
    });

    test('repository gagal -> false, errorMessage terisi, isSaving false',
        () async {
      final vm = BookFormViewModel(FailingBookRepository());

      final ok = await vm.save(
        title: 'A',
        author: 'B',
        genre: 'C',
        status: Book.statusUnread,
      );

      expect(ok, isFalse);
      expect(vm.errorMessage, isNotNull);
      expect(vm.isSaving, isFalse);
    });
  });

  group('mode ubah', () {
    test('nilai awal berasal dari buku yang diedit', () async {
      final repo = FakeBookRepository(initialBooks: [bukuFlutter]);
      final book = (await repo.getBooks()).first;
      final vm = BookFormViewModel(repo, book: book);

      expect(vm.isEditing, isTrue);
      expect(vm.initialTitle, 'Belajar Flutter');
      expect(vm.initialStatus, Book.statusReading);
      expect(vm.initialRating, 4);
    });

    test('save memperbarui buku yang sama, bukan menambah baru', () async {
      final repo = FakeBookRepository(initialBooks: [bukuFlutter]);
      final book = (await repo.getBooks()).first;
      final vm = BookFormViewModel(repo, book: book);

      final ok = await vm.save(
        title: 'Flutter Lanjut',
        author: book.author,
        genre: book.genre,
        status: Book.statusFinished,
        rating: 5,
      );

      final books = await repo.getBooks();
      expect(ok, isTrue);
      expect(books.length, 1);
      expect(books.first.id, book.id);
      expect(books.first.title, 'Flutter Lanjut');
      expect(books.first.status, Book.statusFinished);
    });

    test('rating bisa dikosongkan saat ubah', () async {
      final repo = FakeBookRepository(initialBooks: [bukuFlutter]);
      final book = (await repo.getBooks()).first;
      final vm = BookFormViewModel(repo, book: book);

      await vm.save(
        title: book.title,
        author: book.author,
        genre: book.genre,
        status: book.status,
        rating: null,
      );

      expect((await repo.getBooks()).first.rating, isNull);
    });
  });
}
