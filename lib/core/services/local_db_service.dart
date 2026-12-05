// // // lib/core/services/local_db_service.dart
// // import 'package:get/get.dart';
// // import 'package:grocery_app/data/models/product_model_adapter.dart';
// // import 'package:hive_flutter/hive_flutter.dart';
// // import 'package:grocery_app/data/models/product_model.dart';

// // class LocalDbService extends GetxService {
// //   static const _productBox    = 'products';
// //   static const _metaBox       = 'meta';
// //   static const _maxCached     = 50;   // max products kept locally
// //   static const _cacheMaxAge   = Duration(hours: 1);

// //   late Box<ProductModel> _products;
// //   late Box<dynamic>      _meta;

// //   // ── INIT ──────────────────────────────────────────────
// //   Future<LocalDbService> init() async {
// //     await Hive.initFlutter();

// //     _products = await Hive.openBox<ProductModel>(_productBox);
// //     _meta     = await Hive.openBox(_metaBox);
// //     return this;
// //   }

// //   // ── CACHE VALIDITY ────────────────────────────────────
// //   bool get isCacheValid {
// //     final raw = _meta.get('cache_time') as String?;
// //     if (raw == null) return false;
// //     final saved = DateTime.tryParse(raw);
// //     if (saved == null) return false;
// //     return DateTime.now().difference(saved) < _cacheMaxAge;
// //   }

// //   void _updateCacheTime() =>
// //       _meta.put('cache_time', DateTime.now().toIso8601String());

// //   // ── LOAD ──────────────────────────────────────────────
// //   List<ProductModel> loadProducts() => _products.values.toList();

// //   // ── SMART SAVE (page 1) ───────────────────────────────
// //   // Compares remote first page with local. If IDs differ
// //   // (new products added on server) — prepend new ones and
// //   // drop the oldest beyond _maxCached.
// //   Future<bool> syncFirstPage(List<ProductModel> remote) async {
// //     final localIds  = _products.values.map((p) => p.id).toSet();
// //     final remoteIds = remote.map((p) => p.id).toSet();

// //     final hasNew = remoteIds.any((id) => !localIds.contains(id));
// //     if (!hasNew && _products.isNotEmpty) {
// //       // Nothing changed — just refresh timestamp
// //       _updateCacheTime();
// //       return false; // no update needed
// //     }

// //     // Write all remote products (keyed by id for dedup)
// //     for (final p in remote) {
// //       await _products.put(p.id, p);
// //     }

// //     // Trim to _maxCached — drop oldest keys beyond limit
// //     if (_products.length > _maxCached) {
// //       final keys = _products.keys.toList();
// //       final toDelete = keys.take(_products.length - _maxCached);
// //       await _products.deleteAll(toDelete);
// //     }

// //     _updateCacheTime();
// //     return true; // new products were added
// //   }

// //   // ── APPEND (pagination pages 2+) ─────────────────────
// //   Future<void> appendProducts(List<ProductModel> products) async {
// //     for (final p in products) {
// //       await _products.put(p.id, p);
// //     }
// //     // Trim oldest if over limit
// //     if (_products.length > _maxCached) {
// //       final keys = _products.keys.toList();
// //       final toDelete = keys.take(_products.length - _maxCached);
// //       await _products.deleteAll(toDelete);
// //     }
// //   }

// //   // ── CLEAR ─────────────────────────────────────────────
// //   Future<void> clearProductCache() async {
// //     await _products.clear();
// //     await _meta.delete('cache_time');
// //   }

// //   // ── FAVOURITES (separate box) ─────────────────────────
// //   List<ProductModel> loadFavourites() {
// //     final box = Hive.isBoxOpen('favourites')
// //         ? Hive.box<ProductModel>('favourites')
// //         : null;
// //     return box?.values.toList() ?? [];
// //   }

// //   Future<void> saveFavourites(List<ProductModel> products) async {
// //     final box = await Hive.openBox<ProductModel>('favourites');
// //     await box.clear();
// //     for (final p in products) {
// //       await box.put(p.id, p);
// //     }
// //   }
// // }


// // lib/core/services/local_db_service.dart
// import 'package:get/get.dart';
// import 'package:hive_flutter/hive_flutter.dart';
// import 'package:grocery_app/data/models/product_model.dart';

// class LocalDbService extends GetxService {
//   static const _productBox   = 'products';
//   static const _favouriteBox = 'favourites';
//   static const _metaBox      = 'meta';
//   static const _maxCached    = 100; // increased to hold all products
//   static const _cacheMaxAge  = Duration(hours: 1);

//   late Box<ProductModel> _products;
//   late Box<ProductModel> _favourites;
//   late Box<dynamic>      _meta;

//   Future<LocalDbService> init() async {
//     _products   = await Hive.openBox<ProductModel>(_productBox);
//     _favourites = await Hive.openBox<ProductModel>(_favouriteBox);
//     _meta       = await Hive.openBox(_metaBox);
//     print('✅ Hive boxes opened — ${_products.length} products cached');
//     return this;
//   }

//   // ── CACHE TIME ────────────────────────────────────────
//   bool get isCacheValid {
//     final raw = _meta.get('cache_time') as String?;
//     if (raw == null) return false;
//     final saved = DateTime.tryParse(raw);
//     if (saved == null) return false;
//     return DateTime.now().difference(saved) < _cacheMaxAge;
//   }

//   void _updateCacheTime() =>
//       _meta.put('cache_time', DateTime.now().toIso8601String());

//   // ── PRODUCTS ──────────────────────────────────────────
//   List<ProductModel> loadProducts() {
//     final list = _products.values.toList();
//     print('📦 loadProducts: ${list.length} from Hive');
//     return list;
//   }

//   // ── SYNC ALL — replaces old syncFirstPage ─────────────
//   // Writes all remote products, removes deleted ones, trims if over limit
//   Future<bool> syncAllProducts(List<ProductModel> remote) async {
//     final localIds  = _products.values.map((p) => p.id).toSet();
//     final remoteIds = remote.map((p) => p.id).toSet();

//     // Check if anything changed
//     final hasNew     = remoteIds.any((id) => !localIds.contains(id));
//     final hasRemoved = localIds.any((id) => !remoteIds.contains(id));

//     if (!hasNew && !hasRemoved) {
//       _updateCacheTime();
//       return false; // nothing changed
//     }

//     // Write all remote products
//     for (final p in remote) {
//       await _products.put(p.id, p);
//     }

//     // Remove products deleted from Appwrite
//     for (final id in localIds) {
//       if (!remoteIds.contains(id)) {
//         await _products.delete(id);
//         print('🗑️ Removed deleted product: $id');
//       }
//     }

//     // Trim if over max
//     if (_products.length > _maxCached) {
//       final keys     = _products.keys.toList();
//       final toDelete = keys.take(_products.length - _maxCached);
//       await _products.deleteAll(toDelete);
//     }

//     _updateCacheTime();
//     print('✅ Hive synced — ${_products.length} products stored');
//     return true;
//   }

//   // ── APPEND (pagination) ───────────────────────────────
//   Future<void> appendProducts(List<ProductModel> products) async {
//     for (final p in products) {
//       await _products.put(p.id, p);
//     }
//     if (_products.length > _maxCached) {
//       final keys     = _products.keys.toList();
//       final toDelete = keys.take(_products.length - _maxCached);
//       await _products.deleteAll(toDelete);
//     }
//     print('➕ Appended — ${_products.length} total in Hive');
//   }

//   Future<void> clearProductCache() async {
//     await _products.clear();
//     await _meta.delete('cache_time');
//     print('🗑️ Product cache cleared');
//   }

//   // ── FAVOURITES ────────────────────────────────────────
//   List<ProductModel> loadFavourites() => _favourites.values.toList();

//   Future<void> saveFavourites(List<ProductModel> products) async {
//     await _favourites.clear();
//     for (final p in products) {
//       await _favourites.put(p.id, p);
//     }
//     print('💾 Saved ${products.length} favourites');
//   }
// }

















import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:grocery_app/data/models/product_model.dart';

// class LocalDbService extends GetxService {
//   static const _productBox   = 'products';
//   static const _favouriteBox = 'favourites';
//   static const _metaBox      = 'meta';
//   static const _maxCached    = 10; // ✅ strict limit
//   static const _cacheMaxAge  = Duration(hours: 6);

//   late Box<ProductModel> _products;
//   late Box<ProductModel> _favourites;
//   late Box<dynamic>      _meta;

//   Future<LocalDbService> init() async {
//     _products   = await Hive.openBox<ProductModel>(_productBox);
//     _favourites = await Hive.openBox<ProductModel>(_favouriteBox);
//     _meta       = await Hive.openBox(_metaBox);
//     print('✅ Hive: ${_products.length} products cached');
//     return this;
//   }

//   // ── CACHE VALIDITY ────────────────────────────────────
//   bool get isCacheValid {
//     final raw   = _meta.get('cache_time') as String?;
//     final saved = raw != null ? DateTime.tryParse(raw) : null;
//     return saved != null &&
//         DateTime.now().difference(saved) < _cacheMaxAge;
//   }

//   void _touchCache() =>
//       _meta.put('cache_time', DateTime.now().toIso8601String());

//   // ── PRODUCTS ──────────────────────────────────────────
//   // Returns latest 10 in LIFO order
//   List<ProductModel> loadProducts() {
//     final list = _products.values.toList().reversed.toList();
//     return list.take(_maxCached).toList();
//   }

//   int get productCount => _products.length;

//   // ✅ Saves ONLY the first 10 from remote (newest first)
//   // Future<bool> syncProducts(List<ProductModel> remote) async {
//   //   if (remote.isEmpty) return false;

//   //   final incoming  = remote.take(_maxCached).toList();
//   //   final localIds  = _products.values.map((p) => p.id).toSet();
//   //   final remoteIds = incoming.map((p) => p.id).toSet();

//   //   final changed = remoteIds.any((id) => !localIds.contains(id)) ||
//   //                   localIds.any((id) => !remoteIds.contains(id));

//   //   if (!changed) { _touchCache(); return false; }

//   //   // ✅ Full replace — always keep latest 10 only
//   //   await _products.clear();
//   //   for (final p in incoming) {
//   //     await _products.put(p.id, p);
//   //   }

//   //   _touchCache();
//   //   print('✅ Cache: ${_products.length} products saved');
//   //   return true;
//   // }
//   Future<void> syncProducts(List<ProductModel> products) async {
//   final box = Hive.box<ProductModel>('products'); // or however you store it
//   for (final p in products) {
//     await box.put(p.id, p); // keyed by id → merges, doesn't wipe
//   }
// }

//   Future<void> clearProducts() async {
//     await _products.clear();
//     await _meta.delete('cache_time');
//   }

//   // ── FAVOURITES ────────────────────────────────────────
//   List<ProductModel> loadFavourites() => _favourites.values.toList();

//   Future<void> saveFavourites(List<ProductModel> products) async {
//     await _favourites.clear();
//     for (final p in products) {
//       await _favourites.put(p.id, p);
//     }
//   }
// }


class LocalDbService extends GetxService {
  static const _productBox   = 'products';
  static const _favouriteBox = 'favourites';
  static const _metaBox      = 'meta';
  static const _maxCached    = 10; // strict limit, enforced on write
  // Voice-agent/search cache cap (see mergeSearchResults below).
  // UI pagination still uses _maxCached = 10 / pageSize = 10.
  static const _agentCacheMax = 500;
  static const _cacheMaxAge  = Duration(hours: 6);

  late Box<ProductModel> _products;
  late Box<ProductModel> _favourites;
  late Box<dynamic>      _meta;

  Future<LocalDbService> init() async {
    _products   = await Hive.openBox<ProductModel>(_productBox);
    _favourites = await Hive.openBox<ProductModel>(_favouriteBox);
    _meta       = await Hive.openBox(_metaBox);
    print('✅ Hive: ${_products.length} products cached');
    return this;
  }

  bool get isCacheValid {
    final raw   = _meta.get('cache_time') as String?;
    final saved = raw != null ? DateTime.tryParse(raw) : null;
    return saved != null && DateTime.now().difference(saved) < _cacheMaxAge;
  }

  void _touchCache() =>
      _meta.put('cache_time', DateTime.now().toIso8601String());

  List<ProductModel> loadProducts() =>
      _products.values.toList().reversed.take(_maxCached).toList();

  /// Full cache, no 10-item cap — for the voice agent / search only.
  ///
  /// loadProducts() deliberately returns only the first page (10)
  /// for the UI offline fallback. The agent searches the whole
  /// cached catalogue, so it uses this. UI pagination
  /// (pageSize = 10) is not affected.
  List<ProductModel> loadAllCachedProducts() =>
      _products.values.toList();

  int get productCount => _products.length;

  /// Call this ONLY for page 1 (offset == 0). This is the offline
  /// fallback cache, not a mirror of every page the user scrolls through.
  /// Always a full replace, always capped, so it can never grow.
  Future<void> cacheFirstPage(List<ProductModel> firstPageProducts) async {
    final capped = firstPageProducts.take(_maxCached).toList();

    await _products.clear();
    for (final p in capped) {
      await _products.put(p.id, p);
    }
    _touchCache();
    print('✅ Cache: ${_products.length} products saved (first page only)');
  }

  Future<void> clearProducts() async {
    await _products.clear();
    await _meta.delete('cache_time');
  }

  List<ProductModel> loadFavourites() => _favourites.values.toList();

  Future<void> saveFavourites(List<ProductModel> products) async {
    await _favourites.clear();
    for (final p in products) {
      await _favourites.put(p.id, p);
    }
  }

  Future<void> syncProducts(List<ProductModel> products) async {
  if (products.isEmpty) return;

  final capped = products.take(_maxCached).toList();

  await _products.clear();
  for (final p in capped) {
    await _products.put(p.id, p);
  }

  _touchCache();
  print('✅ Cache: ${_products.length} products saved');
}

  /// Merges search results into the cache without wiping it.
  ///
  /// Unlike syncProducts()/cacheFirstPage() (full replace,
  /// capped at 10), this only adds/updates by id. Capped at
  /// _agentCacheMax so the box cannot grow without bound when
  /// the catalogue grows to 3,000-4,000 products: only the most
  /// recent 500 cached products are kept, oldest first out.
  /// The full catalogue is NEVER held in memory — the agent
  /// searches Appwrite (paged, max 100/query) on a cache miss
  /// instead. Note: this does NOT touch the cache timestamp,
  /// because a partial merge must not mark the whole cache
  /// fresh — staleness is handled by the fresh price/stock
  /// check at order-confirm time.
  Future<void> mergeSearchResults(
    List<ProductModel> products,
  ) async {
    if (products.isEmpty) return;

    for (final p in products) {
      await _products.put(p.id, p);
    }

    if (_products.length > _agentCacheMax) {
      final keys = _products.keys.toList();
      final toDelete =
          keys.take(_products.length - _agentCacheMax);
      await _products.deleteAll(toDelete);
    }
  }
}