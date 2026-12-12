import 'dart:convert';

import 'package:flutter/foundation.dart';

enum OrderStatus {
  pending,
  confirmed,
  preparing,
  // TRACKING (muse branch, Dec 2026): "On the way" timeline
  // ka chautha step hai — admin panel status update par ye
  // status bhejta hai. Timeline mein ye step sirf tab active
  // hota hai jab status asal mein ye ho (koi fake progress nahi).
  onTheWay,
  delivered,
  cancelled,
}

/// Status string ko enum se milao — admin ki spelling ('on_the_way',
/// 'on the way', 'onTheWay') bhi chale. 'placed' = pending
/// (statusHistory mein pehla event "placed" likha jata hai).
OrderStatus orderStatusFromString(String raw) {
  final normalized = raw
      .toLowerCase()
      .replaceAll(RegExp(r'[_\s-]'), '');
  if (normalized == 'placed') return OrderStatus.pending;
  for (final s in OrderStatus.values) {
    if (s.name.toLowerCase() == normalized) return s;
  }
  return OrderStatus.pending;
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


/// DELIVERY SLOT + TRACKING (muse branch, Dec 2026).
///
/// Status history ka aik event — order doc ke `statusHistory`
/// attribute mein JSON string array ki soorat mein save hota hai:
///   [{"status":"placed","at":"2026-12-12T10:00:00.000Z"}, ...]
/// App place order par "placed" likhta hai; admin panel status
/// update par naya event append karta hai (EXACT yehi format,
/// dono taraf). Attribute na ho to history khaali hoti hai aur
/// timeline sirf status + $createdAt/$updatedAt se chalti hai.
class OrderStatusEvent {
  final OrderStatus status;
  final DateTime at;

  /// History mein likhi ASAL string (masalan 'placed') —
  /// toMap isi ko wapas likhta hai, taaki history round-trip
  /// par 'placed' → 'pending' na ban jaye. Admin contract:
  /// history mein pehla event 'placed' hi rehta hai.
  final String rawStatus;

  const OrderStatusEvent({
    required this.status,
    required this.at,
    required this.rawStatus,
  });

  Map<String, dynamic> toMap() => {
        'status': rawStatus,
        'at': at.toIso8601String(),
      };

  static OrderStatusEvent? tryParse(dynamic raw) {
    if (raw is! Map) return null;
    final statusValue = raw['status']?.toString() ?? '';
    final normalized = statusValue
        .toLowerCase()
        .replaceAll(RegExp(r'[_\s-]'), '');
    // Na-pehchana status ho to event hi skip karo (placed =
    // pending, baqi enum names — admin spellings bhi chalti hain).
    final known = normalized == 'placed' ||
        OrderStatus.values.any(
          (e) => e.name.toLowerCase() == normalized,
        );
    if (!known) return null;
    final status = orderStatusFromString(statusValue);
    final at = DateTime.tryParse(raw['at']?.toString() ?? '');
    if (at == null) return null;
    return OrderStatusEvent(
      status: status,
      at: at,
      rawStatus: statusValue,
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

  /// Appwrite `$updatedAt` — current step ka waqt (fallback).
  final DateTime? updatedAt;

  /// DELIVERY SLOT (muse branch): stored value — 'ASAP' ya
  /// 'YYYY-MM-DD|HH:MM-HH:MM'. Attribute na ho to '' (ASAP).
  final String deliverySlot;

  /// STATUS HISTORY (muse branch): `statusHistory` attribute
  /// ki raw JSON string (na ho to null). Parse ke liye
  /// [statusHistory] getter dekho.
  final String? statusHistoryJson;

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
    this.updatedAt,
    this.deliverySlot = '',
    this.statusHistoryJson,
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
  // DELIVERY SLOT + STATUS HISTORY (muse branch, Dec 2026)
  // ============================================================
  /// Slot chuna gaya ho ya nahi — '' matlab ASAP (default).
  bool get hasDeliverySlot => deliverySlot.trim().isNotEmpty;

  /// Display label — 'ASAP' ho to "jald az jald", warna
  /// DeliverySlot.parse se din + waqt.
  String deliverySlotLabel(bool isUrdu) {
    if (!hasDeliverySlot) {
      return isUrdu ? 'جلد از جلد' : 'As soon as possible';
    }
    // DeliverySlot yahan import nahi — format seedha parse karo
    // taaki model ka dependency graph chhota rahe.
    final raw = deliverySlot.trim();
    if (raw == 'ASAP') {
      return isUrdu ? 'جلد از جلد' : 'As soon as possible';
    }
    // ADMIN CONTRACT: slot ISO8601 date-time bhi ho sakta hai
    // (admin dono dikhata hai) — usay bhi khoobsurat dikhao.
    if (raw.contains('T')) {
      final parsed = DateTime.tryParse(raw);
      if (parsed != null) {
        const months = [
          '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
          'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
        ];
        final hour12 =
            parsed.hour % 12 == 0 ? 12 : parsed.hour % 12;
        final suffix = parsed.hour < 12 ? 'AM' : 'PM';
        return '${parsed.day} ${months[parsed.month]} · '
            '$hour12:${parsed.minute.toString().padLeft(2, '0')} $suffix';
      }
    }
    try {
      final parts = raw.split('|');
      final date = DateTime.parse(parts[0]);
      final times = parts[1].split('-');
      final start = _slotHourLabel(times[0]);
      final end = _slotHourLabel(times[1]);
      const months = [
        '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
      ];
      final now = DateTime.now();
      final isToday = date.year == now.year &&
          date.month == now.month &&
          date.day == now.day;
      final tomorrow = now.add(const Duration(days: 1));
      final isTomorrow = date.year == tomorrow.year &&
          date.month == tomorrow.month &&
          date.day == tomorrow.day;
      final day = isToday
          ? (isUrdu ? 'آج' : 'Today')
          : isTomorrow
              ? (isUrdu ? 'کل' : 'Tomorrow')
              : '${date.day} ${months[date.month]}';
      return '$day, ${date.day} ${months[date.month]} · $start – $end';
    } catch (_) {
      return raw;
    }
  }

  static String _slotHourLabel(String hhmm) {
    final hour = int.tryParse(hhmm.split(':').first) ?? 0;
    final h12 = hour % 12 == 0 ? 12 : hour % 12;
    return '$h12:00 ${hour < 12 ? 'AM' : 'PM'}';
  }

  /// Parsed status history — ghalat JSON / ghalat entry par
  /// khaali list (crash nahi). History mein "placed" na ho to
  /// bhi placed ka waqt createdAt se milta hai (neeche dekho).
  List<OrderStatusEvent> get statusHistory {
    final raw = statusHistoryJson;
    if (raw == null || raw.trim().isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .map(OrderStatusEvent.tryParse)
          .whereType<OrderStatusEvent>()
          .toList();
    } catch (_) {
      return const [];
    }
  }

  /// Kisi status ka waqt — pehle history se, warna fallback:
  /// placed → $createdAt, current status → $updatedAt.
  /// Na mile to null (timeline phir waqt ke baghair dikhata hai).
  DateTime? statusTime(OrderStatus s) {
    for (final e in statusHistory) {
      if (e.status == s) return e.at;
    }
    if (s == OrderStatus.pending) return createdAt;
    if (s == status) return updatedAt ?? createdAt;
    return null;
  }

  /// Timeline ke steps — cancelled order par sirf placed +
  /// cancelled dikhate hain (neeche widget mein).
  static const List<OrderStatus> trackingSteps = [
    OrderStatus.pending,
    OrderStatus.confirmed,
    OrderStatus.preparing,
    OrderStatus.onTheWay,
    OrderStatus.delivered,
  ];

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

    final status = orderStatusFromString(statusValue);

    // ----------------------------------------------------------
    // CREATED AT
    // ----------------------------------------------------------
    final createdAtValue =
        m['\$createdAt']?.toString();

    final createdAt = createdAtValue != null
        ? DateTime.tryParse(createdAtValue) ?? DateTime.now()
        : DateTime.now();

    // $updatedAt — current step ka waqt (fallback).
    final updatedAtValue = m['\$updatedAt']?.toString();
    final updatedAt = updatedAtValue != null
        ? DateTime.tryParse(updatedAtValue)
        : null;

    // ----------------------------------------------------------
    // DELIVERY SLOT + STATUS HISTORY (muse branch)
    // ----------------------------------------------------------
    // Attribute na ho to '' / null — purane orders pehle
    // jaise hi dikhte hain (ASAP + status-only timeline).
    final rawSlot = m['deliverySlot'];
    final deliverySlot =
        rawSlot is String ? rawSlot : rawSlot?.toString() ?? '';
    final rawHistory = m['statusHistory'];
    final statusHistoryJson = rawHistory is String
        ? (rawHistory.trim().isEmpty ? null : rawHistory)
        : rawHistory == null
            ? null
            : jsonEncode(rawHistory);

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
      updatedAt: updatedAt,
      deliverySlot: deliverySlot,
      statusHistoryJson: statusHistoryJson,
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

      // DELIVERY SLOT + TRACKING (muse branch): sirf tab
      // bhejo jab value ho — attribute na hone par bhi
      // purana order format waisa hi rehta hai.
      if (deliverySlot.trim().isNotEmpty)
        'deliverySlot': deliverySlot.trim(),
      if (statusHistoryJson != null &&
          statusHistoryJson!.trim().isNotEmpty)
        'statusHistory': statusHistoryJson,
    };
  }
}