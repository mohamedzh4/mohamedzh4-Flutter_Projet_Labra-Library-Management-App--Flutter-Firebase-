import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/errors/app_exception.dart';
import '../models/notification_model.dart';

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  return NotificationRepository(firestore: FirebaseFirestore.instance);
});

class NotificationRepository {
  final FirebaseFirestore _firestore;

  NotificationRepository({required FirebaseFirestore firestore}) : _firestore = firestore;

  Stream<List<AppNotificationModel>> watchUserNotifications(String userId) {
    return _firestore
        .collection(AppConstants.notificationsCollection)
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => AppNotificationModel.fromFirestore(doc))
            .toList());
  }

  Future<List<AppNotificationModel>> getUnreadNotifications(String userId) async {
    try {
      final snapshot = await _firestore
          .collection(AppConstants.notificationsCollection)
          .where('userId', isEqualTo: userId)
          .where('isRead', isEqualTo: false)
          .get();

      return snapshot.docs
          .map((doc) => AppNotificationModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw const ServerException('Failed to load notifications');
    }
  }

  Future<void> sendNotification({
    required String userId,
    required String title,
    required String body,
    required NotificationType type,
    String? relatedBookId,
    String? relatedBorrowId,
  }) async {
    try {
      final docRef = _firestore.collection(AppConstants.notificationsCollection).doc();
      await docRef.set({
        'userId': userId,
        'title': title,
        'body': body,
        'type': type.name,
        'relatedBookId': relatedBookId,
        'relatedBorrowId': relatedBorrowId,
        'isRead': false,
        'createdAt': Timestamp.now(),
      });
    } catch (e) {
      throw const ServerException('Failed to send notification');
    }
  }

  Future<void> markAsRead(String notificationId) async {
    try {
      await _firestore
          .collection(AppConstants.notificationsCollection)
          .doc(notificationId)
          .update({'isRead': true});
    } catch (e) {
      throw const ServerException('Failed to mark notification as read');
    }
  }

  Future<void> markAllAsRead(String userId) async {
    try {
      final snapshot = await _firestore
          .collection(AppConstants.notificationsCollection)
          .where('userId', isEqualTo: userId)
          .where('isRead', isEqualTo: false)
          .get();

      final batch = _firestore.batch();
      for (final doc in snapshot.docs) {
        batch.update(doc.reference, {'isRead': true});
      }
      await batch.commit();
    } catch (e) {
      throw const ServerException('Failed to mark all as read');
    }
  }

  Future<void> deleteNotification(String notificationId) async {
    try {
      await _firestore
          .collection(AppConstants.notificationsCollection)
          .doc(notificationId)
          .delete();
    } catch (e) {
      throw const ServerException('Failed to delete notification');
    }
  }
}