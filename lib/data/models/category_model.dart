// // lib/data/models/category_model.dart
// class CategoryModel {
//   final String id;
//   final String name;
//   final String emoji; // store emoji or icon name in appwrite

//   CategoryModel({
//     required this.id,
//     required this.name,
//     this.emoji = '🛒',
//   });

//   factory CategoryModel.fromMap(Map<String, dynamic> map, String id) {
//     return CategoryModel(
//       id:    id,
//       name:  map['name']?.toString() ?? '',
//       emoji: map['emoji']?.toString() ?? '🛒',
//     );
//   }
// }

// lib/data/models/category_model.dart
import 'dart:ui';

class CategoryModel {
  final String id;
  final String name;
  final String emoji;
  final Color bgColor;
  final Color textColor;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.emoji,
    required this.bgColor,
    required this.textColor,
  });
}