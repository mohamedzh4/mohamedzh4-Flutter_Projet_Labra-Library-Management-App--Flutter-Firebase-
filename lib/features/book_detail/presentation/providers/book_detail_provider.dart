import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/models/comment_model.dart';
import '../../../../data/models/like_model.dart';
import '../../../../data/repositories/book_repository.dart';
import '../../../../data/repositories/comment_repository.dart';
import '../../../../data/repositories/borrow_repository.dart';
import '../../../../data/repositories/notification_repository.dart';

final bookCommentsProvider = StreamProvider.family<List<CommentModel>, String>((ref, bookId) {
  return ref.watch(commentRepositoryProvider).watchComments(bookId);
});

final userLikeProvider = FutureProvider.family<LikeType?, ({String bookId, String userId})>((ref, params) {
  return ref.watch(bookRepositoryProvider).getUserLike(params.bookId, params.userId);
});

final bookDetailActionsProvider = StateNotifierProvider<BookDetailActionsNotifier, AsyncValue<void>>((ref) {
  return BookDetailActionsNotifier(
    bookRepo: ref.watch(bookRepositoryProvider),
    commentRepo: ref.watch(commentRepositoryProvider),
    borrowRepo: ref.watch(borrowRepositoryProvider),
    notifRepo: ref.watch(notificationRepositoryProvider),
  );
});

class BookDetailActionsNotifier extends StateNotifier<AsyncValue<void>> {
  final BookRepository _bookRepo;
  final CommentRepository _commentRepo;
  final BorrowRepository _borrowRepo;
  // ignore: unused_field
  final NotificationRepository _notifRepo;

  BookDetailActionsNotifier({
    required BookRepository bookRepo,
    required CommentRepository commentRepo,
    required BorrowRepository borrowRepo,
    required NotificationRepository notifRepo,
  })  : _bookRepo = bookRepo,
        _commentRepo = commentRepo,
        _borrowRepo = borrowRepo,
        _notifRepo = notifRepo,
        super(const AsyncValue.data(null));

  Future<void> toggleLike(String bookId, String userId, LikeType type) async {
    try {
      await _bookRepo.toggleLike(bookId, userId, type);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addComment({
    required String bookId,
    required String userId,
    required String userName,
    String? userPhotoUrl,
    required String text,
  }) async {
    state = const AsyncValue.loading();
    try {
      await _commentRepo.addComment(
        bookId: bookId,
        userId: userId,
        userName: userName,
        userPhotoUrl: userPhotoUrl,
        text: text,
      );
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> deleteComment(String bookId, String commentId) async {
    try {
      await _commentRepo.deleteComment(bookId, commentId);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> requestBorrow({
    required String bookId,
    required String bookTitle,
    required String bookCoverUrl,
    required String userId,
    required String userName,
    required String userEmail,
  }) async {
    state = const AsyncValue.loading();
    try {
      await _borrowRepo.requestBorrow(
        bookId: bookId,
        bookTitle: bookTitle,
        bookCoverUrl: bookCoverUrl,
        userId: userId,
        userName: userName,
        userEmail: userEmail,
      );
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}