import 'package:cloud_firestore/cloud_firestore.dart';

enum BorrowStatus { pending, active, returned, rejected, overdue }

class BorrowModel {
  final String id;
  final String bookId;
  final String bookTitle;
  final String bookCoverUrl;
  final String userId;
  final String userName;
  final String userEmail;
  final BorrowStatus status;
  final DateTime requestedAt;
  final DateTime? approvedAt;
  final DateTime? dueDate;
  final DateTime? returnedAt;
  final String? managerNotes;

  const BorrowModel({
    required this.id,
    required this.bookId,
    required this.bookTitle,
    required this.bookCoverUrl,
    required this.userId,
    required this.userName,
    required this.userEmail,
    this.status = BorrowStatus.pending,
    required this.requestedAt,
    this.approvedAt,
    this.dueDate,
    this.returnedAt,
    this.managerNotes,
  });

  bool get isPending => status == BorrowStatus.pending;
  bool get isActive => status == BorrowStatus.active;
  bool get isReturned => status == BorrowStatus.returned;
  bool get isRejected => status == BorrowStatus.rejected;
  bool get isOverdue => status == BorrowStatus.overdue || (isActive && dueDate != null && dueDate!.isBefore(DateTime.now()));

  BorrowModel copyWith({
    String? id,
    String? bookId,
    String? bookTitle,
    String? bookCoverUrl,
    String? userId,
    String? userName,
    String? userEmail,
    BorrowStatus? status,
    DateTime? requestedAt,
    DateTime? approvedAt,
    DateTime? dueDate,
    DateTime? returnedAt,
    String? managerNotes,
  }) {
    return BorrowModel(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      bookTitle: bookTitle ?? this.bookTitle,
      bookCoverUrl: bookCoverUrl ?? this.bookCoverUrl,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      status: status ?? this.status,
      requestedAt: requestedAt ?? this.requestedAt,
      approvedAt: approvedAt ?? this.approvedAt,
      dueDate: dueDate ?? this.dueDate,
      returnedAt: returnedAt ?? this.returnedAt,
      managerNotes: managerNotes ?? this.managerNotes,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'bookId': bookId,
      'bookTitle': bookTitle,
      'bookCoverUrl': bookCoverUrl,
      'userId': userId,
      'userName': userName,
      'userEmail': userEmail,
      'status': status.name,
      'requestedAt': Timestamp.fromDate(requestedAt),
      'approvedAt': approvedAt != null ? Timestamp.fromDate(approvedAt!) : null,
      'dueDate': dueDate != null ? Timestamp.fromDate(dueDate!) : null,
      'returnedAt': returnedAt != null ? Timestamp.fromDate(returnedAt!) : null,
      'managerNotes': managerNotes,
    };
  }

  factory BorrowModel.fromMap(String id, Map<String, dynamic> map) {
    return BorrowModel(
      id: id,
      bookId: map['bookId'] ?? '',
      bookTitle: map['bookTitle'] ?? 'Unknown Book',
      bookCoverUrl: map['bookCoverUrl'] ?? '',
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? 'Unknown',
      userEmail: map['userEmail'] ?? '',
      status: BorrowStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => BorrowStatus.pending,
      ),
      requestedAt: (map['requestedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      approvedAt: (map['approvedAt'] as Timestamp?)?.toDate(),
      dueDate: (map['dueDate'] as Timestamp?)?.toDate(),
      returnedAt: (map['returnedAt'] as Timestamp?)?.toDate(),
      managerNotes: map['managerNotes'],
    );
  }

  factory BorrowModel.fromFirestore(DocumentSnapshot doc) {
    return BorrowModel.fromMap(doc.id, doc.data() as Map<String, dynamic>);
  }
}