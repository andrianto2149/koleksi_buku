import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/book_repository.dart';
import '../../models/book.dart';
import '../../viewmodels/book_detail_view_model.dart';
import '../../viewmodels/book_list_view_model.dart';
import '../../viewmodels/view_state.dart';
import '../widgets/loading_widget.dart';
import '../widgets/error_widget.dart';
import 'book_form_screen.dart';

class BookDetailScreen extends StatelessWidget {
  const BookDetailScreen({
    super.key,
    required this.bookId,
  });

  final int bookId;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => BookDetailViewModel(
        context.read<BookRepository>(),
        bookId,
      )..loadBook(),
      child: const _BookDetailContent(),
    );
  }
}

class _BookDetailContent extends StatelessWidget {
  const _BookDetailContent();

  static const blue = Color(0xFF2456A6);
  static const darkBlue = Color(0xFF183B70);

  Future<void> _editBook(BuildContext context, Book book) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => BookFormScreen(book: book),
      ),
    );

    if (result == true && context.mounted) {
      await context.read<BookDetailViewModel>().loadBook();
    }
  }

  Future<void> _deleteBook(
    BuildContext context,
    BookDetailViewModel detailVm,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        title: const Text('Hapus Buku?'),
        content: const Text(
          'Buku ini akan dihapus dari koleksi. '
          'Yakin ingin melanjutkan?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final success = await detailVm.deleteBook();

    if (!context.mounted) return;

    if (success) {
      await context.read<BookListViewModel>().loadBooks();
      if (context.mounted) Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            detailVm.errorMessage ?? 'Gagal menghapus buku',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<BookDetailViewModel>();

    return Scaffold(
      backgroundColor: const Color(0xFFF2F6FC),
      appBar: AppBar(
        title: const Text('Detail Buku'),
        backgroundColor: const Color(0xFFF2F6FC),
        foregroundColor: darkBlue,
        elevation: 0,
      ),
      body: _buildBody(context, vm),
    );
  }

  Widget _buildBody(
    BuildContext context,
    BookDetailViewModel vm,
  ) {
    switch (vm.state) {
      case ViewState.loading:
        return const LoadingWidget();

      case ViewState.error:
        return ErrorWidgetView(
          message: vm.errorMessage ?? 'Terjadi kesalahan',
          onRetry: vm.loadBook,
        );

      case ViewState.empty:
        return const Center(
          child: Text('Buku tidak ditemukan'),
        );

      case ViewState.success:
        final book = vm.book!;

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
          children: [
            // Sampul buku ilustratif
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 32,
              ),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF2456A6),
                    Color(0xFF477BC5),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                children: [
                  Container(
                    width: 112,
                    height: 138,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white30,
                        width: 1.5,
                      ),
                    ),
                    child: const Icon(
                      Icons.menu_book_rounded,
                      size: 70,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    book.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    book.author,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 15,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Informasi Buku',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: darkBlue,
              ),
            ),

            const SizedBox(height: 14),

            // Informasi buku
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFFE5ECF5),
                ),
              ),
              child: Column(
                children: [
                  _detailRow(
                    Icons.person_outline,
                    'Penulis',
                    book.author,
                  ),
                  const Divider(height: 25),
                  _detailRow(
                    Icons.category_outlined,
                    'Genre',
                    book.genre,
                  ),
                  const Divider(height: 25),
                  _detailRow(
                    Icons.bookmark_outline,
                    'Status',
                    book.status,
                  ),
                  const Divider(height: 25),
                  _detailRow(
                    Icons.star_outline_rounded,
                    'Rating',
                    book.rating == null
                        ? 'Belum diberi rating'
                        : '${book.rating!.toStringAsFixed(1)} / 5',
                    iconColor: const Color(0xFFFFB300),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // Tombol edit
            SizedBox(
              height: 53,
              child: ElevatedButton.icon(
                onPressed: () => _editBook(context, book),
                style: ElevatedButton.styleFrom(
                  backgroundColor: blue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.edit_rounded),
                label: const Text(
                  'Ubah Informasi Buku',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Tombol hapus
            SizedBox(
              height: 53,
              child: OutlinedButton.icon(
                onPressed: () => _deleteBook(context, vm),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red.shade700,
                  side: BorderSide(
                    color: Colors.red.shade200,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.delete_outline_rounded),
                label: const Text(
                  'Hapus Buku',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        );
    }
  }

  Widget _detailRow(
    IconData icon,
    String label,
    String value, {
    Color iconColor = blue,
  }) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: const Color(0xFFEAF1FC),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: iconColor, size: 22),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.blueGrey,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: darkBlue,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
