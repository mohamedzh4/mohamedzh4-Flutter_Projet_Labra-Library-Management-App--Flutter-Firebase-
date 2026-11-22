import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class CategoryModel {
  final String id;
  final String name;
  final String? iconName;
  final String? colorHex;
  final int bookCount;
  final DateTime createdAt;

  const CategoryModel({
    required this.id,
    required this.name,
    this.iconName,
    this.colorHex,
    this.bookCount = 0,
    required this.createdAt,
  });

  Color get color {
    if (colorHex == null) return Colors.brown;
    try {
      return Color(int.parse(colorHex!.replaceFirst('#', '0xFF')));
    } catch (_) {
      return Colors.brown;
    }
  }

  CategoryModel copyWith({
    String? id,
    String? name,
    String? iconName,
    String? colorHex,
    int? bookCount,
    DateTime? createdAt,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      iconName: iconName ?? this.iconName,
      colorHex: colorHex ?? this.colorHex,
      bookCount: bookCount ?? this.bookCount,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'iconName': iconName,
      'icon': iconName,
      'colorHex': colorHex,
      'color': colorHex,
      'bookCount': bookCount,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory CategoryModel.fromMap(String id, Map<String, dynamic> map) {
    return CategoryModel(
      id: id,
      name: map['name'] ?? 'Unknown',
      iconName: map['iconName'] ?? map['icon'],
      colorHex: map['colorHex'] ?? map['color'],
      bookCount: map['bookCount'] ?? 0,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  factory CategoryModel.fromFirestore(DocumentSnapshot doc) {
    return CategoryModel.fromMap(doc.id, doc.data() as Map<String, dynamic>);
  }
}
