import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:koleksi_buku/data/repositories/book_repository.dart';
import 'package:koleksi_buku/data/repositories/fake_book_repository.dart';
import 'package:koleksi_buku/viewmodels/book_list_view_model.dart';
import 'package:koleksi_buku/views/screens/book_detail_screen.dart';

import '../viewmodels/helpers.dart';

void main() {
  group('BookDetailScreen Widget Test', () {
    late FakeBookRepository repository;

    Future<void> tampilkanHalaman(
      WidgetTester tester, {
      int bookId = 1,
      FakeBookRepository? customRepository,
    }) async {
      repository = customRepository ??
          FakeBookRepository(
            initialBooks: [bukuFlutter, bukuLaskar],
          );

      final listViewModel = BookListViewModel(repository);
      await listViewModel.loadBooks();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            Provider<BookRepository>.value(
              value: repository,
            ),
            ChangeNotifierProvider<BookListViewModel>.value(
              value: listViewModel,
            ),
          ],
          child: MaterialApp(
            home: BookDetailScreen(bookId: bookId),
          ),
        ),
      );

      await tester.pumpAndSettle();
    }

    testWidgets('Menampilkan detail buku', (tester) async {
      await tampilkanHalaman(tester);

      expect(find.text('Detail Buku'), findsOneWidget);
      expect(find.text('Belajar Flutter'), findsOneWidget);
      expect(find.text('Andi'), findsWidgets);
      expect(find.text('Informasi Buku'), findsOneWidget);
      expect(find.text('Teknologi'), findsOneWidget);
      expect(find.text('Sedang dibaca'), findsOneWidget);
      expect(find.text('4.0 / 5'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Ubah Informasi Buku'),
        300,
        scrollable: find.byType(Scrollable).first,
      );

      expect(find.text('Ubah Informasi Buku'), findsOneWidget);
      expect(find.text('Hapus Buku'), findsOneWidget);
    });

    testWidgets(
      'Menampilkan pesan jika buku tidak ditemukan',
      (tester) async {
        await tampilkanHalaman(
          tester,
          bookId: 99,
        );

        expect(
          find.text('Buku tidak ditemukan'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'Menampilkan error jika gagal memuat buku',
      (tester) async {
        await tampilkanHalaman(
          tester,
          customRepository: FailingBookRepository(),
        );

        expect(
          find.text('Gagal memuat detail buku: Exception: gagal'),
          findsOneWidget,
        );
      },
    );

    testWidgets('Tombol coba lagi dapat digunakan', (tester) async {
      await tampilkanHalaman(
        tester,
        customRepository: FailingBookRepository(),
      );

      expect(
        find.text('Gagal memuat detail buku: Exception: gagal'),
        findsOneWidget,
      );

      await tester.tap(find.text('Coba Lagi'));
      await tester.pumpAndSettle();

      expect(
        find.text('Gagal memuat detail buku: Exception: gagal'),
        findsOneWidget,
      );
    });

    testWidgets(
      'Membatalkan konfirmasi hapus buku',
      (tester) async {
        await tampilkanHalaman(tester);

        await tester.scrollUntilVisible(
          find.text('Hapus Buku'),
          300,
          scrollable: find.byType(Scrollable).first,
        );

        await tester.tap(find.text('Hapus Buku'));
        await tester.pumpAndSettle();

        expect(find.text('Hapus Buku?'), findsOneWidget);

        await tester.tap(find.text('Batal'));
        await tester.pumpAndSettle();

        expect(find.text('Belajar Flutter'), findsOneWidget);
      },
    );

    testWidgets(
      'Menghapus buku setelah dikonfirmasi',
      (tester) async {
        await tampilkanHalaman(tester);

        await tester.scrollUntilVisible(
          find.text('Hapus Buku'),
          300,
          scrollable: find.byType(Scrollable).first,
        );

        await tester.tap(find.text('Hapus Buku'));
        await tester.pumpAndSettle();

        expect(find.text('Hapus Buku?'), findsOneWidget);

        await tester.tap(
          find.widgetWithText(ElevatedButton, 'Hapus'),
        );
        await tester.pumpAndSettle();

        expect(
          await repository.getBookById(1),
          isNull,
        );
      },
    );
  });
}
