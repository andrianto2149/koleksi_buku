import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/repositories/book_repository.dart';
import 'data/repositories/fake_book_repository.dart';
import 'viewmodels/book_list_view_model.dart';
import 'views/screens/book_list_screen.dart';

void main() {
  // Hari 1-4 : FakeBookRepository (data palsu, dibuat Peran 1).
  // Hari 5   : ganti dengan repository asli, mis.
  //            final BookRepository repository = LocalBookRepository(...);
  final BookRepository repository = FakeBookRepository();

  runApp(KoleksiBukuApp(repository: repository));
}

/// Root aplikasi. Repository diberikan dari luar (dependency injection)
/// sehingga mudah diganti: Fake saat pengembangan / test, asli saat rilis.
class KoleksiBukuApp extends StatelessWidget {
  const KoleksiBukuApp({super.key, required this.repository});

  final BookRepository repository;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // View membuat ViewModel form & detail sendiri dengan
        // context.read<BookRepository>(), karena keduanya per-screen.
        Provider<BookRepository>.value(value: repository),
        ChangeNotifierProvider<BookListViewModel>(
          create: (_) => BookListViewModel(repository)..loadBooks(),
        ),
      ],
      child: MaterialApp(
        title: 'Koleksi Buku',
        theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
        home: const BookListScreen(),
      ),
    );
  }
}
