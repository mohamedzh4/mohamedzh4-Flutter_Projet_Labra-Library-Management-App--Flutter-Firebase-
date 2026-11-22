import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/models/borrow_model.dart';
import '../../../../data/models/book_model.dart';
import '../../../../data/repositories/borrow_repository.dart';
import '../../../../data/repositories/book_repository.dart';
import '../../../../data/repositories/category_repository.dart';

final dashboardStatsProvider = FutureProvider<Map<String, int>>((ref) async {
  return ref.watch(borrowRepositoryProvider).getStats();
});

final recentBorrowsProvider = FutureProvider<List<BorrowModel>>((ref) async {
  return ref.watch(borrowRepositoryProvider).getAllBorrows();
});

final allBorrowsProvider = StreamProvider<List<BorrowModel>>((ref) {
  return ref.watch(borrowRepositoryProvider).watchAllBorrows();
});

final dashboardBooksProvider = FutureProvider<List<BookModel>>((ref) async {
  return ref.watch(bookRepositoryProvider).getBooks();
});

class DashboardNotifier extends StateNotifier<AsyncValue<void>> {
  final BorrowRepository _borrowRepo;
  final BookRepository _bookRepo;
  final CategoryRepository _categoryRepo;

  DashboardNotifier({
    required BorrowRepository borrowRepo,
    required BookRepository bookRepo,
    required CategoryRepository categoryRepo,
  })  : _borrowRepo = borrowRepo,
        _bookRepo = bookRepo,
        _categoryRepo = categoryRepo,
        super(const AsyncValue.data(null));

  Future<void> approveBorrow(String borrowId) async {
    try {
      await _borrowRepo.approveBorrow(borrowId);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> rejectBorrow(String borrowId, {String? notes}) async {
    try {
      await _borrowRepo.rejectBorrow(borrowId, notes: notes);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> returnBorrow(String borrowId) async {
    try {
      await _borrowRepo.returnBorrow(borrowId);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> deleteBook(String bookId) async {
    try {
      await _bookRepo.deleteBook(bookId);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addCategory(String name, {String? iconName, String? colorHex}) async {
    try {
      await _categoryRepo.addCategory(name, iconName: iconName, colorHex: colorHex);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> deleteCategory(String id) async {
    try {
      await _categoryRepo.deleteCategory(id);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final dashboardControllerProvider = StateNotifierProvider<DashboardNotifier, AsyncValue<void>>((ref) {
  return DashboardNotifier(
    borrowRepo: ref.watch(borrowRepositoryProvider),
    bookRepo: ref.watch(bookRepositoryProvider),
    categoryRepo: ref.watch(categoryRepositoryProvider),
  );
});