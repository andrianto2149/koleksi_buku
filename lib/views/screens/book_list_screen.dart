import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/book.dart';
import '../../viewmodels/book_list_view_model.dart';
import '../../viewmodels/view_state.dart';
import 'book_detail_screen.dart';
import 'book_form_screen.dart';
import '../widgets/book_card.dart';
import '../widgets/loading_widget.dart';
import '../widgets/empty_widget.dart';
import '../widgets/error_widget.dart';

class BookListScreen extends StatelessWidget {
  const BookListScreen({super.key});

  Future<void> _openForm(BuildContext context) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const BookFormScreen(),
      ),
    );

    if (result == true && context.mounted) {
      await context.read<BookListViewModel>().loadBooks();
    }
  }

  Future<void> _openDetail(BuildContext context, Book book) async {
    if (book.id == null) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BookDetailScreen(bookId: book.id!),
      ),
    );

    if (context.mounted) {
      await context.read<BookListViewModel>().loadBooks();
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<BookListViewModel>();
    const blue = Color(0xFF2456A6);
    const darkBlue = Color(0xFF183B70);

    return Scaffold(
      backgroundColor: const Color(0xFFF2F6FC),
      body: SafeArea(
        child: Column(
          children: [
            // Header aplikasi
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
              child: Row(
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: blue,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Icon(
                      Icons.menu_book_rounded,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Koleksi Buku',
                          style: TextStyle(
                            fontSize: 27,
                            fontWeight: FontWeight.bold,
                            color: darkBlue,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Atur dan jelajahi koleksi bacaanmu.',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.blueGrey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE1EBFA),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.library_books_rounded,
                          color: blue,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${vm.books.length} buku',
                          style: const TextStyle(
                            color: darkBlue,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Pencarian
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: TextField(
                onChanged: vm.setSearchQuery,
                decoration: InputDecoration(
                  hintText: 'Cari judul atau nama penulis...',
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: blue,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 18),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(
                      color: Color(0xFFE0E9F5),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(
                      color: blue,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Filter
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFE5ECF5)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.tune_rounded,
                          color: blue,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Filter Koleksi',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: darkBlue,
                          ),
                        ),
                        const Spacer(),
                        if (vm.hasActiveFilter)
                          TextButton.icon(
                            onPressed: vm.clearFilters,
                            icon: const Icon(Icons.refresh, size: 17),
                            label: const Text('Reset'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String?>(
                            initialValue: vm.statusFilter,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Status Buku',
                              prefixIcon: Icon(Icons.bookmark_outline),
                              border: OutlineInputBorder(),
                            ),
                            items: [
                              const DropdownMenuItem<String?>(
                                value: null,
                                child: Text('Semua'),
                              ),
                              ...Book.availableStatuses.map(
                                (status) => DropdownMenuItem<String?>(
                                  value: status,
                                  child: Text(status),
                                ),
                              ),
                            ],
                            onChanged: vm.setStatusFilter,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String?>(
                            initialValue: vm.genreFilter,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Genre Buku',
                              prefixIcon: Icon(Icons.category_outlined),
                              border: OutlineInputBorder(),
                            ),
                            items: [
                              const DropdownMenuItem<String?>(
                                value: null,
                                child: Text('Semua'),
                              ),
                              ...vm.availableGenres.map(
                                (genre) => DropdownMenuItem<String?>(
                                  value: genre,
                                  child: Text(genre),
                                ),
                              ),
                            ],
                            onChanged: vm.setGenreFilter,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 22),

            // Judul daftar buku
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  const Text(
                    'Daftar Buku',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: darkBlue,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${vm.books.length} koleksi',
                    style: const TextStyle(
                      color: Colors.blueGrey,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // Konten daftar buku
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: _buildContent(context, vm),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        backgroundColor: blue,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Tambah Buku',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, BookListViewModel vm) {
    switch (vm.state) {
      case ViewState.loading:
        return const LoadingWidget();

      case ViewState.error:
        return ErrorWidgetView(
          message: vm.errorMessage ?? 'Terjadi kesalahan',
          onRetry: vm.loadBooks,
        );

      case ViewState.empty:
        return const EmptyWidget();

      case ViewState.success:
        if (vm.hasNoResults) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.search_off_rounded,
                  size: 58,
                  color: Colors.blueGrey,
                ),
                SizedBox(height: 12),
                Text(
                  'Buku tidak ditemukan',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Coba kata kunci atau filter lainnya.',
                  style: TextStyle(color: Colors.blueGrey),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: vm.loadBooks,
          child: ListView.builder(
            padding: const EdgeInsets.only(
              top: 4,
              bottom: 100,
            ),
            itemCount: vm.books.length,
            itemBuilder: (context, index) {
              final book = vm.books[index];

              return BookCard(
                book: book,
                onTap: () => _openDetail(context, book),
              );
            },
          ),
        );
    }
  }
}
