// // lib/data/models/order_model.dart
// import 'package:grocery_app/data/models/cart_model.dart';

// enum OrderStatus { pending, confirmed, delivered, cancelled }

// class OrderModel {
//   final String id;
//   final String userId;       // Firebase UID
//   final List<CartModel> items;
//   final double totalAmount;
//   final OrderStatus status;
//   final DateTime createdAt;
//   final String address;

//   OrderModel({
//     required this.id,
//     required this.userId,
//     required this.items,
//     required this.totalAmount,
//     required this.status,
//     required this.createdAt,
//     required this.address,
//   });

//   // For saving to Appwrite — flatten items to JSON
//   Map<String, dynamic> toMap() {
//     return {
//       'userId':      userId,
//       'totalAmount': totalAmount,
//       'status':      status.name,
//       'address':     address,
//       'items': items.map((e) => {
//         'productId':   e.product.id,
//         'productName': e.product.name,
//         'imageId':     e.product.imageId,
//         'price':       e.product.price,
//         'quantity':    e.quantity,
//       }).toList(),
//     };
//   }

//   factory OrderModel.fromMap(Map<String, dynamic> map, String id) {
//     return OrderModel(
//       id:          id,
//       userId:      map['userId'] ?? '',
//       totalAmount: (map['totalAmount'] as num?)?.toDouble() ?? 0.0,
//       status:      OrderStatus.values.firstWhere(
//         (e) => e.name == map['status'],
//         orElse: () => OrderStatus.pending,
//       ),
//       address:     map['address'] ?? '',
//       createdAt:   DateTime.tryParse(map['\$createdAt'] ?? '') ?? DateTime.now(),
//       items: [],   // loaded separately if needed
//     );
//   }
// }


// lib/data/models/order_model.dart
import 'dart:convert';

enum OrderStatus { pending, confirmed, preparing, delivered, cancelled }


class OrderItemModel {
  final String productId;
  final String productName;
  final String productNameUr;
  final String imageId;
  final double price;
  final int quantity;

  OrderItemModel({
    required this.productId,
    required this.productName,
    required this.productNameUr,
    required this.imageId,
    required this.price,
    required this.quantity,
  });
  double get subtotal => price * quantity;

  String displayName(bool isUrdu) {
    if (isUrdu && productNameUr.trim().isNotEmpty) {
      return productNameUr;
    }
    return productName;
  }

  Map<String, dynamic> toMap() => {
        'productId': productId,
        'productName': productName,
        'productNameUr': productNameUr,
        'imageId': imageId,
        'price': price,
        'quantity': quantity,
      };

  factory OrderItemModel.fromMap(Map<String, dynamic> m) {
    return OrderItemModel(
      productId: m['productId'] ?? '',
      productName: m['productName'] ?? '',
      productNameUr: m['productNameUr'] ?? '',
      imageId: m['imageId'] ?? '',
      price: (m['price'] as num?)?.toDouble() ?? 0,
      quantity: (m['quantity'] as num?)?.toInt() ?? 1,
    );
  }
}

class OrderModel {
  final String id;
  final String userId;
  final String userEmail;
  final String phone;
  final List<OrderItemModel> items;
  final double totalAmount;
  final OrderStatus status;
  final String address;
  final DateTime createdAt;

  OrderModel({
    required this.id,
    required this.userId,
    required this.userEmail,
    required this.phone,
    required this.items,
    required this.totalAmount,
    required this.status,
    required this.address,
    required this.createdAt,
  });

  int get totalItems => items.fold(0, (sum, i) => sum + i.quantity);

  factory OrderModel.fromMap(Map<String, dynamic> m, String id) {
    // items stored as JSON string in Appwrite
    List<OrderItemModel> items = [];
    final rawItems = m['items'];
    if (rawItems != null) {
      try {
        final decoded = jsonDecode(rawItems.toString()) as List;
        items = decoded
            .map((i) => OrderItemModel.fromMap(i as Map<String, dynamic>))
            .toList();
      } catch (_) {}
    }

    return OrderModel(
      id:          id,
      userId:      m['userId'] ?? '',
      userEmail:   m['userEmail'] ?? '',
      phone:       m['phone'] ?? '',
      totalAmount: (m['totalAmount'] as num?)?.toDouble() ?? 0.0,
      status: OrderStatus.values.firstWhere(
        (e) => e.name == (m['status'] ?? 'pending'),
        orElse: () => OrderStatus.pending,
      ),
      address:   m['address'] ?? '',
      createdAt: DateTime.tryParse(m['\$createdAt'] ?? '') ?? DateTime.now(),
      items:     items,
    );
  }
}