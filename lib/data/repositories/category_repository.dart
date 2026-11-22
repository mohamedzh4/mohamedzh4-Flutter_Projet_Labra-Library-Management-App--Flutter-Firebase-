import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/errors/app_exception.dart';
import '../models/category_model.dart';

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepository(firestore: FirebaseFirestore.instance);
});

class CategoryRepository {
  final FirebaseFirestore _firestore;

  CategoryRepository({required FirebaseFirestore firestore}) : _firestore = firestore;

  Future<List<CategoryModel>> getCategories() async {
    try {
      final snapshot = await _firestore
          .collection(AppConstants.categoriesCollection)
          .orderBy('name')
          .get();

      return snapshot.docs.map((doc) => CategoryModel.fromFirestore(doc)).toList();
    } catch (e) {
      throw const ServerException('Failed to load categories');
    }
  }

  Stream<List<CategoryModel>> watchCategories() {
    return _firestore
        .collection(AppConstants.categoriesCollection)
        .orderBy('name')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => CategoryModel.fromFirestore(doc)).toList());
  }

  Future<String> addCategory(String name, {String? iconName, String? colorHex}) async {
    try {
      final docRef = _firestore.collection(AppConstants.categoriesCollection).doc();
      await docRef.set({
        'name': name.trim(),
        'iconName': iconName,
        'colorHex': colorHex,
        'bookCount': 0,
        'createdAt': Timestamp.now(),
      });
      return docRef.id;
    } catch (e) {
      throw const ServerException('Failed to add category');
    }
  }

  Future<void> updateCategory(String id, String name, {String? iconName, String? colorHex}) async {
    try {
      final updates = <String, dynamic>{
        'name': name.trim(),
      };
      if (iconName != null) updates['iconName'] = iconName;
      if (colorHex != null) updates['colorHex'] = colorHex;

      await _firestore
          .collection(AppConstants.categoriesCollection)
          .doc(id)
          .update(updates);
    } catch (e) {
      throw const ServerException('Failed to update category');
    }
  }

  Future<void> deleteCategory(String id) async {
    try {
      // Check if any books use this category
      final books = await _firestore
          .collection(AppConstants.booksCollection)
          .where('categoryId', isEqualTo: id)
          .limit(1)
          .get();

      if (books.docs.isNotEmpty) {
        throw const ValidationException('Cannot delete category that has books assigned to it.');
      }

      await _firestore.collection(AppConstants.categoriesCollection).doc(id).delete();
    } catch (e) {
      if (e is ValidationException) rethrow;
      throw const ServerException('Failed to delete category');
    }
  }

  Future<void> incrementBookCount(String categoryId) async {
    await _firestore
        .collection(AppConstants.categoriesCollection)
        .doc(categoryId)
        .update({'bookCount': FieldValue.increment(1)});
  }

  Future<void> decrementBookCount(String categoryId) async {
    await _firestore
        .collection(AppConstants.categoriesCollection)
        .doc(categoryId)
        .update({'bookCount': FieldValue.increment(-1)});
  }
}