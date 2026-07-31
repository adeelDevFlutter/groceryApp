// lib/core/data/local_categories.dart
import 'package:flutter/material.dart';
import 'package:grocery_app/data/models/category_model.dart';

class LocalCategories {
  static const List<CategoryModel> all = [
    CategoryModel(
      id: '6a14cdf30033f645f660', // matches your Appwrite category ID
      name: 'Fruits',
      emoji: '🍎',
      bgColor: Color(0xFFFFEBEE),
      textColor: Color(0xFFC62828),
    ),
    CategoryModel(
      id: '6a14ce250012e51ea01a',
      name: 'Vegetables',
      emoji: '🥦',
      bgColor: Color(0xFFE8F5E9),
      textColor: Color(0xFF388E3C),
    ),
    CategoryModel(
      id: '6a14ce35002852b7206a',
      name: 'Drinks',
      emoji: '🥤',
      bgColor: Color(0xFFE3F2FD),
      textColor: Color(0xFF1565C0),
    ),
    CategoryModel(
  id: '6a6bb58d003d3ffd0df7',
  name: 'Edible Grocery',
  emoji: '🛍️',
  bgColor: Color(0xFFFFF8E1),
  textColor: Color(0xFFEF6C00),
),
    CategoryModel(
      id: '6a14ce4700166882c3ae',
      name: 'Bakery',
      emoji: '🍞',
      bgColor: Color(0xFFFFF8E1),
      textColor: Color(0xFFF57F17),
    ),
    CategoryModel(
      id: '6a14ce57001012b1d90c',
      name: 'Dairy',
      emoji: '🥛',
      bgColor: Color(0xFFF3E5F5),
      textColor: Color(0xFF6A1B9A),
    ),
    CategoryModel(
      id: '6a14ce6a00101d12a16a',
      name: 'Snacks',
      emoji: '🍿',
      bgColor: Color(0xFFFFF3E0),
      textColor: Color(0xFFE65100),
    ),
    CategoryModel(
      id: '6a14ce76000e5c46eae4',
      name: 'Meat',
      emoji: '🥩',
      bgColor: Color(0xFFFFEBEE),
      textColor: Color(0xFFB71C1C),
    ),
    CategoryModel(
      id: '6a14cde30026a8596957',
      name: 'Fresh',
      emoji: '🌿',
      bgColor: Color(0xFFE8F5E9),
      textColor: Color(0xFF2E7D32),
    ),
    CategoryModel(
  id: '6a24b65000356aa86ebf',
  name: 'Baby Care',
  emoji: '👶',
  bgColor: Color(0xFFF3E5F5),
  textColor: Color(0xFF6A1B9A),
),
CategoryModel(
  id: '6a6bb9a60035a9de6e46',
  name: 'Home Care',
  emoji: '🧴',
  bgColor: Color(0xFFE3F2FD),
  textColor: Color(0xFF1565C0),
),

CategoryModel(
  id: '6a6bb9bb00044071913f',
  name: 'Frozen',
  emoji: '🧊',
  bgColor: Color(0xFFE1F5FE),
  textColor: Color(0xFF0277BD),
),

  ];

  // Helper: get category by id
  static CategoryModel? getById(String id) {
    try {
      return all.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }
}