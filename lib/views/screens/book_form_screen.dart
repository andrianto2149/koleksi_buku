import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/book_repository.dart';
import '../../models/book.dart';
import '../../viewmodels/book_form_view_model.dart';

class BookFormScreen extends StatelessWidget {
  const BookFormScreen({super.key, this.book});

  final Book? book;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => BookFormViewModel(
        context.read<BookRepository>(),
        book: book,
      ),
      child: const _BookFormContent(),
    );
  }
}

class _BookFormContent extends StatefulWidget {
  const _BookFormContent();

  @override
  State<_BookFormContent> createState() => _BookFormContentState();
}

class _BookFormContentState extends State<_BookFormContent> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  final _genreController = TextEditingController();
  final _ratingController = TextEditingController();

  String _status = Book.statusUnread;
  bool _initialized = false;

  static const blue = Color(0xFF2456A6);
  static const darkBlue = Color(0xFF183B70);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_initialized) {
      final vm = context.read<BookFormViewModel>();

      _titleController.text = vm.initialTitle;
      _authorController.text = vm.initialAuthor;
      _genreController.text = vm.initialGenre;
      _ratingController.text = vm.initialRating?.toString() ?? '';
      _status = vm.initialStatus;

      _initialized = true;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _genreController.dispose();
    _ratingController.dispose();
    super.dispose();
  }

  Future<void> _save(BookFormViewModel vm) async {
    if (!_formKey.currentState!.validate()) return;

    final success = await vm.save(
      title: _titleController.text,
      author: _authorController.text,
      genre: _genreController.text,
      status: _status,
      rating: BookFormViewModel.parseRating(_ratingController.text),
    );

    if (!mounted) return;

    if (success) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(vm.errorMessage ?? 'Gagal menyimpan buku'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
    String? hint,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: blue),
      filled: true,
      fillColor: const Color(0xFFF8FAFE),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 17,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE0E9F5)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE0E9F5)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: blue, width: 1.7),
      ),
    );
  }

  Widget _sectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: darkBlue,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 13,
            color: Colors.blueGrey,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<BookFormViewModel>();

    return Scaffold(
      backgroundColor: const Color(0xFFF2F6FC),
      appBar: AppBar(
        title: Text(vm.isEditing ? 'Ubah Buku' : 'Tambah Buku'),
        backgroundColor: const Color(0xFFF2F6FC),
        foregroundColor: darkBlue,
        elevation: 0,
      ),
      body: AbsorbPointer(
        absorbing: vm.isSaving,
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
            children: [
              // Header biru
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF2456A6),
                      Color(0xFF477BC5),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 62,
                      height: 62,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.menu_book_rounded,
                        color: Colors.white,
                        size: 34,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            vm.isEditing
                                ? 'Perbarui Koleksi'
                                : 'Buku Baru',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            vm.isEditing
                                ? 'Perbarui informasi buku milikmu.'
                                : 'Lengkapi informasi buku yang ingin disimpan.',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              _sectionTitle(
                'Informasi Buku',
                'Isi informasi utama dari buku yang kamu miliki.',
              ),

              const SizedBox(height: 18),

              // Form utama
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE5ECF5)),
                ),
                child: Column(
                  children: [
                    TextFormField(
                      controller: _titleController,
                      decoration: _inputDecoration(
                        label: 'Judul Buku',
                        icon: Icons.menu_book_rounded,
                        hint: 'Masukkan judul buku',
                      ),
                      maxLength: BookFormViewModel.maxTitleLength,
                      validator: vm.validateTitle,
                    ),

                    const SizedBox(height: 12),

                    TextFormField(
                      controller: _authorController,
                      decoration: _inputDecoration(
                        label: 'Penulis',
                        icon: Icons.person_outline_rounded,
                        hint: 'Masukkan nama penulis',
                      ),
                      validator: vm.validateAuthor,
                    ),

                    const SizedBox(height: 18),

                    TextFormField(
                      controller: _genreController,
                      decoration: _inputDecoration(
                        label: 'Genre',
                        icon: Icons.category_outlined,
                        hint: 'Contoh: Fiksi, Pendidikan',
                      ),
                      validator: vm.validateGenre,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              _sectionTitle(
                'Detail Bacaan',
                'Atur status membaca dan rating buku.',
              ),

              const SizedBox(height: 18),

              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE5ECF5)),
                ),
                child: Column(
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: _status,
                      isExpanded: true,
                      decoration: _inputDecoration(
                        label: 'Status Baca',
                        icon: Icons.bookmark_outline_rounded,
                      ),
                      items: Book.availableStatuses.map((status) {
                        return DropdownMenuItem(
                          value: status,
                          child: Text(status),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _status = value);
                        }
                      },
                      validator: vm.validateStatus,
                    ),

                    const SizedBox(height: 18),

                    TextFormField(
                      controller: _ratingController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: _inputDecoration(
                        label: 'Rating (Opsional)',
                        icon: Icons.star_outline_rounded,
                        hint: 'Contoh: 4.5',
                      ),
                      validator: vm.validateRatingText,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  '* Rating boleh dikosongkan jika belum ingin memberi penilaian.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.blueGrey,
                  ),
                ),
              ),

              if (vm.errorMessage != null) ...[
                const SizedBox(height: 16),
                Text(
                  vm.errorMessage!,
                  style: const TextStyle(color: Colors.red),
                ),
              ],

              const SizedBox(height: 28),

              // Tombol simpan
              SizedBox(
                height: 54,
                child: ElevatedButton.icon(
                  onPressed: vm.isSaving ? null : () => _save(vm),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: blue,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: Colors.blueGrey,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    elevation: 2,
                  ),
                  icon: vm.isSaving
                      ? const SizedBox(
                          width: 19,
                          height: 19,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.save_rounded),
                  label: Text(
                    vm.isSaving
                        ? 'Menyimpan...'
                        : vm.isEditing
                            ? 'Simpan Perubahan'
                            : 'Simpan Buku',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
