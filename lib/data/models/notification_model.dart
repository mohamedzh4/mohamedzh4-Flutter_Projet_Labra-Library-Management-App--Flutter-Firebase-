import 'package:cloud_firestore/cloud_firestore.dart';

enum NotificationType {
  borrowApproved,
  borrowRejected,
  borrowReturned,
  borrowOverdue,
  bookAvailable,
  newComment,
  system,
}

class AppNotificationModel {
  final String id;
  final String userId;
  final String title;
  final String body;
  final NotificationType type;
  final String? relatedBookId;
  final String? relatedBorrowId;
  final bool isRead;
  final DateTime createdAt;

  const AppNotificationModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.type,
    this.relatedBookId,
    this.relatedBorrowId,
    this.isRead = false,
    required this.createdAt,
  });

  AppNotificationModel copyWith({
    String? id,
    String? userId,
    String? title,
    String? body,
    NotificationType? type,
    String? relatedBookId,
    String? relatedBorrowId,
    bool? isRead,
    DateTime? createdAt,
  }) {
    return AppNotificationModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      body: body ?? this.body,
      type: type ?? this.type,
      relatedBookId: relatedBookId ?? this.relatedBookId,
      relatedBorrowId: relatedBorrowId ?? this.relatedBorrowId,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'title': title,
      'body': body,
      'type': type.name,
      'relatedBookId': relatedBookId,
      'relatedBorrowId': relatedBorrowId,
      'isRead': isRead,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory AppNotificationModel.fromMap(String id, Map<String, dynamic> map) {
    return AppNotificationModel(
      id: id,
      userId: map['userId'] ?? '',
      title: map['title'] ?? '',
      body: map['body'] ?? '',
      type: NotificationType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => NotificationType.system,
      ),
      relatedBookId: map['relatedBookId'],
      relatedBorrowId: map['relatedBorrowId'],
      isRead: map['isRead'] ?? false,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  factory AppNotificationModel.fromFirestore(DocumentSnapshot doc) {
    return AppNotificationModel.fromMap(doc.id, doc.data() as Map<String, dynamic>);
  }
}