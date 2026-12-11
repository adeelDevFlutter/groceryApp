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

  /// PRODUCT DISCOUNT % (muse branch): Appwrite attribute
  /// `discountPercent` (integer 0-100, default 0). Attribute
  /// abhi Appwrite mein NAHI hai — Aadi console se banayega.
  /// Missing/invalid = 0, is liye discount 0 par feature
  /// poori tarah inert hai aur app kabhi crash nahi karta.
  /// Koi live product par discount NAHI lagana jab tak
  /// store/bulk supply se margin na bane (abhi thin margin).
  final int discountPercent;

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
    this.discountPercent = 0,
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
  // DISCOUNT HELPERS (muse branch)
  // ============================================================
  /// Discount laga hua hai ya nahi.
  bool get hasDiscount => discountPercent > 0;

  /// Effective price jo user ko dikhe aur charge ho — whole
  /// rupees mein round. Discount 0 ho to `price` hi wapas.
  double get discountedPrice => hasDiscount
      ? (price * (100 - discountPercent) / 100).roundToDouble()
      : price;

  /// Ek item par kitne rupees bachte hain (discount 0 ho to 0).
  double get discountSaving => price - discountedPrice;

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

      // DISCOUNT (muse branch): attribute abhi Appwrite mein
      // nahi hai — missing = 0. int/num/String teeno parse
      // karo, invalid = 0, aur 0-100 mein clamp karo.
      discountPercent: _parseDiscountPercent(
        map['discountPercent'],
      ),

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
  // NOTE (muse branch): `toMap()` mein `discountPercent`
  // JAAN-BOOJH KAR NAHI dala — app kahin bhi product
  // create/update NAHI karta (toMap ka koi caller nahi hai),
  // aur Appwrite mein attribute abhi bana hi nahi. Admin
  // panel product edit se discount set karega jab attribute
  // console mein ban jaye. Yahan dalne se sirf risk hota.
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

  /// DISCOUNT parse (muse branch): Appwrite se int, num ya
  /// String — kuch bhi aa sakta hai. Missing/invalid = 0.
  /// Hamesha 0-100 mein clamp karo (100 = free, >100 invalid).
  static int _parseDiscountPercent(dynamic raw) {
    int value;
    if (raw is int) {
      value = raw;
    } else if (raw is num) {
      value = raw.toInt();
    } else if (raw is String) {
      value = int.tryParse(raw.trim()) ??
          (double.tryParse(raw.trim())?.toInt() ?? 0);
    } else {
      return 0;
    }
    return value.clamp(0, 100);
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