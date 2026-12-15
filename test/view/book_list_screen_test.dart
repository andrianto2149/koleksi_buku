import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:koleksi_buku/models/book.dart';
import 'package:koleksi_buku/data/repositories/book_repository.dart';
import 'package:koleksi_buku/data/repositories/fake_book_repository.dart';
import 'package:koleksi_buku/viewmodels/book_list_view_model.dart';
import 'package:koleksi_buku/views/screens/book_list_screen.dart';

import '../viewmodels/helpers.dart';

void main() {
  group('BookListScreen Widget Test', () {
    late FakeBookRepository repository;

    Future<void> tampilkanHalaman(
      WidgetTester tester,
    ) async {
      repository = FakeBookRepository(
        initialBooks: [
          bukuFlutter,
          bukuLaskar,
          bukuDart,
        ],
      );

      final viewModel = BookListViewModel(repository);
      await viewModel.loadBooks();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            Provider<BookRepository>.value(
              value: repository,
            ),
            ChangeNotifierProvider<BookListViewModel>.value(
              value: viewModel,
            ),
          ],
          child: const MaterialApp(
            home: BookListScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();
    }

    testWidgets(
      'Menampilkan judul halaman dan daftar buku',
      (tester) async {
        await tampilkanHalaman(tester);

        expect(find.text('Koleksi Buku'), findsOneWidget);
        expect(find.text('Daftar Buku'), findsOneWidget);
        expect(find.text('Belajar Flutter'), findsOneWidget);
        expect(find.text('Laskar Pelangi'), findsOneWidget);

        await tester.drag(
          find.byType(ListView),
          const Offset(0, -500),
        );
        await tester.pumpAndSettle();

        expect(find.text('Dasar Dart'), findsOneWidget);
      },
    );

    testWidgets(
      'Menampilkan tombol tambah buku',
      (tester) async {
        await tampilkanHalaman(tester);

        expect(find.text('Tambah Buku'), findsOneWidget);
        expect(find.byIcon(Icons.add_rounded), findsOneWidget);
      },
    );

    testWidgets(
      'Pencarian dapat menemukan buku',
      (tester) async {
        await tampilkanHalaman(tester);

        await tester.enterText(
          find.byType(TextField).first,
          'Flutter',
        );

        await tester.pumpAndSettle();

        expect(find.text('Belajar Flutter'), findsOneWidget);
        expect(find.text('Laskar Pelangi'), findsNothing);
        expect(find.text('Dasar Dart'), findsNothing);
      },
    );

    testWidgets(
      'Menampilkan pesan ketika buku tidak ditemukan',
      (tester) async {
        await tampilkanHalaman(tester);

        await tester.enterText(
          find.byType(TextField).first,
          'Buku Tidak Ada',
        );

        await tester.pumpAndSettle();

        expect(
          find.text('Buku tidak ditemukan'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'Filter status dapat digunakan',
      (tester) async {
        await tampilkanHalaman(tester);

        await tester.tap(
          find.byType(DropdownButtonFormField<String?>).first,
        );

        await tester.pumpAndSettle();

        await tester.tap(
          find.text(Book.statusFinished).last,
        );

        await tester.pumpAndSettle();

        expect(find.text('Laskar Pelangi'), findsOneWidget);
        expect(find.text('Belajar Flutter'), findsNothing);
        expect(find.text('Dasar Dart'), findsNothing);
      },
    );
  });
}
