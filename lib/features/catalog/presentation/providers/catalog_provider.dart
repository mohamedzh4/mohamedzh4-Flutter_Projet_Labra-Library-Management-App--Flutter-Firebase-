import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../data/models/book_model.dart';
import '../../../../data/models/category_model.dart';
import '../../../../data/repositories/book_repository.dart';
import '../../../../data/repositories/category_repository.dart';

final categoriesProvider = StreamProvider<List<CategoryModel>>((ref) {
  return ref.watch(categoryRepositoryProvider).watchCategories();
});

final selectedCategoryProvider = StateProvider<String?>((ref) => null);

final searchQueryProvider = StateProvider<String>((ref) => '');

final booksProvider = StreamProvider<List<BookModel>>((ref) {
  final categoryId = ref.watch(selectedCategoryProvider);
  return Stream.fromFuture(
    ref.watch(bookRepositoryProvider).getBooks(
      categoryId: categoryId,
    ),
  );
});

final filteredBooksProvider = Provider<AsyncValue<List<BookModel>>>((ref) {
  final booksAsync = ref.watch(booksProvider);
  final searchQuery = ref.watch(searchQueryProvider);

  return booksAsync.when(
    data: (books) {
      if (searchQuery.isEmpty) return AsyncValue.data(books);
      final lowerQuery = searchQuery.toLowerCase();
      final filtered = books.where((book) {
        return book.title.toLowerCase().contains(lowerQuery) ||
            book.author.toLowerCase().contains(lowerQuery);
      }).toList();
      return AsyncValue.data(filtered);
    },
    loading: () => const AsyncValue.loading(),
    error: (err, stack) => AsyncValue.error(err, stack),
  );
});

final bookDetailProvider = StreamProvider.family<BookModel, String>((ref, bookId) {
  return ref.watch(bookRepositoryProvider).watchBook(bookId);
});

class CatalogNotifier extends StateNotifier<AsyncValue<List<BookModel>>> {
  final Ref _ref;
  final BookRepository _bookRepo;
  List<BookModel> _allBooks = [];
  bool _hasMore = true;
  bool _isLoading = false;
  DocumentSnapshot? _lastDoc;

  CatalogNotifier(this._ref, this._bookRepo) : super(const AsyncValue.loading()) {
    loadBooks();
  }

  Future<void> loadBooks({bool refresh = false}) async {
    if (_isLoading) return;

    if (refresh) {
      _lastDoc = null;
      _hasMore = true;
      _allBooks = [];
    }

    if (!_hasMore && !refresh) return;

    try {
      _isLoading = true;
      final categoryId = _ref.read(selectedCategoryProvider);
      final books = await _bookRepo.getBooks(
        categoryId: categoryId,
        lastDoc: refresh ? null : _lastDoc,
      );

      if (books.isEmpty) {
        _hasMore = false;
      } else {
        _lastDoc = await FirebaseFirestore.instance
            .collection(AppConstants.booksCollection)
            .doc(books.last.id)
            .get();
        _allBooks = refresh ? books : [..._allBooks, ...books];
      }

      state = AsyncValue.data([..._allBooks]);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    } finally {
      _isLoading = false;
    }
  }

  void filterByCategory(String? categoryId) {
    // Handled by selectedCategoryProvider
  }
}

final catalogProvider = StateNotifierProvider<CatalogNotifier, AsyncValue<List<BookModel>>>((ref) {
  return CatalogNotifier(ref, ref.watch(bookRepositoryProvider));
});
