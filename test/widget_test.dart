import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:labra/data/models/book_model.dart';
import 'package:labra/data/models/category_model.dart';
import 'package:labra/features/home/presentation/utils/home_navigation.dart';

void main() {
  group('BookModel', () {
    test('reads legacy publishedYear values', () {
      final book = BookModel.fromMap(
        'book-1',
        {
          'title': 'Clean Code',
          'author': 'Robert C. Martin',
          'categoryId': 'technology',
          'categoryName': 'Technology',
          'publishedYear': 2008,
          'createdAt': Timestamp.fromDate(DateTime(2024, 1, 1)),
        },
      );

      expect(book.publishYear, 2008);
      expect(book.toMap()['publishYear'], 2008);
      expect(book.toMap()['publishedYear'], 2008);
    });
  });

  group('CategoryModel', () {
    test('reads legacy icon and color fields', () {
      final category = CategoryModel.fromMap(
        'cat-1',
        {
          'name': 'Fiction',
          'icon': 'book',
          'color': '#FF5722',
          'bookCount': 3,
          'createdAt': Timestamp.fromDate(DateTime(2024, 1, 1)),
        },
      );

      expect(category.iconName, 'book');
      expect(category.colorHex, '#FF5722');
      expect(category.toMap()['icon'], 'book');
      expect(category.toMap()['color'], '#FF5722');
    });
  });

  group('Home navigation', () {
    test('hides manager-only destination for regular users', () {
      final destinations = homeNavigationDestinations(false);

      expect(destinations.length, 4);
      expect(homeNavigationIndexForLocation('/dashboard', isManager: false), 0);
    });

    test('includes dashboard for managers', () {
      final destinations = homeNavigationDestinations(true);

      expect(destinations.length, 5);
      expect(homeNavigationIndexForLocation('/dashboard', isManager: true), 4);
    });
  });
}
