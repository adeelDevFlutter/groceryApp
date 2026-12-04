// lib/core/data/local_categories.dart
import 'package:flutter/material.dart';
import 'package:grocery_app/data/models/category_model.dart';

class LocalCategories {
  static const List<CategoryModel> all = [
    CategoryModel(
      id: '6a14cdf30033f645f660', // matches your Appwrite category ID
     
      emoji: '🍎',
      bgColor: Color(0xFFFFEBEE),
      textColor: Color(0xFFC62828),
    ),
    CategoryModel(
      id: '6a14ce250012e51ea01a',
      
      emoji: '🥦',
      bgColor: Color(0xFFE8F5E9),
      textColor: Color(0xFF388E3C),
    ),
    CategoryModel(
      id: '6a14ce35002852b7206a',
     
      emoji: '🥤',
      bgColor: Color(0xFFE3F2FD),
      textColor: Color(0xFF1565C0),
    ),
    CategoryModel(
  id: '6a6bb58d003d3ffd0df7',

  emoji: '🛍️',
  bgColor: Color(0xFFFFF8E1),
  textColor: Color(0xFFEF6C00),
),
    CategoryModel(
      id: '6a14ce4700166882c3ae',
     
      emoji: '🍞',
      bgColor: Color(0xFFFFF8E1),
      textColor: Color(0xFFF57F17),
    ),
    CategoryModel(
      id: '6a14ce57001012b1d90c',
      
      emoji: '🥛',
      bgColor: Color(0xFFF3E5F5),
      textColor: Color(0xFF6A1B9A),
    ),
    CategoryModel(
      id: '6a14ce6a00101d12a16a',
      
      emoji: '🍿',
      bgColor: Color(0xFFFFF3E0),
      textColor: Color(0xFFE65100),
    ),
    CategoryModel(
      id: '6a14ce76000e5c46eae4',
     
      emoji: '🥩',
      bgColor: Color(0xFFFFEBEE),
      textColor: Color(0xFFB71C1C),
    ),
    CategoryModel(
      id: '6a14cde30026a8596957',
      
      emoji: '🌿',
      bgColor: Color(0xFFE8F5E9),
      textColor: Color(0xFF2E7D32),
    ),
    CategoryModel(
  id: '6a24b65000356aa86ebf',
  
  emoji: '👶',
  bgColor: Color(0xFFF3E5F5),
  textColor: Color(0xFF6A1B9A),
),
CategoryModel(
  id: '6a6bb9a60035a9de6e46',
  
  emoji: '🧴',
  bgColor: Color(0xFFE3F2FD),
  textColor: Color(0xFF1565C0),
),

CategoryModel(
  id: '6a6bb9bb00044071913f',
  
  emoji: '🧊',
  bgColor: Color(0xFFE1F5FE),
  textColor: Color(0xFF0277BD),
),


 CategoryModel(
      id: '6a80a0e4002f694d0bc2', // Pet Essentials
      emoji: '🐾',
      bgColor: Color(0xFFEFEBE9),
      textColor: Color(0xFF5D4037),
    ),
    CategoryModel(
      id: '6a80a0c000230baa25dc', // Cosmetics
      emoji: '💄',
      bgColor: Color(0xFFFCE4EC),
      textColor: Color(0xFFAD1457),
    ),

    // In lib/modules/home/widgets/local_categories.dart — add to the list:

CategoryModel(
  id: '6a8da13c001b5ac6bb83',
  emoji: '🛢️',
  bgColor: const Color(0xFFE3F2FD),
  textColor: const Color(0xFF1565C0),
),

CategoryModel(id: '6adcb29f0008a56a6eed', emoji: '🧖‍♀️', bgColor: Color(0xFFE3F2FD), textColor: Color(0xFF1565C0))

// CategoryModel(
//   id: '6a8da1530029f123725c',
//   emoji: '📄',
//   bgColor: const Color(0xFFF3E5F5),
//   textColor: const Color(0xFF6A1B9A),
// ),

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