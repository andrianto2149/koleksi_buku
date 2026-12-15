import 'package:flutter_test/flutter_test.dart';
import 'package:koleksi_buku/data/repositories/fake_book_repository.dart';
import 'package:koleksi_buku/models/book.dart';
import 'package:koleksi_buku/viewmodels/book_list_view_model.dart';
import 'package:koleksi_buku/viewmodels/view_state.dart';

import 'helpers.dart';

void main() {
  BookListViewModel buatViewModel() => BookListViewModel(
        FakeBookRepository(
            initialBooks: [bukuFlutter, bukuLaskar, bukuDart]),
      );

  group('loadBooks', () {
    test('state awal adalah loading', () {
      expect(BookListViewModel(FakeBookRepository()).state, ViewState.loading);
    });

    test('data ada -> state success dan berisi semua buku', () async {
      final vm = buatViewModel();
      await vm.loadBooks();

      expect(vm.state, ViewState.success);
      expect(vm.books.length, 3);
      expect(vm.errorMessage, isNull);
    });

    test('data kosong -> state empty', () async {
      final vm = BookListViewModel(FakeBookRepository());
      await vm.loadBooks();

      expect(vm.state, ViewState.empty);
      expect(vm.isEmpty, isTrue);
      expect(vm.books, isEmpty);
    });

    test('repository gagal -> state error dengan pesan', () async {
      final vm = BookListViewModel(FailingBookRepository());
      await vm.loadBooks();

      expect(vm.state, ViewState.error);
      expect(vm.hasError, isTrue);
      expect(vm.errorMessage, isNotNull);
    });

    test('memberi notifikasi loading lalu hasil', () async {
      final vm = buatViewModel();
      final states = <ViewState>[];
      vm.addListener(() => states.add(vm.state));

      await vm.loadBooks();

      expect(states, [ViewState.loading, ViewState.success]);
    });
  });

  group('deleteBook', () {
    test('menghapus buku dan memuat ulang daftar', () async {
      final vm = buatViewModel();
      await vm.loadBooks();

      final ok = await vm.deleteBook(vm.books.first.id!);

      expect(ok, isTrue);
      expect(vm.books.length, 2);
    });

    test('menghapus buku terakhir -> state empty', () async {
      final vm = BookListViewModel(
          FakeBookRepository(initialBooks: [bukuFlutter]));
      await vm.loadBooks();

      await vm.deleteBook(vm.books.first.id!);

      expect(vm.state, ViewState.empty);
    });

    test('gagal menghapus -> false dan errorMessage terisi', () async {
      final vm = BookListViewModel(FailingBookRepository());

      final ok = await vm.deleteBook(1);

      expect(ok, isFalse);
      expect(vm.errorMessage, isNotNull);
    });
  });

  group('pencarian', () {
    test('mencari berdasarkan judul (tidak peka huruf besar/kecil)', () async {
      final vm = buatViewModel();
      await vm.loadBooks();

      vm.setSearchQuery('laskar');

      expect(vm.books.map((b) => b.title), ['Laskar Pelangi']);
    });

    test('mencari berdasarkan penulis', () async {
      final vm = buatViewModel();
      await vm.loadBooks();

      vm.setSearchQuery('budi');

      expect(vm.books.map((b) => b.title), ['Dasar Dart']);
    });

    test('kata kunci tidak cocok -> hasNoResults, state tetap success',
        () async {
      final vm = buatViewModel();
      await vm.loadBooks();

      vm.setSearchQuery('zzz');

      expect(vm.books, isEmpty);
      expect(vm.hasNoResults, isTrue);
      expect(vm.state, ViewState.success);
    });

    test('kata kunci hanya spasi diabaikan', () async {
      final vm = buatViewModel();
      await vm.loadBooks();

      vm.setSearchQuery('   ');

      expect(vm.books.length, 3);
      expect(vm.hasActiveFilter, isFalse);
    });
  });

  group('filter', () {
    test('filter status', () async {
      final vm = buatViewModel();
      await vm.loadBooks();

      vm.setStatusFilter(Book.statusFinished);

      expect(vm.books.map((b) => b.title), ['Laskar Pelangi']);
    });

    test('filter genre', () async {
      final vm = buatViewModel();
      await vm.loadBooks();

      vm.setGenreFilter('Teknologi');

      expect(vm.books.length, 2);
    });

    test('pencarian dan filter digabung (AND)', () async {
      final vm = buatViewModel();
      await vm.loadBooks();

      vm.setGenreFilter('Teknologi');
      vm.setSearchQuery('flutter');

      expect(vm.books.map((b) => b.title), ['Belajar Flutter']);
    });

    test('availableGenres unik dan terurut', () async {
      final vm = buatViewModel();
      await vm.loadBooks();

      expect(vm.availableGenres, ['Novel', 'Teknologi']);
    });

    test('clearFilters mengembalikan semua buku', () async {
      final vm = buatViewModel();
      await vm.loadBooks();
      vm.setSearchQuery('flutter');
      vm.setStatusFilter(Book.statusReading);

      vm.clearFilters();

      expect(vm.books.length, 3);
      expect(vm.hasActiveFilter, isFalse);
    });

    test('filter tetap berlaku setelah loadBooks ulang', () async {
      final vm = buatViewModel();
      await vm.loadBooks();
      vm.setGenreFilter('Novel');

      await vm.loadBooks();

      expect(vm.books.length, 1);
    });
  });
}
