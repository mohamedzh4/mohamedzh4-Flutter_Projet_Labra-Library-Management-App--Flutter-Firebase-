import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';

Future<bool> seedDemoLibrary({FirebaseFirestore? firestore}) async {
  final db = firestore ?? FirebaseFirestore.instance;
  final booksQuery = await db.collection('books').limit(1).get();

  if (booksQuery.docs.isNotEmpty) {
    log('Demo seed skipped: books collection already has data.');
    return false;
  }

  final batch = db.batch();

  final categories = [
    _category('fiction', 'Fiction', 'book', '#FF7043', 3),
    _category('science', 'Science', 'science', '#42A5F5', 3),
    _category('history', 'History', 'history_edu', '#8D6E63', 3),
    _category('technology', 'Technology', 'computer', '#26A69A', 3),
    _category('biography', 'Biography', 'person', '#7E57C2', 3),
  ];

  for (final category in categories) {
    final ref = db.collection('categories').doc(category['id'] as String);
    batch.set(ref, category);
  }

  final books = <Map<String, dynamic>>[
    _book(
      title: 'The Great Gatsby',
      author: 'F. Scott Fitzgerald',
      isbn: '9780743273565',
      publishYear: 1925,
      categoryId: 'fiction',
      categoryName: 'Fiction',
      publisher: 'Scribner',
      status: 'available',
      rating: 4.4,
      reviewsCount: 120,
      likes: 88,
      dislikes: 4,
    ),
    _book(
      title: '1984',
      author: 'George Orwell',
      isbn: '9780451524935',
      publishYear: 1949,
      categoryId: 'fiction',
      categoryName: 'Fiction',
      publisher: 'Secker & Warburg',
      status: 'borrowed',
      rating: 4.8,
      reviewsCount: 240,
      likes: 171,
      dislikes: 8,
    ),
    _book(
      title: 'To Kill a Mockingbird',
      author: 'Harper Lee',
      isbn: '9780061120084',
      publishYear: 1960,
      categoryId: 'fiction',
      categoryName: 'Fiction',
      publisher: 'J.B. Lippincott & Co.',
      status: 'available',
      rating: 4.9,
      reviewsCount: 310,
      likes: 215,
      dislikes: 6,
    ),
    _book(
      title: 'A Brief History of Time',
      author: 'Stephen Hawking',
      isbn: '9780553380163',
      publishYear: 1988,
      categoryId: 'science',
      categoryName: 'Science',
      publisher: 'Bantam Books',
      status: 'available',
      rating: 4.6,
      reviewsCount: 190,
      likes: 142,
      dislikes: 5,
    ),
    _book(
      title: 'The Selfish Gene',
      author: 'Richard Dawkins',
      isbn: '9780199291151',
      publishYear: 1976,
      categoryId: 'science',
      categoryName: 'Science',
      publisher: 'Oxford University Press',
      status: 'reserved',
      rating: 4.3,
      reviewsCount: 97,
      likes: 66,
      dislikes: 3,
    ),
    _book(
      title: 'The Gene: An Intimate History',
      author: 'Siddhartha Mukherjee',
      isbn: '9781476733524',
      publishYear: 2016,
      categoryId: 'science',
      categoryName: 'Science',
      publisher: 'Scribner',
      status: 'available',
      rating: 4.7,
      reviewsCount: 154,
      likes: 101,
      dislikes: 2,
    ),
    _book(
      title: 'Sapiens',
      author: 'Yuval Noah Harari',
      isbn: '9780062316097',
      publishYear: 2011,
      categoryId: 'history',
      categoryName: 'History',
      publisher: 'Harper',
      status: 'available',
      rating: 4.7,
      reviewsCount: 280,
      likes: 188,
      dislikes: 11,
    ),
    _book(
      title: 'Guns, Germs, and Steel',
      author: 'Jared Diamond',
      isbn: '9780393317558',
      publishYear: 1997,
      categoryId: 'history',
      categoryName: 'History',
      publisher: 'W. W. Norton & Company',
      status: 'available',
      rating: 4.4,
      reviewsCount: 143,
      likes: 92,
      dislikes: 8,
    ),
    _book(
      title: 'The Diary of a Young Girl',
      author: 'Anne Frank',
      isbn: '9780553296983',
      publishYear: 1947,
      categoryId: 'history',
      categoryName: 'History',
      publisher: 'Doubleday',
      status: 'borrowed',
      rating: 4.8,
      reviewsCount: 260,
      likes: 193,
      dislikes: 2,
    ),
    _book(
      title: 'Clean Code',
      author: 'Robert C. Martin',
      isbn: '9780132350884',
      publishYear: 2008,
      categoryId: 'technology',
      categoryName: 'Technology',
      publisher: 'Prentice Hall',
      status: 'available',
      rating: 4.7,
      reviewsCount: 400,
      likes: 260,
      dislikes: 10,
    ),
    _book(
      title: 'The Pragmatic Programmer',
      author: 'Andrew Hunt and David Thomas',
      isbn: '9780135957059',
      publishYear: 2019,
      categoryId: 'technology',
      categoryName: 'Technology',
      publisher: 'Addison-Wesley',
      status: 'available',
      rating: 4.8,
      reviewsCount: 320,
      likes: 221,
      dislikes: 5,
    ),
    _book(
      title: 'Designing Data-Intensive Applications',
      author: 'Martin Kleppmann',
      isbn: '9781449373320',
      publishYear: 2017,
      categoryId: 'technology',
      categoryName: 'Technology',
      publisher: "O'Reilly Media",
      status: 'available',
      rating: 4.9,
      reviewsCount: 210,
      likes: 160,
      dislikes: 4,
    ),
    _book(
      title: 'Steve Jobs',
      author: 'Walter Isaacson',
      isbn: '9781451648539',
      publishYear: 2011,
      categoryId: 'biography',
      categoryName: 'Biography',
      publisher: 'Simon & Schuster',
      status: 'available',
      rating: 4.6,
      reviewsCount: 175,
      likes: 130,
      dislikes: 6,
    ),
    _book(
      title: 'Educated',
      author: 'Tara Westover',
      isbn: '9780399590504',
      publishYear: 2018,
      categoryId: 'biography',
      categoryName: 'Biography',
      publisher: 'Random House',
      status: 'reserved',
      rating: 4.7,
      reviewsCount: 198,
      likes: 149,
      dislikes: 3,
    ),
    _book(
      title: 'Becoming',
      author: 'Michelle Obama',
      isbn: '9781524763138',
      publishYear: 2018,
      categoryId: 'biography',
      categoryName: 'Biography',
      publisher: 'Crown',
      status: 'available',
      rating: 4.8,
      reviewsCount: 225,
      likes: 171,
      dislikes: 4,
    ),
  ];

  for (final book in books) {
    final ref = db.collection('books').doc();
    batch.set(ref, {
      ...book,
      'id': ref.id,
      'description': book['description'] ??
          'A curated library title seeded for the Labra mini-project demo.',
      'coverUrl': book['coverUrl'] ??
          'https://covers.openlibrary.org/b/isbn/${book['isbn']}-L.jpg',
      'totalCopies': book['totalCopies'] ?? 5,
      'availableCopies': book['availableCopies'] ??
          (book['status'] == 'available' ? 5 : 0),
      'tags': book['tags'] ??
          <String>[
            book['categoryName'] as String,
            'Labra Demo',
          ],
      'createdAt': Timestamp.now(),
      'updatedAt': null,
      'createdBy': 'seed-data',
    });
  }

  await batch.commit();
  log('Demo library seeded successfully with ${categories.length} categories and ${books.length} books.');
  return true;
}

Future<void> injectMockBooks() async {
  await seedDemoLibrary();
}

Map<String, dynamic> _category(String id, String name, String iconName, String colorHex, int bookCount) {
  return {
    'id': id,
    'name': name,
    'iconName': iconName,
    'colorHex': colorHex,
    'bookCount': bookCount,
    'createdAt': Timestamp.now(),
  };
}

Map<String, dynamic> _book({
  required String title,
  required String author,
  required String isbn,
  required int publishYear,
  required String categoryId,
  required String categoryName,
  required String publisher,
  required String status,
  required double rating,
  required int reviewsCount,
  required int likes,
  required int dislikes,
  String? description,
  String? coverUrl,
  int? totalCopies,
  int? availableCopies,
  List<String>? tags,
}) {
  return {
    'title': title,
    'author': author,
    'isbn': isbn,
    'publishYear': publishYear,
    'publishedYear': publishYear,
    'categoryId': categoryId,
    'categoryName': categoryName,
    'publisher': publisher,
    'status': status,
    'rating': rating,
    'reviewsCount': reviewsCount,
    'likes': likes,
    'dislikes': dislikes,
    'description': description,
    'coverUrl': coverUrl,
    'totalCopies': totalCopies,
    'availableCopies': availableCopies,
    'tags': tags,
  };
}
