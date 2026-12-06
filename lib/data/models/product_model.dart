import 'package:flutter/foundation.dart';

enum ServiceType {
  none,
  cylinder,
  photocopy,
}

class ProductModel {
  final String id;

  final String name;
  final String nameUr;

  final double price;

  final String imageId;
  final String categoryId;

  final String description;
  final String descriptionUr;

  final String unit;

  final bool isAvailable;
  final bool isFeatured;

  final int stock;

  // Service information
  final ServiceType serviceType;
  final String brand;           // e.g. "Molfix"
  final String brandUr;

  // Only used for cylinder products.
  // Possible values: 8kg | 10kg | 12kg | ''
  final String cylinderSize;

  const ProductModel({
    required this.id,
    required this.name,
    this.nameUr = '',
    required this.price,
    required this.imageId,
    required this.categoryId,
    required this.description,
    this.descriptionUr = '',
    this.unit = '',
    this.isAvailable = true,
    this.isFeatured = false,
    this.stock = 0,
    this.serviceType = ServiceType.none,
    this.cylinderSize = '',
    this.brand = '',
    this.brandUr = '',
  });

  // ============================================================
  // SERVICE HELPERS
  // ============================================================
  bool get isCylinderService =>
      serviceType == ServiceType.cylinder;

  bool get isPhotocopyService =>
      serviceType == ServiceType.photocopy;

  bool get isRegularProduct =>
      serviceType == ServiceType.none;

  /// FIX 35 (muse branch): out-of-stock = stock 0 ya us se kam.
  /// Card badge aur repository sort dono isi ko use karte hain.
  bool get isOutOfStock => stock <= 0;

  // ============================================================
  // LANGUAGE HELPERS
  // ============================================================
  String displayName(bool isUrdu) {
    if (isUrdu && nameUr.trim().isNotEmpty) {
      return nameUr;
    }

    return name;
  }

    String displayBrand(bool isUrdu) =>
      isUrdu && brandUr.isNotEmpty ? brandUr : brand;

  String displayDescription(bool isUrdu) {
    if (isUrdu && descriptionUr.trim().isNotEmpty) {
      return descriptionUr;
    }

    return description;
  }

  // ============================================================
  // APPWRITE -> MODEL
  // ============================================================
  factory ProductModel.fromMap(
    Map<String, dynamic> map,
    String id,
  ) {
    final serviceTypeValue =
        map['service_type']?.toString().trim().toLowerCase();

    ServiceType serviceType;

    switch (serviceTypeValue) {
      case 'cylinder':
        serviceType = ServiceType.cylinder;
        break;

      case 'photocopy':
        serviceType = ServiceType.photocopy;
        break;

      default:
        serviceType = ServiceType.none;
    }

    return ProductModel(
      id: id,

      name: map['name']?.toString() ?? '',

      nameUr: map['name_ur']?.toString() ?? '',

      price: (map['price'] as num?)?.toDouble() ?? 0.0,

      imageId: map['imageId']?.toString() ?? '',

      categoryId: map['category']?.toString() ?? '',

      description: map['description']?.toString() ?? '',

      descriptionUr:
          map['description_ur']?.toString() ?? '',

      unit: map['unit']?.toString() ?? '',

      isAvailable:
          map['isAvailable'] as bool? ?? true,

      isFeatured:
          map['isFeatured'] as bool? ?? false,

      stock:
          (map['stock'] as num?)?.toInt() ?? 0,

      serviceType: serviceType,

      cylinderSize:
          map['cylinder_size']?.toString() ?? '',
      brand: (map['brand'] ?? '').toString(),
      brandUr: (map['brand_ur'] ?? map['brandUr'] ?? '').toString(),
    );
  }

  // ============================================================
  // MODEL -> APPWRITE
  // ============================================================
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'name_ur': nameUr,

      'price': price,

      'stock': stock,

      'unit': unit,

      'description': description,
      'description_ur': descriptionUr,

      'isAvailable': isAvailable,
      'isFeatured': isFeatured,

      'category': categoryId,

      'imageId': imageId,

      'service_type': _serviceTypeToString(),

      'cylinder_size':
          cylinderSize.trim().isEmpty
              ? null
              : cylinderSize.trim(),

      'releaseDate':
          DateTime.now().toIso8601String(),
          'brand': brand,
        'brand_ur': brandUr,
    };
  }

  String? _serviceTypeToString() {
    switch (serviceType) {
      case ServiceType.cylinder:
        return 'cylinder';

      case ServiceType.photocopy:
        return 'photocopy';

      case ServiceType.none:
        return null;
    }
  }
}