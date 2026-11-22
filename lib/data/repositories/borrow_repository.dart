import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/errors/app_exception.dart';
import '../models/book_model.dart';
import '../models/borrow_model.dart';

final borrowRepositoryProvider = Provider<BorrowRepository>((ref) {
  return BorrowRepository(firestore: FirebaseFirestore.instance);
});

class BorrowRepository {
  final FirebaseFirestore _firestore;

  BorrowRepository({required FirebaseFirestore firestore}) : _firestore = firestore;

  Future<List<BorrowModel>> getUserBorrows(String userId) async {
    try {
      final snapshot = await _firestore
          .collection(AppConstants.borrowsCollection)
          .where('userId', isEqualTo: userId)
          .orderBy('requestedAt', descending: true)
          .get();

      return snapshot.docs.map((doc) => BorrowModel.fromFirestore(doc)).toList();
    } catch (e) {
      throw const ServerException('Failed to load borrows');
    }
  }

  Stream<List<BorrowModel>> watchUserBorrows(String userId) {
    return _firestore
        .collection(AppConstants.borrowsCollection)
        .where('userId', isEqualTo: userId)
        .orderBy('requestedAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => BorrowModel.fromFirestore(doc)).toList());
  }

  Future<List<BorrowModel>> getAllBorrows({BorrowStatus? status}) async {
    try {
      Query query = _firestore
          .collection(AppConstants.borrowsCollection)
          .orderBy('requestedAt', descending: true);

      if (status != null) {
        query = query.where('status', isEqualTo: status.name);
      }

      final snapshot = await query.get();
      return snapshot.docs.map((doc) => BorrowModel.fromFirestore(doc)).toList();
    } catch (e) {
      throw const ServerException('Failed to load borrows');
    }
  }

  Stream<List<BorrowModel>> watchAllBorrows() {
    return _firestore
        .collection(AppConstants.borrowsCollection)
        .orderBy('requestedAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => BorrowModel.fromFirestore(doc)).toList());
  }

  Future<String> requestBorrow({
    required String bookId,
    required String bookTitle,
    required String bookCoverUrl,
    required String userId,
    required String userName,
    required String userEmail,
  }) async {
    try {
      // Check if user already has an active/pending borrow for this book
      final existing = await _firestore
          .collection(AppConstants.borrowsCollection)
          .where('bookId', isEqualTo: bookId)
          .where('userId', isEqualTo: userId)
          .where('status', whereIn: ['pending', 'active'])
          .get();

      if (existing.docs.isNotEmpty) {
        throw const ValidationException('You already have a borrow request for this book.');
      }

      // Check book availability
      final bookDoc = await _firestore
          .collection(AppConstants.booksCollection)
          .doc(bookId)
          .get();

      if (!bookDoc.exists) {
        throw const NotFoundException('Book not found');
      }

      final book = BookModel.fromFirestore(bookDoc);
      if (!book.isAvailable) {
        throw const ValidationException('This book is not available for borrowing.');
      }

      final docRef = _firestore.collection(AppConstants.borrowsCollection).doc();

      final borrow = BorrowModel(
        id: docRef.id,
        bookId: bookId,
        bookTitle: bookTitle,
        bookCoverUrl: bookCoverUrl,
        userId: userId,
        userName: userName,
        userEmail: userEmail,
        requestedAt: DateTime.now(),
      );

      await docRef.set(borrow.toMap());

      // Update book status to reserved
      await _firestore
          .collection(AppConstants.booksCollection)
          .doc(bookId)
          .update({'status': BookStatus.reserved.name});

      return docRef.id;
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException('Failed to request borrow: $e');
    }
  }

  Future<void> approveBorrow(String borrowId) async {
    try {
      final dueDate = DateTime.now().add(
        const Duration(days: AppConstants.defaultBorrowDays),
      );

      await _firestore
          .collection(AppConstants.borrowsCollection)
          .doc(borrowId)
          .update({
        'status': BorrowStatus.active.name,
        'approvedAt': Timestamp.now(),
        'dueDate': Timestamp.fromDate(dueDate),
      });

      // Update book status
      final borrowDoc = await _firestore
          .collection(AppConstants.borrowsCollection)
          .doc(borrowId)
          .get();

      if (borrowDoc.exists) {
        final borrow = BorrowModel.fromFirestore(borrowDoc);
        await _firestore
            .collection(AppConstants.booksCollection)
            .doc(borrow.bookId)
            .update({'status': BookStatus.borrowed.name});
      }
    } catch (e) {
      throw ServerException('Failed to approve borrow: $e');
    }
  }

  Future<void> rejectBorrow(String borrowId, {String? notes}) async {
    try {
      await _firestore
          .collection(AppConstants.borrowsCollection)
          .doc(borrowId)
          .update({
        'status': BorrowStatus.rejected.name,
        'managerNotes': notes,
      });

      // Make book available again
      final borrowDoc = await _firestore
          .collection(AppConstants.borrowsCollection)
          .doc(borrowId)
          .get();

      if (borrowDoc.exists) {
        final borrow = BorrowModel.fromFirestore(borrowDoc);
        await _firestore
            .collection(AppConstants.booksCollection)
            .doc(borrow.bookId)
            .update({'status': BookStatus.available.name});
      }
    } catch (e) {
      throw ServerException('Failed to reject borrow: $e');
    }
  }

  Future<void> returnBorrow(String borrowId) async {
    try {
      await _firestore
          .collection(AppConstants.borrowsCollection)
          .doc(borrowId)
          .update({
        'status': BorrowStatus.returned.name,
        'returnedAt': Timestamp.now(),
      });

      // Make book available again
      final borrowDoc = await _firestore
          .collection(AppConstants.borrowsCollection)
          .doc(borrowId)
          .get();

      if (borrowDoc.exists) {
        final borrow = BorrowModel.fromFirestore(borrowDoc);
        await _firestore
            .collection(AppConstants.booksCollection)
            .doc(borrow.bookId)
            .update({'status': BookStatus.available.name});
      }
    } catch (e) {
      throw ServerException('Failed to return borrow: $e');
    }
  }

  Future<void> cancelBorrowRequest(String borrowId) async {
    try {
      final borrowDoc = await _firestore
          .collection(AppConstants.borrowsCollection)
          .doc(borrowId)
          .get();

      if (borrowDoc.exists) {
        final borrow = BorrowModel.fromFirestore(borrowDoc);
        
        // Only allow canceling pending requests
        if (!borrow.isPending) {
          throw const ValidationException('Can only cancel pending requests.');
        }

        // Make book available again
        await _firestore
            .collection(AppConstants.booksCollection)
            .doc(borrow.bookId)
            .update({'status': BookStatus.available.name});

        await _firestore
            .collection(AppConstants.borrowsCollection)
            .doc(borrowId)
            .delete();
      }
    } catch (e) {
      if (e is AppException) rethrow;
      throw ServerException('Failed to cancel borrow: $e');
    }
  }

  // Stats
  Future<Map<String, int>> getStats() async {
    try {
      final booksCount = await _firestore
          .collection(AppConstants.booksCollection)
          .count()
          .get();

      final borrowedCount = await _firestore
          .collection(AppConstants.booksCollection)
          .where('status', isEqualTo: 'borrowed')
          .count()
          .get();

      final usersCount = await _firestore
          .collection(AppConstants.usersCollection)
          .count()
          .get();

      final pendingBorrows = await _firestore
          .collection(AppConstants.borrowsCollection)
          .where('status', isEqualTo: 'pending')
          .count()
          .get();

      return {
        'totalBooks': booksCount.count ?? 0,
        'borrowedBooks': borrowedCount.count ?? 0,
        'totalUsers': usersCount.count ?? 0,
        'pendingRequests': pendingBorrows.count ?? 0,
      };
    } catch (e) {
      throw const ServerException('Failed to load stats');
    }
  }
}