

import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:grocery_app/data/models/product_model.dart';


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