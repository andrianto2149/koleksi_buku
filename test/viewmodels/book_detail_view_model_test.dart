import 'package:flutter_test/flutter_test.dart';
import 'package:koleksi_buku/data/repositories/fake_book_repository.dart';
import 'package:koleksi_buku/viewmodels/book_detail_view_model.dart';
import 'package:koleksi_buku/viewmodels/view_state.dart';

import 'helpers.dart';

void main() {
  test('loadBook menemukan buku -> state success', () async {
    final repo = FakeBookRepository(initialBooks: [bukuFlutter]);
    final id = (await repo.getBooks()).first.id!;
    final vm = BookDetailViewModel(repo, id);

    await vm.loadBook();

    expect(vm.state, ViewState.success);
    expect(vm.book!.title, 'Belajar Flutter');
  });

  test('ID tidak ditemukan -> state empty (isNotFound)', () async {
    final vm = BookDetailViewModel(FakeBookRepository(), 999);

    await vm.loadBook();

    expect(vm.state, ViewState.empty);
    expect(vm.isNotFound, isTrue);
    expect(vm.book, isNull);
  });

  test('repository gagal -> state error', () async {
    final vm = BookDetailViewModel(FailingBookRepository(), 1);

    await vm.loadBook();

    expect(vm.state, ViewState.error);
    expect(vm.errorMessage, isNotNull);
  });

  test('deleteBook menghapus data dari repository', () async {
    final repo = FakeBookRepository(initialBooks: [bukuFlutter]);
    final id = (await repo.getBooks()).first.id!;
    final vm = BookDetailViewModel(repo, id);

    final ok = await vm.deleteBook();

    expect(ok, isTrue);
    expect(await repo.getBooks(), isEmpty);
  });

  test('deleteBook gagal -> false dan errorMessage terisi', () async {
    final vm = BookDetailViewModel(FailingBookRepository(), 1);

    expect(await vm.deleteBook(), isFalse);
    expect(vm.errorMessage, isNotNull);
  });
}
