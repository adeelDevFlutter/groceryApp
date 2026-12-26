

//       '/documents',



//       Uri.parse(
//         '/documents',


//   bool isUrdu = false,


//       ? ['name_ur', 'description_ur']


//         ? (p.nameUr.toLowerCase().contains(lower) ||
//         : (p.name.toLowerCase().contains(lower) ||
//   required String orderAttr,   // 'price' or 'name'
//   required bool   ascending,


//         p.nameUr.contains(trimmed) ||
//         p.description.toLowerCase().contains(lower) ||


            
          
            
          
//                descUr.contains(searchTerm) ||
//                normalizedName.contains(normalizedTerm) ||
//           p.name.toLowerCase().contains(searchTerm) ||


        
        
//       Uri.parse(
//         '/documents',


//     required String orderAttr,
//     required bool ascending,


//         p.name.toLowerCase().contains(lower) ||
//         p.nameUr.contains(trimmed) ||
//         p.description.toLowerCase().contains(lower) ||
    

//               p.nameUr.contains(trimmed) ||
//               p.description.toLowerCase().contains(lower) ||


        
        
//       Uri.parse(
//         '/documents',


//     required String orderAttr,
//     required bool ascending,


//         p.name.toLowerCase().contains(lower) ||
//         p.nameUr.contains(trimmed) ||
//         p.description.toLowerCase().contains(lower) ||
    

//               p.nameUr.contains(trimmed) ||
//               p.description.toLowerCase().contains(lower) ||


        
        
//       Uri.parse(
//         '/documents',


//     required String orderAttr,
//     required bool ascending,


import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'package:grocery_app/core/constants/appwrite_constants.dart';
import 'package:grocery_app/core/services/appwrite_service.dart';
import 'package:grocery_app/core/services/local_db_service.dart';
import 'package:grocery_app/data/models/product_model.dart';

class ProductRepository {
  final LocalDbService _local;

  // ============================================================
  // PAGINATION / FREE-TIER SETTINGS
  // ============================================================
  /// Normal product page size.
  ///
  /// Keep this small because Appwrite database reads are counted
  /// per returned document/row.
  static const int pageSize = 10;

  /// Search result limit PER FIELD.
  ///
  /// Search is performed against:
  /// name
  /// name_ur
  /// description
  /// description_ur
  ///
  /// 20 x 4 = maximum 80 raw results.
  /// Duplicates are removed before returning the final list.
  static const int searchPageSize = 20;

  /// Maximum number of products returned from a search.
  ///
  /// This prevents a single search from filling memory with
  /// hundreds of products.
  static const int maxSearchResults = 50;

  /// Minimum local-cache matches that answer a search on their
  /// own, without spending Appwrite reads (cache-first, muse
  /// branch search Fix 3). If the Hive cache already has this
  /// many matches, the Appwrite queries are skipped entirely —
  /// the user sees results instantly and the free tier is saved.
  /// Fewer matches = cache miss, so Appwrite is still queried
  /// and newly added products can be found.
  static const int minCacheResultsForCacheOnly = 5;

  /// Number of featured products fetched per Appwrite request.
  static const int featuredPageSize = 10;

  /// Maximum featured products that can be fetched.
  ///
  /// Kept high enough so your existing featured functionality
  /// continues to work for normal grocery catalogs.
  ///
  /// If you only want 10-20 featured products in the home carousel,
  /// this can safely be reduced later.
  static const int maxFeaturedProducts = 10;

  // ============================================================
  // FIX 35 (muse branch): OUT-OF-STOCK SAB SE NEECHE
  // ============================================================
  /// Stable sort: in-stock pehle, out-of-stock aakhir mein.
  ///
  /// Har group ke andar pehle wali order barkarar rehti hai
  /// (Appwrite se $createdAt order mein aayi hui), is liye
  /// pagination (pageSize = 10) aur orderBy nahi toot-ta.
  ///
  /// CAVEAT: ye sort HAR PAGE ke andar hoti hai — page 1 ka
  /// out-of-stock item page 1 ke aakhir mein rehta hai, page 2
  /// ke in-stock items ke pehle. Poori catalogue par aik
  /// global sort ke liye server-side orderBy('stock') chahiye
  /// hota, jo maujooda $createdAt order badal deta — is liye
  /// woh nahi kiya gaya.
  static List<ProductModel> sortInStockFirst(
    List<ProductModel> products,
  ) {
    final inStock = <ProductModel>[];
    final outOfStock = <ProductModel>[];

    for (final p in products) {
      if (p.isOutOfStock) {
        outOfStock.add(p);
      } else {
        inStock.add(p);
      }
    }

    return [...inStock, ...outOfStock];
  }

  /// Sorting page size for the NEW paginated sorting methods.
  static const int sortPageSize = 10;

  ProductRepository(this._local);

  // ============================================================
  // APPWRITE HEADERS
  // ============================================================
  Map<String, String> get _headers => {
        'X-Appwrite-Project': AppwriteService.projectId,
        'Content-Type': 'application/json',
      };

  // ============================================================
  // LOCAL
  // ============================================================
  /// FIX 35: offline/cache fallback bhi in-stock pehle dikhaye —
  /// controller is ko home/category/featured lists mein seedha
  /// dikhata hai, is liye sort yahin lagayi gayi hai.
  List<ProductModel> loadFromLocal() =>
      sortInStockFirst(_local.loadProducts());

  /// Full Hive cache (no 10-item cap) — for the voice agent only.
  ///
  /// loadFromLocal() returns at most 10 products (the first-page
  /// offline fallback). The agent needs to search everything the
  /// phone has cached, so it uses this instead. UI pagination
  /// still uses pageSize = 10.
  List<ProductModel> loadAllFromLocal() =>
      _local.loadAllCachedProducts();

  int get localCount => _local.productCount;

  // ============================================================
  // FIRST PAGE
  // ============================================================
  Future<List<ProductModel>> getFirstPage() async {
    try {
      final remote = await _fetchRemote(offset: 0);

      if (remote.isNotEmpty) {
        await _local.syncProducts(remote);
      }

      return remote;
    } catch (e) {
      debugPrint('❌ getFirstPage error: $e');

      // Preserve your existing offline behavior.
      return _local.loadProducts();
    }
  }

  // ============================================================
  // NEXT PAGE - ALL PRODUCTS
  // ============================================================
  Future<List<ProductModel>> getPage(int offset) async {
    if (offset < 0) {
      debugPrint('⚠️ Invalid offset: $offset');
      return [];
    }

    try {
      final page = await _fetchRemote(offset: offset);

      debugPrint(
        '✅ getPage(offset: $offset) -> ${page.length} products',
      );

      return page;
    } catch (e) {
      debugPrint('❌ getPage($offset): $e');
      return [];
    }
  }

  // ============================================================
  // CATEGORY PAGINATION
  // ============================================================
  /// Paginated category loading.
  ///
  /// Example:
  ///
  /// category has 100 products
  ///
  /// offset 0  -> 1-10
  /// offset 10 -> 11-20
  /// offset 20 -> 21-30
  ///
  /// etc.
  Future<List<ProductModel>> getCategoryProductsPage(
    String categoryId,
    int offset,
  ) async {
    if (categoryId.trim().isEmpty) {
      return [];
    }

    if (offset < 0) {
      debugPrint('⚠️ Invalid category offset: $offset');
      return [];
    }

    try {
      // FIX (muse branch): stable order for pagination — same
      // reason as _fetchRemote: without orderBy, a new product
      // can shift pages and cause duplicates/missing items.
      final queries = [
        jsonEncode({
          'method': 'equal',
          'attribute': 'category',
          'values': [categoryId],
        }),
        jsonEncode({
          'method': 'orderAsc',
          'attribute': '\$createdAt',
        }),
        jsonEncode({
          'method': 'limit',
          'values': [pageSize],
        }),
        jsonEncode({
          'method': 'offset',
          'values': [offset],
        }),
      ];

      final uri = _buildUri(queries: queries);

      debugPrint(
        '🌐 Category page: category=$categoryId offset=$offset limit=$pageSize',
      );

      final response = await http.get(
        uri,
        headers: _headers,
      );

      if (response.statusCode == 200) {
        // FIX 35: is page (10) ke andar in-stock pehle,
        // out-of-stock aakhir mein.
        final products = sortInStockFirst(_parse(response));

        debugPrint(
          '✅ Category page returned ${products.length} products',
        );

        return products;
      }

      debugPrint(
        '❌ Category HTTP ${response.statusCode}: ${response.body}',
      );

      return [];
    } catch (e) {
      debugPrint(
        '❌ Error fetching category page: $e',
      );

      return [];
    }
  }

  // ============================================================
  // CATEGORY - EXISTING METHOD
  // ============================================================
  /// Category first page (pageSize = 10, kept on purpose —
  /// Aadi wants 10-by-10 loading).
  ///
  /// FIX (muse branch): the old version queried the wrong
  /// Appwrite attribute ('categoryId' — no such attribute
  /// exists, the real one is 'category'), so the remote call
  /// always returned empty and only the 10-item Hive cache was
  /// shown. It now delegates to getCategoryProductsPage(),
  /// which uses the correct attribute and the same
  /// pageSize/offset paging as the category page.
  Future<List<ProductModel>> getByCategory(
    String categoryId,
  ) async {
    if (categoryId.trim().isEmpty) {
      return [];
    }

    // First page, correct attribute, same paging as the
    // category page (pageSize = 10, offset 0).
    final remote = await getCategoryProductsPage(categoryId, 0);

    if (remote.isNotEmpty) {
      return remote;
    }

    // Preserve your existing offline behavior.
    // FIX 35: in-stock pehle, out-of-stock aakhir mein.
    return sortInStockFirst(
      _local
          .loadProducts()
          .where(
            (p) => p.categoryId == categoryId,
          )
          .take(pageSize)
          .toList(),
    );
  }

  // ============================================================
  // FETCH BY IDS (voice agent fresh check)
  // ============================================================
  /// Fetches a small set of products by their Appwrite document
  /// ids in ONE query (equal on \$id, limit = ids.length,
  /// max 100).
  ///
  /// The voice agent uses this once, just before placing an
  /// order, to re-check price/stock for the whole cart. One
  /// query for the whole cart — not one query per item — so the
  /// Appwrite free tier (500K reads/month) is not wasted.
  /// Returns [] on any error; callers must treat that as
  /// "no fresh data", not as "products do not exist".
  Future<List<ProductModel>> getProductsByIds(
    List<String> ids,
  ) async {
    final clean =
        ids.where((id) => id.trim().isNotEmpty).toSet().toList();

    if (clean.isEmpty) {
      return [];
    }

    // Appwrite returns at most 100 documents per query.
    final limited = clean.take(100).toList();

    try {
      final uri = _buildUri(
        queries: [
          jsonEncode({
            'method': 'equal',
            'attribute': '\$id',
            'values': limited,
          }),
          jsonEncode({
            'method': 'limit',
            'values': [limited.length],
          }),
        ],
      );

      final response = await http.get(
        uri,
        headers: _headers,
      );

      if (response.statusCode == 200) {
        return _parse(response);
      }

      debugPrint(
        '❌ getProductsByIds HTTP ${response.statusCode}',
      );

      return [];
    } catch (e) {
      debugPrint(
        '❌ getProductsByIds error: $e',
      );

      return [];
    }
  }


  // lib/data/repositories/product_repository.dart
/// Fetches all distinct brands available in a category.
/// Uses a two-page fetch to keep reads low.
// lib/data/repositories/product_repository.dart
/// Returns a map: { "Molfix": "ملفکس", "Pampers": "پیمپرز", ... }
/// Key = English brand (used for API queries)
/// Value = Urdu brand (may be empty if not provided)
Future<Map<String, String>> getBrandsForCategory(String categoryId) async {
  if (categoryId.trim().isEmpty) return {};

  try {
    final uri = _buildUri(
      queries: [
        jsonEncode({
          'method': 'equal',
          'attribute': 'category',
          'values': [categoryId],
        }),
        jsonEncode({
          'method': 'select',
          'values': ['brand', 'brand_ur'],   // ✅ fetch both
        }),
        jsonEncode({
          'method': 'limit',
          'values': [100],
        }),
      ],
    );

    final response = await http.get(uri, headers: _headers);

    if (response.statusCode != 200) {
      debugPrint('❌ getBrandsForCategory HTTP ${response.statusCode}');
      return {};
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final documents = decoded['documents'] as List? ?? [];

    final brands = <String, String>{};

    for (final doc in documents) {
      if (doc is! Map<String, dynamic>) continue;

      final en = (doc['brand']    ?? '').toString().trim();
      final ur = (doc['brand_ur'] ?? '').toString().trim();

      if (en.isEmpty) continue;

      // Keep the first Urdu we see for this brand
      if (!brands.containsKey(en) || (brands[en]!.isEmpty && ur.isNotEmpty)) {
        brands[en] = ur;
      }
    }

    debugPrint('🏷️ Brands: $brands');
    return brands;
  } catch (e) {
    debugPrint('❌ getBrandsForCategory: $e');
    return {};
  }
}

/// Paginated category fetch with an optional brand filter.
Future<List<ProductModel>> getCategoryProductsFiltered({
  required String categoryId,
  String? brand,          // null or empty = no filter
  int offset = 0,
}) async {
  if (categoryId.trim().isEmpty || offset < 0) return [];

  try {
    final queries = <String>[
      jsonEncode({
        'method': 'equal',
        'attribute': 'category',
        'values': [categoryId],
      }),
    ];

    // ✅ Add brand filter only if provided
    if (brand != null && brand.trim().isNotEmpty) {
      queries.add(jsonEncode({
        'method': 'equal',
        'attribute': 'brand',
        'values': [brand.trim()],
      }));
    }

    queries
      ..add(jsonEncode({
        'method': 'orderAsc',
        'attribute': '\$createdAt',
      }))
      ..add(jsonEncode({
        'method': 'limit',
        'values': [pageSize],
      }))
      ..add(jsonEncode({
        'method': 'offset',
        'values': [offset],
      }));

    final uri = _buildUri(queries: queries);

    debugPrint(
      '🌐 Category+Brand fetch: '
      'category=$categoryId brand=${brand ?? "(all)"} offset=$offset',
    );

    final response = await http.get(uri, headers: _headers);
    // FIX 35: is page (10) ke andar in-stock pehle,
    // out-of-stock aakhir mein.
    return sortInStockFirst(_parse(response));
  } catch (e) {
    debugPrint('❌ getCategoryProductsFiltered: $e');
    return [];
  }
}

/// Bulk fetch of one brand inside one category, for the brand +
/// type filter (ProductType.deriveTypes needs the brand's real
/// products to know which type chips exist).
///
/// Loops [getCategoryProductsFiltered] page by page (pageSize =
/// 10, stable $createdAt order) until a short page arrives or
/// [maxProducts] is reached. Capped at 100 products so one brand
/// tap cannot spend hundreds of Appwrite reads on the free tier.
/// Duplicates across pages are removed.
///
/// Offline / error fallback: the local Hive cache, filtered by
/// the same category + brand (case-insensitive).
Future<List<ProductModel>> getBrandCategoryProducts({
  required String categoryId,
  required String brand,
  int maxProducts = 100,
}) async {
  final cleanCategory = categoryId.trim();
  final cleanBrand = brand.trim();

  if (cleanCategory.isEmpty || cleanBrand.isEmpty) {
    return [];
  }

  // Local fallback, shared by the empty-remote and error paths.
  List<ProductModel> localFallback() {
    final lowerBrand = cleanBrand.toLowerCase();

    return _local
        .loadAllCachedProducts()
        .where(
          (p) =>
              p.categoryId == cleanCategory &&
              p.brand.trim().toLowerCase() == lowerBrand,
        )
        .take(maxProducts)
        .toList();
  }

  try {
    final all = <ProductModel>[];
    final seenIds = <String>{};
    var offset = 0;

    while (all.length < maxProducts) {
      final page = await getCategoryProductsFiltered(
        categoryId: cleanCategory,
        brand: cleanBrand,
        offset: offset,
      );

      if (page.isEmpty) break;

      var addedNew = false;

      for (final product in page) {
        if (seenIds.add(product.id)) {
          all.add(product);
          addedNew = true;
        }
      }

      // Short page = last page; a page that adds nothing new
      // means the server is repeating itself — stop either way.
      if (page.length < pageSize || !addedNew) break;

      offset += page.length;
    }

    if (all.isEmpty) {
      // Remote answered nothing (offline returns [] without
      // throwing) — fall back to the local cache.
      return localFallback();
    }

    return all.take(maxProducts).toList();
  } catch (e) {
    debugPrint('❌ getBrandCategoryProducts: $e');
    return localFallback();
  }
}

  // ============================================================
  // FEATURED PRODUCTS
  // ============================================================
  /// Loads featured products in pages instead of requesting
  /// a huge 100-document response.
  ///
  /// IMPORTANT:
  /// This keeps the existing behavior of returning all featured
  /// products up to maxFeaturedProducts.
  ///
  /// If you have 35 featured products:
  ///
  /// Request 1 -> 20
  /// Request 2 -> 15
  ///
  /// Total -> 35
  Future<List<ProductModel>> getAllFeaturedProducts() async {
    final allFeatured = <ProductModel>[];

    int offset = 0;

    while (allFeatured.length < maxFeaturedProducts) {
      try {
        final remaining =
            maxFeaturedProducts - allFeatured.length;

        final currentLimit = remaining < featuredPageSize
            ? remaining
            : featuredPageSize;

        final uri = _buildUri(
          queries: [
            jsonEncode({
              'method': 'equal',
              'attribute': 'isFeatured',
              'values': [true],
            }),
            jsonEncode({
              'method': 'limit',
              'values': [currentLimit],
            }),
            jsonEncode({
              'method': 'offset',
              'values': [offset],
            }),
          ],
        );

        debugPrint(
          '🌟 Fetching featured: offset=$offset limit=$currentLimit',
        );

        final response = await http.get(
          uri,
          headers: _headers,
        );

        if (response.statusCode != 200) {
          debugPrint(
            '❌ Featured HTTP ${response.statusCode}',
          );
          break;
        }

        final page = _parse(response);

        if (page.isEmpty) {
          break;
        }

        allFeatured.addAll(page);

        debugPrint(
          '✅ Featured loaded: ${allFeatured.length}',
        );

        if (page.length < currentLimit) {
          break;
        }

        offset += page.length;
      } catch (e) {
        debugPrint(
          '❌ Error fetching featured: $e',
        );
        break;
      }
    }

    debugPrint(
      '🌟 Total featured products: ${allFeatured.length}',
    );

    // FIX 35: featured list mein bhi in-stock pehle,
    // out-of-stock aakhir mein (kul max 10 hain, is liye
    // yahan sort poori list par hai).
    return sortInStockFirst(allFeatured);
  }

  // ============================================================
  // SEARCH
  // ============================================================
  /// Searches products cache-first, without ever downloading the
  /// entire 1,000-product catalog.
  ///
  /// Search start rule (muse branch): the Hive cache is searched
  /// from 2 letters; Appwrite is only queried at 3+ letters.
  /// 1-letter queries return nothing.
  ///
  /// Cache-first: if the local cache already has
  /// minCacheResultsForCacheOnly (5) matches, Appwrite is NOT
  /// queried at all — 0 reads for that search. On a cache miss
  /// the Appwrite results are merged into the cache, so the
  /// next time the same search is a cache hit.
  ///
  /// Search fields:
  /// - name
  /// - name_ur
  /// - brand
  /// - brand_ur
  /// - description
  /// - description_ur
  ///
  /// Each Appwrite field is limited to searchPageSize.
  ///
  /// Maximum raw Appwrite results:
  /// 20 x 4 = 80
  ///
  /// Maximum final unique results:
  /// maxSearchResults = 50
  ///
  /// IMPORTANT:
  /// Appwrite full-text search requires at least 3 characters.
  /// For shorter searches we only search the local cache.
  Future<List<ProductModel>> searchProducts(
    String query,
  ) async {
    final trimmed = query.trim();

    if (trimmed.isEmpty) {
      return [];
    }

    debugPrint(
      '🔍 Searching for: "$trimmed"',
    );

    // FIX (muse branch, search start rule): search starts at 2
    // letters. A 1-letter query searches nothing — no cache
    // search, no Appwrite call, 0 reads.
    if (trimmed.length < 2) {
      return [];
    }

    final unique = <String, ProductModel>{};

    // ==========================================================
    // STEP 1 - LOCAL CACHE (cache-first)
    // ==========================================================
    final lower = trimmed.toLowerCase();

    // FIX (muse branch): search the FULL Hive cache, not the
    // 10-item first-page fallback — otherwise products beyond
    // the first page are invisible to search and to the agent.
    // Brand is matched too, so "Dettol" finds products whose
    // brand is Dettol even when the name does not say so.
    final localResults = _local
        .loadAllCachedProducts()
        .where(
          (p) =>
              p.name.toLowerCase().contains(lower) ||
              p.nameUr.contains(trimmed) ||
              p.brand.toLowerCase().contains(lower) ||
              p.brandUr.contains(trimmed) ||
              p.description.toLowerCase().contains(lower) ||
              p.descriptionUr.contains(trimmed),
        )
        .toList();

    for (final product in localResults) {
      if (unique.length >= maxSearchResults) {
        break;
      }

      unique[product.id] = product;
    }

    debugPrint(
      '📦 Local search results: ${localResults.length}',
    );

    // FIX (muse branch, search Fix 3 — cache-first): if the
    // local cache already answers the query well, do NOT spend
    // Appwrite reads. The user sees results instantly and the
    // free tier is saved. Appwrite is only queried below on a
    // cache miss, so newly added products can still be found.
    if (unique.length >= minCacheResultsForCacheOnly) {
      debugPrint(
        '📦 Cache hit (${unique.length} results) — '
        'skipping Appwrite (0 reads).',
      );

      // FIX 35: in-stock pehle, out-of-stock aakhir mein.
      return sortInStockFirst(
        unique.values.take(maxSearchResults).toList(),
      );
    }

    // ==========================================================
    // STEP 2 - APPWRITE SEARCH
    // ==========================================================

    // Appwrite full-text search requires at least 3 characters.
    // Do NOT send short queries to Appwrite.
    if (trimmed.length < 3) {
      debugPrint(
        'ℹ️ Search "$trimmed" is shorter than 3 characters.',
      );

      // FIX 35: in-stock pehle, out-of-stock aakhir mein.
      return sortInStockFirst(
        unique.values.take(maxSearchResults).toList(),
      );
    }

    // SEARCH READS KAM: pehle sirf naam (name + name_ur) par
    // query — aksar wahin se mil jata hai aur reads aadhe
    // lagte hain. Description wali queries sirf tab, jab naam
    // se kuch bhi na mila ho (local cache pehle hi description
    // mein dhoond chuka hota hai, wo muft hai).
    final nameFields = <String>['name', 'name_ur'];
    final descriptionFields = <String>[
      'description',
      'description_ur',
    ];

    Future<void> searchFields(List<String> fields) async {
    for (final field in fields) {
      // Stop once we have enough results.
      if (unique.length >= maxSearchResults) {
        break;
      }

      try {
        final remaining =
            maxSearchResults - unique.length;

        final currentLimit = remaining < searchPageSize
            ? remaining
            : searchPageSize;

        final uri = _buildUri(
          queries: [
            jsonEncode({
              'method': 'search',
              'attribute': field,
              'values': [trimmed],
            }),
            jsonEncode({
              'method': 'limit',
              'values': [currentLimit],
            }),
          ],
        );

        debugPrint(
          '🌐 Appwrite search: field=$field limit=$currentLimit',
        );

        final response = await http.get(
          uri,
          headers: _headers,
        );

        if (response.statusCode == 200) {
          final results = _parse(response);

          debugPrint(
            '✅ $field search returned ${results.length}',
          );

          for (final product in results) {
            if (unique.length >= maxSearchResults) {
              break;
            }

            unique[product.id] = product;
          }
        } else {
          debugPrint(
            '❌ Search failed on $field: '
            '${response.statusCode}',
          );
        }
      } catch (e) {
        debugPrint(
          '⚠️ Search error on $field: $e',
        );
      }
    }
    }

    await searchFields(nameFields);
    if (unique.isEmpty) {
      await searchFields(descriptionFields);
    }

    // ==========================================================
    // IMPORTANT:
    // NO "_fetchAllProducts()" FALLBACK
    // ==========================================================
    // The old implementation downloaded the complete catalog
    // With 1,000 products that could cause 1,000 database reads
    // from one search.
    // We intentionally do NOT do that anymore.
    // FIX 35: in-stock pehle, out-of-stock aakhir mein.
    final results = sortInStockFirst(
      unique.values.take(maxSearchResults).toList(),
    );

    // FIX (muse branch, search Fix 3 — cache-first): merge the
    // Appwrite results into the Hive cache (capped at 500, see
    // LocalDbService.mergeSearchResults) so the next time the
    // same search is a cache hit and costs 0 reads. A cache
    // failure must never break the search results themselves.
    try {
      await _local.mergeSearchResults(results);
    } catch (e) {
      debugPrint('⚠️ Could not merge search results into cache: $e');
    }

    debugPrint(
      '✅ Final search results: ${results.length}',
    );

    return results;
  }

  // ============================================================
  // NEW: PAGINATED SORTING
  // ============================================================
  /// Server-side sorted page.
  ///
  /// NOTE (Fix 35): in methods mein in-stock-first sort NAHI
  /// lagayi — user ne yahan khud name/price sort chuni hoti
  /// hai, aur wohi order dikhna chahiye.
  ///
  /// This is the recommended method for your production app.
  ///
  /// Example:
  ///
  /// offset 0  -> first 10
  /// offset 10 -> next 10
  /// offset 20 -> next 10
  ///
  /// This prevents downloading all 1,000 products just because
  /// the user selected a sorting option.
  Future<List<ProductModel>> getSortedPage({
    required String orderAttr,
    required bool ascending,
    int offset = 0,
  }) async {
    if (offset < 0) {
      debugPrint(
        '⚠️ Invalid sort offset: $offset',
      );
      return [];
    }

    // Only allow known sortable fields.
    // This also prevents accidental invalid attributes being
    // sent to Appwrite.
    const allowedFields = <String>{
      'name',
      'price',
      '\$createdAt',
      '\$updatedAt',
    };

    if (!allowedFields.contains(orderAttr)) {
      debugPrint(
        '❌ Unsupported sort field: $orderAttr',
      );
      return [];
    }

    try {
      final queries = <String>[
        jsonEncode({
          'method': ascending
              ? 'orderAsc'
              : 'orderDesc',
          'attribute': orderAttr,
        }),
        jsonEncode({
          'method': 'limit',
          'values': [sortPageSize],
        }),
        jsonEncode({
          'method': 'offset',
          'values': [offset],
        }),
      ];

      final uri = _buildUri(
        queries: queries,
      );

      debugPrint(
        '🌐 Sorted page: '
        'field=$orderAttr '
        'ascending=$ascending '
        'offset=$offset '
        'limit=$sortPageSize',
      );

      final response = await http.get(
        uri,
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final page = _parse(response);

        // DISCOUNT (muse branch): Appwrite server sirf raw
        // `price` attribute se sort kar sakta hai — us ke paas
        // computed discounted price nahi hai. Is liye fetched
        // page (10 items) ko yahan effective price se dobara
        // sort karo, taaki user ko sahi sasti cheez pehle mile.
        // Discount 0 ho to order bilkul waisa hi rehta hai.
        // NOTE: page ke ANDAR order theek hota hai; do alag
        // pages ke beech discount farq ho to page boundary par
        // mamuli farq reh sakta hai — server-side computed
        // field ke baghair is se behtar mumkin nahi.
        if (orderAttr == 'price') {
          page.sort(
            (a, b) => ascending
                ? a.discountedPrice.compareTo(b.discountedPrice)
                : b.discountedPrice.compareTo(a.discountedPrice),
          );
        }

        debugPrint(
          '✅ Sorted page returned ${page.length} products',
        );

        return page;
      }

      debugPrint(
        '❌ Sorted page HTTP ${response.statusCode}',
      );

      return [];
    } catch (e) {
      debugPrint(
        '❌ getSortedPage error: $e',
      );

      return [];
    }
  }

  // ============================================================
  // COMPATIBILITY SORTING METHODS
  // ============================================================
  /// ------------------------------------------------------------
  /// IMPORTANT
  /// ------------------------------------------------------------
  ///
  /// These old methods are intentionally kept so your current
  /// controller does not break.
  ///
  /// They still fetch the complete sorted list.
  ///
  /// For the FREE-TIER optimized version, change your controller
  /// to use getSortedPage() instead.
  ///
  /// I am NOT deleting these methods because that could break
  /// your existing app.
  /// ------------------------------------------------------------

  Future<List<ProductModel>> getAllSorted({
    required String orderAttr,
    required bool ascending,
  }) async {
    final all = <ProductModel>[];

    int offset = 0;

    while (true) {
      final uri = _buildUri(
        queries: [
          jsonEncode({
            'method': ascending
                ? 'orderAsc'
                : 'orderDesc',
            'attribute': orderAttr,
          }),
          jsonEncode({
            'method': 'limit',
            'values': [100],
          }),
          jsonEncode({
            'method': 'offset',
            'values': [offset],
          }),
        ],
      );

      try {
        final response = await http.get(
          uri,
          headers: _headers,
        );

        final page = _parse(response);

        if (page.isEmpty) {
          break;
        }

        all.addAll(page);

        if (page.length < 100) {
          break;
        }

        offset += page.length;
      } catch (e) {
        debugPrint(
          '❌ getAllSorted error: $e',
        );
        break;
      }
    }

    debugPrint(
      '✅ getAllSorted('
      '${ascending ? 'asc' : 'desc'} '
      '$orderAttr'
      '): ${all.length} products',
    );

    // DISCOUNT (muse branch): poori list haath mein hai to
    // price sort ko effective (discounted) price se theek karo
    // (getSortedPage wali wajah — server raw price se sort
    // karta hai). Yahan poori list sort hoti hai, is liye
    // order bilkul theek hota hai.
    if (orderAttr == 'price') {
      all.sort(
        (a, b) => ascending
            ? a.discountedPrice.compareTo(b.discountedPrice)
            : b.discountedPrice.compareTo(a.discountedPrice),
      );
    }

    return all;
  }

  Future<List<ProductModel>> getAllByName() {
    return getAllSorted(
      orderAttr: 'name',
      ascending: true,
    );
  }

  Future<List<ProductModel>> getAllByPriceAsc() {
    return getAllSorted(
      orderAttr: 'price',
      ascending: true,
    );
  }

  Future<List<ProductModel>> getAllByPriceDesc() {
    return getAllSorted(
      orderAttr: 'price',
      ascending: false,
    );
  }

  // ============================================================
  // NEW PAGINATED SORT HELPERS
  // ============================================================
  Future<List<ProductModel>> getNamePage({
    int offset = 0,
  }) {
    return getSortedPage(
      orderAttr: 'name',
      ascending: true,
      offset: offset,
    );
  }

  Future<List<ProductModel>> getPriceAscPage({
    int offset = 0,
  }) {
    return getSortedPage(
      orderAttr: 'price',
      ascending: true,
      offset: offset,
    );
  }

  Future<List<ProductModel>> getPriceDescPage({
    int offset = 0,
  }) {
    return getSortedPage(
      orderAttr: 'price',
      ascending: false,
      offset: offset,
    );
  }

  // ============================================================
  // HTTP - NORMAL PRODUCT PAGE
  // ============================================================
  Future<List<ProductModel>> _fetchRemote({
    required int offset,
  }) async {
    final uri = _buildUri(
      queries: [
        jsonEncode({
          'method': 'orderAsc',
          'attribute': '\$createdAt',
        }),
        jsonEncode({
          'method': 'limit',
          'values': [pageSize],
        }),
        jsonEncode({
          'method': 'offset',
          'values': [offset],
        }),
      ],
    );

    debugPrint(
      '🌐 GET products offset=$offset limit=$pageSize',
    );

    final response = await http.get(
      uri,
      headers: _headers,
    );

    // FIX 35: is page (10) ke andar in-stock pehle,
    // out-of-stock aakhir mein.
    return sortInStockFirst(_parse(response));
  }

  // ============================================================
  // URI
  // ============================================================
  Uri _buildUri({
    required List<String> queries,
  }) {
    return Uri.parse(
      '${AppwriteService.endpoint}'
      '/databases/'
      '${AppwriteConstants.databaseId}'
      '/collections/'
      '${AppwriteConstants.productsCollectionId}'
      '/documents',
    ).replace(
      queryParameters: {
        'queries[]': queries,
      },
    );
  }

  // ============================================================
  // PARSE
  // ============================================================
  List<ProductModel> _parse(
    http.Response response,
  ) {
    if (response.statusCode != 200) {
      debugPrint(
        '❌ HTTP ${response.statusCode}',
      );

      if (response.body.isNotEmpty) {
        debugPrint(
          '❌ Response: ${response.body}',
        );
      }

      return [];
    }

    try {
      final decoded =
          jsonDecode(response.body) as Map<String, dynamic>;

      final documents =
          decoded['documents'] as List? ?? [];

      debugPrint(
        '✅ Parsed ${documents.length} products',
      );

      return documents
          .whereType<Map<String, dynamic>>()
          .map(
            (document) {
              final id =
                  document['\$id']?.toString();

              if (id == null || id.isEmpty) {
                return null;
              }

              try {
                return ProductModel.fromMap(
                  document,
                  id,
                );
              } catch (e) {
                debugPrint(
                  '⚠️ Product parse error for $id: $e',
                );
                return null;
              }
            },
          )
          .whereType<ProductModel>()
          .toList();
    } catch (e) {
      debugPrint(
        '❌ JSON parse error: $e',
      );

      return [];
    }
  }
}