// import 'dart:convert';
// import 'package:hive_flutter/hive_flutter.dart';
// import 'package:grocery_app/data/models/product_model.dart';

// /// Handles all local caching using Hive.
// /// No generated code needed — stores products as JSON strings.
// class ProductCacheService {
//   static const String _boxName = 'products_cache';
//   static const String _productsKey = 'all_products';
//   static const String _timestampKey = 'last_fetched_at';

//   /// How long before we consider cache "stale" and refetch from Firestore.
//   /// Even with a listener, this guards against edge cases (app killed mid-sync).
//   static const Duration _staleAfter = Duration(hours: 6);

//   late Box _box;

//   // ── INIT ──────────────────────────────────────────────
//   /// Call once from main() before runApp()
//   static Future<void> init() async {
//     await Hive.initFlutter();
//     await Hive.openBox(_boxName);
//   }

//   ProductCacheService() {
//   if (!Hive.isBoxOpen(_boxName)) {
//     throw Exception(
//       'Products cache box is not open. Call ProductCacheService.init() first.',
//     );
//   }

//   _box = Hive.box(_boxName);
// }

//   // ── WRITE ─────────────────────────────────────────────
//   Future<void> saveProducts(
//     List<ProductModel> products) async {
//   await _box.put(
//     _productsKey,
//     products.map((e) => e.toMap()).toList(),
//   );

//   await _box.put(
//     _timestampKey,
//     DateTime.now().toIso8601String(),
//   );
// }

//   // ── READ ──────────────────────────────────────────────
//  List<ProductModel> getCachedProducts() {
//   final raw = _box.get(_productsKey);

//   if (raw == null) {
//     return [];
//   }

//   final list = List<Map>.from(raw);

//   return list.map((e) {
//     final map =
//         Map<String, dynamic>.from(e);

//     return ProductModel.fromMap(
//       map,
//       map['id'],
//     );
//   }).toList();
// }

//   // ── METADATA ──────────────────────────────────────────
//   bool get hasCache => _box.containsKey(_productsKey);

//   bool get isStale {
//     final raw = _box.get(_timestampKey) as String?;
//     if (raw == null) return true;
//     final saved = DateTime.tryParse(raw);
//     if (saved == null) return true;
//     return DateTime.now().difference(saved) > _staleAfter;
//   }

//   DateTime? get lastFetchedAt {
//     final raw = _box.get(_timestampKey) as String?;
//     if (raw == null) return null;
//     return DateTime.tryParse(raw);
//   }

//   // ── CLEAR ─────────────────────────────────────────────
//   Future<void> clearCache() async {
//     await _box.deleteAll([_productsKey, _timestampKey]);
//   }
// }