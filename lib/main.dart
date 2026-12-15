import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/repositories/book_repository.dart';
import 'data/repositories/fake_book_repository.dart';
import 'viewmodels/book_list_view_model.dart';
import 'views/screens/book_list_screen.dart';

void main() {
  final BookRepository repository = FakeBookRepository();

  runApp(KoleksiBukuApp(repository: repository));
}

class KoleksiBukuApp extends StatelessWidget {
  const KoleksiBukuApp({super.key, required this.repository});

  final BookRepository repository;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<BookRepository>.value(value: repository),
        ChangeNotifierProvider<BookListViewModel>(
          create: (_) => BookListViewModel(repository)..loadBooks(),
        ),
      ],
      child: MaterialApp(
        title: 'Koleksi Buku',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF3949AB),
            brightness: Brightness.light,
          ),
          scaffoldBackgroundColor: const Color(0xFFF7F7FC),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFFF7F7FC),
            foregroundColor: Color(0xFF20245C),
            elevation: 0,
            centerTitle: true,
            titleTextStyle: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF20245C),
            ),
          ),
          cardTheme: CardThemeData(
            color: Colors.white,
            elevation: 2,
            shadowColor: Colors.black12,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFE0E0EC)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFE0E0EC)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: Color(0xFF3949AB),
                width: 1.8,
              ),
            ),
          ),
          floatingActionButtonTheme: const FloatingActionButtonThemeData(
            backgroundColor: Color(0xFF3949AB),
            foregroundColor: Colors.white,
            elevation: 4,
          ),
        ),
        home: const BookListScreen(),
      ),
    );
  }
}
