import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/errors/app_exception.dart';
import '../models/comment_model.dart';

final commentRepositoryProvider = Provider<CommentRepository>((ref) {
  return CommentRepository(firestore: FirebaseFirestore.instance);
});

class CommentRepository {
  final FirebaseFirestore _firestore;

  CommentRepository({required FirebaseFirestore firestore}) : _firestore = firestore;

  Stream<List<CommentModel>> watchComments(String bookId) {
    return _firestore
        .collection(AppConstants.booksCollection)
        .doc(bookId)
        .collection(AppConstants.commentsCollection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => CommentModel.fromFirestore(doc)).toList());
  }

  Future<List<CommentModel>> getComments(String bookId) async {
    try {
      final snapshot = await _firestore
          .collection(AppConstants.booksCollection)
          .doc(bookId)
          .collection(AppConstants.commentsCollection)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs.map((doc) => CommentModel.fromFirestore(doc)).toList();
    } catch (e) {
      throw const ServerException('Failed to load comments');
    }
  }

  Future<String> addComment({
    required String bookId,
    required String userId,
    required String userName,
    String? userPhotoUrl,
    required String text,
  }) async {
    try {
      final docRef = _firestore
          .collection(AppConstants.booksCollection)
          .doc(bookId)
          .collection(AppConstants.commentsCollection)
          .doc();

      await docRef.set({
        'bookId': bookId,
        'userId': userId,
        'userName': userName,
        'userPhotoUrl': userPhotoUrl,
        'text': text.trim(),
        'createdAt': Timestamp.now(),
      });

      return docRef.id;
    } catch (e) {
      throw const ServerException('Failed to add comment');
    }
  }

  Future<void> updateComment({
    required String bookId,
    required String commentId,
    required String text,
  }) async {
    try {
      await _firestore
          .collection(AppConstants.booksCollection)
          .doc(bookId)
          .collection(AppConstants.commentsCollection)
          .doc(commentId)
          .update({
        'text': text.trim(),
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      throw const ServerException('Failed to update comment');
    }
  }

  Future<void> deleteComment(String bookId, String commentId) async {
    try {
      await _firestore
          .collection(AppConstants.booksCollection)
          .doc(bookId)
          .collection(AppConstants.commentsCollection)
          .doc(commentId)
          .delete();
    } catch (e) {
      throw const ServerException('Failed to delete comment');
    }
  }

  // For managers: get all comments across all books
  Future<List<CommentModel>> getAllComments() async {
    try {
      final booksSnapshot = await _firestore
          .collection(AppConstants.booksCollection)
          .get();

      final List<CommentModel> allComments = [];
      for (final bookDoc in booksSnapshot.docs) {
        final commentsSnapshot = await bookDoc.reference
            .collection(AppConstants.commentsCollection)
            .orderBy('createdAt', descending: true)
            .get();

        allComments.addAll(
          commentsSnapshot.docs.map((doc) => CommentModel.fromFirestore(doc)),
        );
      }

      allComments.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return allComments;
    } catch (e) {
      throw const ServerException('Failed to load all comments');
    }
  }
}