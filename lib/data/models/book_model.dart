import 'package:cloud_firestore/cloud_firestore.dart';

enum BookStatus { available, borrowed, reserved }

class BookModel {
  final String id;
  final String title;
  final String author;
  final String categoryId;
  final String categoryName;
  final String? description;
  final String? coverUrl;
  final String? isbn;
  final int? publishYear;
  final BookStatus status;
  final int likes;
  final int dislikes;
  final double? rating;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String? createdBy;

  const BookModel({
    required this.id,
    required this.title,
    required this.author,
    required this.categoryId,
    required this.categoryName,
    this.description,
    this.coverUrl,
    this.isbn,
    this.publishYear,
    this.status = BookStatus.available,
    this.likes = 0,
    this.dislikes = 0,
    this.rating,
    required this.createdAt,
    this.updatedAt,
    this.createdBy,
  });

  bool get isAvailable => status == BookStatus.available;
  bool get isBorrowed => status == BookStatus.borrowed;
  bool get isReserved => status == BookStatus.reserved;

  BookModel copyWith({
    String? id,
    String? title,
    String? author,
    String? categoryId,
    String? categoryName,
    String? description,
    String? coverUrl,
    String? isbn,
    int? publishYear,
    BookStatus? status,
    int? likes,
    int? dislikes,
    double? rating,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
  }) {
    return BookModel(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      description: description ?? this.description,
      coverUrl: coverUrl ?? this.coverUrl,
      isbn: isbn ?? this.isbn,
      publishYear: publishYear ?? this.publishYear,
      status: status ?? this.status,
      likes: likes ?? this.likes,
      dislikes: dislikes ?? this.dislikes,
      rating: rating ?? this.rating,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      createdBy: createdBy ?? this.createdBy,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'author': author,
      'categoryId': categoryId,
      'categoryName': categoryName,
      'description': description,
      'coverUrl': coverUrl,
      'isbn': isbn,
      'publishYear': publishYear,
      'publishedYear': publishYear,
      'status': status.name,
      'likes': likes,
      'dislikes': dislikes,
      'rating': rating,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
      'createdBy': createdBy,
    };
  }

  factory BookModel.fromMap(String id, Map<String, dynamic> map) {
    return BookModel(
      id: id,
      title: map['title'] ?? 'Untitled',
      author: map['author'] ?? 'Unknown Author',
      categoryId: map['categoryId'] ?? '',
      categoryName: map['categoryName'] ?? 'Uncategorized',
      description: map['description'],
      coverUrl: map['coverUrl'],
      isbn: map['isbn'],
      publishYear: map['publishYear'] ?? map['publishedYear'],
      status: BookStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => BookStatus.available,
      ),
      likes: map['likes'] ?? 0,
      dislikes: map['dislikes'] ?? 0,
      rating: map['rating']?.toDouble(),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
      createdBy: map['createdBy'],
    );
  }

  factory BookModel.fromFirestore(DocumentSnapshot doc) {
    return BookModel.fromMap(doc.id, doc.data() as Map<String, dynamic>);
  }
}
