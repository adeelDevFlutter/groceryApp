import 'dart:convert';

import 'package:flutter/foundation.dart';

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

  /// DISCOUNT (muse branch): order karte waqt product ki
  /// ASAL price (discount se pehle). `price` hamesha discounted
  /// (effective) unit price hoti hai — taaki baad mein discount
  /// badalne se purana order na badle. Purane orders mein ye
  /// field nahi hoti — tab `originalPrice == price` (koi
  /// strikethrough nahi dikhta).
  final double originalPrice;

  const OrderItemModel({
    required this.productId,
    required this.productName,
    required this.productNameUr,
    required this.imageId,
    required this.price,
    required this.quantity,
    required this.unit,
    this.originalPrice = -1,
  });

  double get subtotal => price * quantity;

  /// Asal price (missing purane order ke liye `price` hi).
  double get effectiveOriginalPrice =>
      originalPrice < 0 ? price : originalPrice;

  /// Kya is item par discount laga tha?
  bool get hasDiscount => effectiveOriginalPrice > price;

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
      // DISCOUNT (muse branch): asal price SIRF tab save karo
      // jab discount laga ho — warna purana format waisa hi.
      if (hasDiscount) 'originalPrice': effectiveOriginalPrice,
    };
  }

  factory OrderItemModel.fromMap(Map<String, dynamic> m) {
    // FIX 24: price/quantity kabhi String mein bhi aa sakte hain
    // (purane orders / alag format) — String ko bhi parse karo,
    // warna item ki price 0 dikhegi.
    double price = 0;
    final rawPrice = m['price'];
    if (rawPrice is num) {
      price = rawPrice.toDouble();
    } else if (rawPrice is String) {
      price = double.tryParse(rawPrice) ?? 0;
    }

    int quantity = 1;
    final rawQty = m['quantity'];
    if (rawQty is num) {
      quantity = rawQty.toInt();
    } else if (rawQty is String) {
      quantity = int.tryParse(rawQty) ?? 1;
    }

    // DISCOUNT (muse branch): purane orders mein
    // 'originalPrice' nahi hoti — tab price hi asal price hai.
    double originalPrice = price;
    final rawOriginal = m['originalPrice'];
    if (rawOriginal is num) {
      originalPrice = rawOriginal.toDouble();
    } else if (rawOriginal is String) {
      originalPrice = double.tryParse(rawOriginal) ?? price;
    }

    return OrderItemModel(
      productId: m['productId']?.toString() ?? '',
      productName: m['productName']?.toString() ?? '',
      productNameUr: m['productNameUr']?.toString() ?? '',
      imageId: m['imageId']?.toString() ?? '',
      price: price,
      quantity: quantity,
      unit: m['unit']?.toString() ?? '',
      originalPrice: originalPrice,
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
    // FIX 34 (defense): SDK ka `Document.toMap()` attributes ko
    // `data` key ke neeche deta hai — aisa map mile to unwrap kar
    // lo. Asli stored document mein `data` naam ka attribute
    // hota hi nahi, is liye flat map par iska koi asar nahi.
    if (m['data'] is Map) {
      m = Map<String, dynamic>.from(m['data'] as Map);
    }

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

        // FIX 24: items Appwrite mein JSON string ki soorat mein
        // save hota hai, lekin SDK/REST kabhi List, single Map,
        // ya List ke andar JSON string bhi de sakta hai — teeno
        // formats ko support karo, taaki kisi bhi format ka
        // order history mein khaali (0 items / Rs 0) na dikhe.
        if (decodedItems is Map) {
          decodedItems = [decodedItems];
        }

        if (decodedItems is List) {
          items = decodedItems.expand<OrderItemModel>((item) {
            // List ke andar ek poora JSON array string bhi ho
            // sakta hai (string[] attribute) — usko bhi decode.
            if (item is String) {
              final inner = jsonDecode(item);
              if (inner is List) {
                return inner.map<OrderItemModel>(
                  (e) => OrderItemModel.fromMap(
                    Map<String, dynamic>.from(e as Map),
                  ),
                );
              }
              return [
                OrderItemModel.fromMap(
                  Map<String, dynamic>.from(inner as Map),
                ),
              ];
            }

            return [
              OrderItemModel.fromMap(
                Map<String, dynamic>.from(item as Map),
              ),
            ];
          }).toList();
        }
      } catch (e) {
        // FIX 24: pehle yahan chup-chaap items = [] ho jata tha
        // — order number dikhta tha, price/items zero. Ab log
        // mein wajah + raw data likho taaki asal format pata
        // chale aur dobara na ho.
        final raw = rawItems.toString();
        debugPrint(
          '⚠️ Order $id items parse failed ($e). Raw: '
          '${raw.length > 200 ? raw.substring(0, 200) : raw}',
        );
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

    // FIX 24: totalAmount kabhi String mein bhi aa sakta hai.
    double totalAmount = 0;
    final rawTotal = m['totalAmount'];
    if (rawTotal is num) {
      totalAmount = rawTotal.toDouble();
    } else if (rawTotal is String) {
      totalAmount = double.tryParse(rawTotal) ?? 0;
    }

    return OrderModel(
      id: id,
      userId: m['userId']?.toString() ?? '',
      userEmail: m['userEmail']?.toString() ?? '',
      phone: m['phone']?.toString() ?? '',
      items: items,
      totalAmount: totalAmount,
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