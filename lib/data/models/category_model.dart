import 'dart:ui';

class CategoryModel {
  final String id;
  final String emoji;
  final Color bgColor;
  final Color textColor;
  

  const CategoryModel({
    required this.id,
    required this.emoji,
    required this.bgColor,
    required this.textColor,
  });
}