enum LikeType { like, dislike }

class LikeModel {
  final String id; // Composite: bookId_userId
  final String bookId;
  final String userId;
  final LikeType type;

  const LikeModel({
    required this.id,
    required this.bookId,
    required this.userId,
    required this.type,
  });

  Map<String, dynamic> toMap() {
    return {
      'bookId': bookId,
      'userId': userId,
      'type': type.name,
    };
  }

  factory LikeModel.fromMap(String id, Map<String, dynamic> map) {
    return LikeModel(
      id: id,
      bookId: map['bookId'] ?? '',
      userId: map['userId'] ?? '',
      type: LikeType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => LikeType.like,
      ),
    );
  }
}