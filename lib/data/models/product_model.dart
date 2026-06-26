// class ProductModel {

//   final String id;
//   final String title;
//   final String description;
//   final double price;
//   final double rating;
//   final int reviews;
//   final List<String> images;
//   final String category;
//   final bool isFavorite;
//   final bool inStock;

//   ProductModel({

//     required this.id,
//     required this.title,
//     required this.description,
//     required this.price,
//     required this.rating,
//     required this.reviews,
//     required this.images,
//     required this.category,
//     required this.isFavorite,
//     required this.inStock,
//   });

//   factory ProductModel.fromJson(
//       Map<String, dynamic> json) {

//     return ProductModel(

//       id: json['id'],

//       title: json['title'],

//       description: json['description'],

//       price: (json['price'] as num).toDouble(),

//       rating: (json['rating'] as num).toDouble(),

//       reviews: json['reviews'],

//       images: List<String>.from(
//         json['images'],
//       ),

//       category: json['category'],

//       isFavorite:
//           json['isFavorite'] ?? false,

//       inStock:
//           json['inStock'] ?? true,
//     );
//   }

//   Map<String, dynamic> toJson() {

//     return {

//       'id': id,
//       'title': title,
//       'description': description,
//       'price': price,
//       'rating': rating,
//       'reviews': reviews,
//       'images': images,
//       'category': category,
//       'isFavorite': isFavorite,
//       'inStock': inStock,
//     };
//   }
// }


// lib/data/models/product_model.dart
// lib/data/models/product_model.dart
class ProductModel {
  final String id;
  final String name;
  final double price;
  final String imageId;
  final String categoryId;
  final String description;
  final String unit;
  final bool isAvailable;
  final bool isFeatured;
  final int stock;

  ProductModel({
    required this.id,
    required this.name,
    required this.price,
    required this.imageId,
    required this.categoryId,
    required this.description,
    this.unit = '',
    this.isAvailable = true,
    this.isFeatured = false,
    this.stock = 0,
  });

  factory ProductModel.fromMap(Map<String, dynamic> map, String id) {
    return ProductModel(
      id:          id,
      name:        map['name']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      price:       (map['price'] as num?)?.toDouble() ?? 0.0,
      imageId:     map['imageId']?.toString() ?? '',
      categoryId:  map['category']?.toString() ?? '',
      unit:        map['unit']?.toString() ?? '',
      isAvailable: map['isAvailable'] as bool? ?? true,
      isFeatured:  map['isFeatured'] as bool? ?? false,
      stock:       (map['stock'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() => {
    'id':          id,
    '\$id':        id,
    'name':        name,
    'price':       price,
    'imageId':     imageId,
    'category':    categoryId,
    'description': description,
    'unit':        unit,
    'isAvailable': isAvailable,
    'isFeatured':  isFeatured,
    'stock':       stock,
  };
}