import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/errors/app_exception.dart';
import '../models/book_model.dart';
import '../models/like_model.dart';

final bookRepositoryProvider = Provider<BookRepository>((ref) {
  return BookRepository(
    firestore: FirebaseFirestore.instance,
  );
});

class BookRepository {
  final FirebaseFirestore _firestore;

  BookRepository({
    required FirebaseFirestore firestore,
  })  : _firestore = firestore;

  // Books
  Future<List<BookModel>> getBooks({
    String? categoryId,
    String? searchQuery,
    bool? onlyAvailable,
    DocumentSnapshot? lastDoc,
    int limit = AppConstants.booksPerPage,
  }) async {
    try {
      Query query = _firestore
          .collection(AppConstants.booksCollection)
          .orderBy('createdAt', descending: true);

      if (categoryId != null && categoryId.isNotEmpty) {
        query = query.where('categoryId', isEqualTo: categoryId);
      }

      if (onlyAvailable == true) {
        query = query.where('status', isEqualTo: 'available');
      }

      query = query.limit(limit);

      if (lastDoc != null) {
        query = query.startAfterDocument(lastDoc);
      }

      final snapshot = await query.get();

      var books = snapshot.docs
          .map((doc) => BookModel.fromFirestore(doc))
          .toList();

      if (searchQuery != null && searchQuery.isNotEmpty) {
        final lower = searchQuery.toLowerCase();
        books = books.where((b) {
          return b.title.toLowerCase().contains(lower) ||
              b.author.toLowerCase().contains(lower);
        }).toList();
      }

      return books;
    } catch (e) {
      throw ServerException('Failed to load books: $e');
    }
  }

  Future<BookModel> getBook(String bookId) async {
    try {
      final doc = await _firestore
          .collection(AppConstants.booksCollection)
          .doc(bookId)
          .get();

      if (!doc.exists) {
        throw const NotFoundException('Book not found');
      }

      return BookModel.fromFirestore(doc);
    } on AppException {
      rethrow;
    } catch (e) {
      throw ServerException('Failed to load book: $e');
    }
  }

  Stream<BookModel> watchBook(String bookId) {
    return _firestore
        .collection(AppConstants.booksCollection)
        .doc(bookId)
        .snapshots()
        .map((doc) => doc.exists
            ? BookModel.fromFirestore(doc)
            : throw const NotFoundException('Book not found'));
  }

  Future<String> addBook({
    required String title,
    required String author,
    required String categoryId,
    required String categoryName,
    String? description,
    String? coverUrl,
    String? isbn,
    int? publishYear,
    required String createdBy,
  }) async {
    try {

      final docRef = _firestore.collection(AppConstants.booksCollection).doc();

      final book = BookModel(
        id: docRef.id,
        title: title.trim(),
        author: author.trim(),
        categoryId: categoryId,
        categoryName: categoryName,
        description: description?.trim(),
        coverUrl: coverUrl,
        isbn: isbn?.trim(),
        publishYear: publishYear,
        createdAt: DateTime.now(),
        createdBy: createdBy,
      );

      await docRef.set(book.toMap());
      return docRef.id;
    } catch (e) {
      throw ServerException('Failed to add book: $e');
    }
  }

  Future<void> updateBook({
    required String bookId,
    String? title,
    String? author,
    String? categoryId,
    String? categoryName,
    String? description,
    String? coverUrl,
    String? isbn,
    int? publishYear,
    BookStatus? status,
  }) async {
    try {
      final updates = <String, dynamic>{};

      if (title != null) updates['title'] = title.trim();
      if (author != null) updates['author'] = author.trim();
      if (categoryId != null) updates['categoryId'] = categoryId;
      if (categoryName != null) updates['categoryName'] = categoryName;
      if (description != null) updates['description'] = description.trim();
      if (isbn != null) updates['isbn'] = isbn.trim();
      if (publishYear != null) {
        updates['publishYear'] = publishYear;
        updates['publishedYear'] = publishYear;
      }
      if (status != null) updates['status'] = status.name;
      if (coverUrl != null) updates['coverUrl'] = coverUrl;

      updates['updatedAt'] = Timestamp.now();

      await _firestore
          .collection(AppConstants.booksCollection)
          .doc(bookId)
          .update(updates);
    } catch (e) {
      throw ServerException('Failed to update book: $e');
    }
  }

  Future<void> deleteBook(String bookId) async {
    try {
      // Delete comments first
      final comments = await _firestore
          .collection(AppConstants.booksCollection)
          .doc(bookId)
          .collection(AppConstants.commentsCollection)
          .get();

      final batch = _firestore.batch();
      for (final doc in comments.docs) {
        batch.delete(doc.reference);
      }

      // Delete likes
      final likes = await _firestore
          .collection(AppConstants.likesCollection)
          .where('bookId', isEqualTo: bookId)
          .get();

      for (final doc in likes.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();

      // Delete the book
      await _firestore
          .collection(AppConstants.booksCollection)
          .doc(bookId)
          .delete();
    } catch (e) {
      throw ServerException('Failed to delete book: $e');
    }
  }

  Future<void> updateBookStatus(String bookId, BookStatus status) async {
    await _firestore
        .collection(AppConstants.booksCollection)
        .doc(bookId)
        .update({'status': status.name});
  }

  // Likes
  Future<LikeType?> getUserLike(String bookId, String userId) async {
    final docId = '${bookId}_$userId';
    final doc = await _firestore
        .collection(AppConstants.likesCollection)
        .doc(docId)
        .get();

    if (!doc.exists) return null;
    return LikeModel.fromMap(docId, doc.data()!).type;
  }

  Future<void> toggleLike(String bookId, String userId, LikeType type) async {
    final docId = '${bookId}_$userId';
    final likeRef = _firestore.collection(AppConstants.likesCollection).doc(docId);
    final bookRef = _firestore.collection(AppConstants.booksCollection).doc(bookId);

    await _firestore.runTransaction((transaction) async {
      final likeDoc = await transaction.get(likeRef);
      final bookDoc = await transaction.get(bookRef);

      if (!bookDoc.exists) return;

      final currentLikes = (bookDoc.data()?['likes'] ?? 0) as int;
      final currentDislikes = (bookDoc.data()?['dislikes'] ?? 0) as int;

      if (likeDoc.exists) {
        final existingType = LikeModel.fromMap(docId, likeDoc.data()!).type;

        if (existingType == type) {
          // Remove the like/dislike
          transaction.delete(likeRef);
          if (type == LikeType.like) {
            transaction.update(bookRef, {'likes': currentLikes - 1});
          } else {
            transaction.update(bookRef, {'dislikes': currentDislikes - 1});
          }
        } else {
          // Change from like to dislike or vice versa
          transaction.update(likeRef, {'type': type.name});
          if (type == LikeType.like) {
            transaction.update(bookRef, {
              'likes': currentLikes + 1,
              'dislikes': currentDislikes - 1,
            });
          } else {
            transaction.update(bookRef, {
              'likes': currentLikes - 1,
              'dislikes': currentDislikes + 1,
            });
          }
        }
      } else {
        // Add new like/dislike
        transaction.set(likeRef, {
          'bookId': bookId,
          'userId': userId,
          'type': type.name,
        });
        if (type == LikeType.like) {
          transaction.update(bookRef, {'likes': currentLikes + 1});
        } else {
          transaction.update(bookRef, {'dislikes': currentDislikes + 1});
        }
      }
    });
  }
}
