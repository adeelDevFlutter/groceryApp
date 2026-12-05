import 'dart:convert';

enum OrderStatus {
  pending,
  confirmed,
  preparing,
  delivered,
  cancelled,
}

class OrderItemModel {
  final String productId;
  final String productName;
  final String productNameUr;
  final String imageId;
  final double price;
  final int quantity;
  final String unit;

  const OrderItemModel({
    required this.productId,
    required this.productName,
    required this.productNameUr,
    required this.imageId,
    required this.price,
    required this.quantity,
    required this.unit,
  });

  double get subtotal => price * quantity;

  String displayName(bool isUrdu) {
    if (isUrdu && productNameUr.trim().isNotEmpty) {
      return productNameUr;
    }

    return productName;
  }

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'productName': productName,
      'productNameUr': productNameUr,
      'imageId': imageId,
      'price': price,
      'quantity': quantity,
      'unit': unit,
    };
  }

  factory OrderItemModel.fromMap(Map<String, dynamic> m) {
    return OrderItemModel(
      productId: m['productId']?.toString() ?? '',
      productName: m['productName']?.toString() ?? '',
      productNameUr: m['productNameUr']?.toString() ?? '',
      imageId: m['imageId']?.toString() ?? '',
      price: (m['price'] as num?)?.toDouble() ?? 0.0,
      quantity: (m['quantity'] as num?)?.toInt() ?? 1,
      unit: m['unit']?.toString() ?? '',
    );
  }
}


/// ============================================================
/// ORDER MODEL
/// ============================================================

class OrderModel {
  final String id;
  final String userId;
  final String userEmail;
  final String phone;

  final List<OrderItemModel> items;

  final double totalAmount;

  final OrderStatus status;

  final String address;
  final String note; 

  final DateTime createdAt;

  /// JSON string stored in Appwrite `service_data`.
  ///
  /// Null for normal grocery orders.
  final String? serviceDataJson;

  const OrderModel({
    required this.id,
    required this.userId,
    required this.userEmail,
    required this.phone,
    required this.items,
    required this.totalAmount,
    required this.status,
    required this.address,
    required this.note, 
    required this.createdAt,
    this.serviceDataJson,
  });

  // ============================================================
  // CONVENIENCE GETTERS
  // ============================================================
  int get totalItems {
    return items.fold(
      0,
      (sum, item) => sum + item.quantity,
    );
  }

  /// Decoded service_data.
  ///
  /// Returns null for normal grocery orders
  /// or invalid JSON.
  Map<String, dynamic>? get serviceData {
    if (serviceDataJson == null ||
        serviceDataJson!.trim().isEmpty) {
      return null;
    }

    try {
      final decoded = jsonDecode(serviceDataJson!);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      return null;
    } catch (_) {
      return null;
    }
  }

  bool get hasCylinderService {
    return serviceData?['service'] == 'cylinder';
  }

  bool get hasPhotocopyService {
    return serviceData?['service'] == 'photocopy';
  }

  bool get hasService {
    return hasCylinderService || hasPhotocopyService;
  }

  // ============================================================
  // APPWRITE -> MODEL
  // ============================================================
  factory OrderModel.fromMap(
    Map<String, dynamic> m,
    String id,
  ) {
    // ----------------------------------------------------------
    // ITEMS
    // ----------------------------------------------------------
    List<OrderItemModel> items = [];

    final rawItems = m['items'];

    if (rawItems != null) {
      try {
        dynamic decodedItems;

        if (rawItems is String) {
          decodedItems = jsonDecode(rawItems);
        } else {
          decodedItems = rawItems;
        }

        if (decodedItems is List) {
          items = decodedItems.map<OrderItemModel>((item) {
            if (item is String) {
              return OrderItemModel.fromMap(
                jsonDecode(item) as Map<String, dynamic>,
              );
            }

            return OrderItemModel.fromMap(
              Map<String, dynamic>.from(item as Map),
            );
          }).toList();
        }
      } catch (_) {
        items = [];
      }
    }

    // ----------------------------------------------------------
    // STATUS
    // ----------------------------------------------------------
    final statusValue =
        m['status']?.toString().toLowerCase() ?? 'pending';

    final status = OrderStatus.values.firstWhere(
      (e) => e.name == statusValue,
      orElse: () => OrderStatus.pending,
    );

    // ----------------------------------------------------------
    // CREATED AT
    // ----------------------------------------------------------
    final createdAtValue =
        m['\$createdAt']?.toString();

    final createdAt = createdAtValue != null
        ? DateTime.tryParse(createdAtValue) ?? DateTime.now()
        : DateTime.now();

    // ----------------------------------------------------------
    // SERVICE DATA
    // ----------------------------------------------------------
    final rawServiceData =
        m['service_data']?.toString();

    return OrderModel(
      id: id,
      userId: m['userId']?.toString() ?? '',
      userEmail: m['userEmail']?.toString() ?? '',
      phone: m['phone']?.toString() ?? '',
      items: items,
      totalAmount:
          (m['totalAmount'] as num?)?.toDouble() ?? 0.0,
      status: status,
      address: m['address']?.toString() ?? '',
      note: m['note']?.toString() ?? '', 
      createdAt: createdAt,
      serviceDataJson:
          rawServiceData?.trim().isEmpty == true
              ? null
              : rawServiceData,
    );
  }

  // ============================================================
  // MODEL -> APPWRITE
  // ============================================================
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'userEmail': userEmail,
      'phone': phone,
      'totalAmount': totalAmount,
      'status': status.name,
      'address': address,
      'note': note, 

      // Keep items as one JSON string.
      'items': jsonEncode(
        items.map((item) => item.toMap()).toList(),
      ),

      // Only send service_data for service orders.
      if (serviceDataJson != null &&
          serviceDataJson!.trim().isNotEmpty)
        'service_data': serviceDataJson,
    };
  }
}