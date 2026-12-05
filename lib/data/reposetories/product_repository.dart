// // // lib/data/repositories/product_repository.dart
// // import 'dart:convert';
// // import 'package:http/http.dart' as http;
// // import 'package:grocery_app/core/constants/appwrite_constants.dart';
// // import 'package:grocery_app/core/services/appwrite_service.dart';
// // import 'package:grocery_app/data/models/product_model.dart';

// // class ProductRepository {
// //   // Base headers reused everywhere
// //   Map<String, String> get _headers => {
// //     'X-Appwrite-Project': AppwriteService.projectId,
// //     'Content-Type': 'application/json',
// //   };

// //   // All products
// //   Future<List<ProductModel>> getProducts() async {
// //     final uri = Uri.parse(
// //       '${AppwriteService.endpoint}'
// //       '/databases/${AppwriteConstants.databaseId}'
// //       '/collections/${AppwriteConstants.productsCollectionId}'
// //       '/documents',
// //     );
// //     final response = await http.get(uri, headers: _headers);
// //     return _parseProducts(response);
// //   }

// //   // Products filtered by category ID
// //   Future<List<ProductModel>> getProductsByCategory(String categoryId) async {
// //     // Appwrite query: equal("category", categoryId)
// //     final query = Uri.encodeComponent('equal("category", ["$categoryId"])');
// //     final uri = Uri.parse(
// //       '${AppwriteService.endpoint}'
// //       '/databases/${AppwriteConstants.databaseId}'
// //       '/collections/${AppwriteConstants.productsCollectionId}'
// //       '/documents?queries[]=$query',
// //     );
// //     final response = await http.get(uri, headers: _headers);
// //     return _parseProducts(response);
// //   }

// //   // Featured products only
// //   Future<List<ProductModel>> getFeaturedProducts() async {
// //     final query = Uri.encodeComponent('equal("isFeatured", [true])');
// //     final uri = Uri.parse(
// //       '${AppwriteService.endpoint}'
// //       '/databases/${AppwriteConstants.databaseId}'
// //       '/collections/${AppwriteConstants.productsCollectionId}'
// //       '/documents?queries[]=$query',
// //     );
// //     final response = await http.get(uri, headers: _headers);
// //     return _parseProducts(response);
// //   }

// //   List<ProductModel> _parseProducts(http.Response response) {
// //     if (response.statusCode == 200) {
// //       final json = jsonDecode(response.body) as Map<String, dynamic>;
// //       final docs = json['documents'] as List<dynamic>;
// //       return docs.map((doc) {
// //         return ProductModel.fromMap(
// //           doc as Map<String, dynamic>,
// //           doc['\$id'] as String,
// //         );
// //       }).toList();
// //     }
// //     print('Error ${response.statusCode}: ${response.body}');
// //     return [];
// //   }
// // }


// // lib/data/repositories/product_repository.dart
// // import 'dart:convert';
// // import 'package:http/http.dart' as http;
// // import 'package:grocery_app/core/constants/appwrite_constants.dart';
// // import 'package:grocery_app/core/services/appwrite_service.dart';
// // import 'package:grocery_app/core/services/local_db_service.dart';
// // import 'package:grocery_app/data/models/product_model.dart';

// // class ProductRepository {
// //   final LocalDbService _local;
// //   static const int pageSize = 10;

// //   ProductRepository(this._local);

// //   Map<String, String> get _headers => {
// //     'X-Appwrite-Project': AppwriteService.projectId,
// //     'Content-Type': 'application/json',
// //   };

// //   // ── FIRST PAGE ────────────────────────────────────────
// //   Future<List<ProductModel>> getFirstPage() async {
// //     final cached = _local.loadProducts();

// //     if (cached.isNotEmpty) {
// //       print('📦 Showing ${cached.length} cached products instantly');
// //       // Always sync in background to catch new products
// //       _syncInBackground();
// //       return cached;
// //     }

// //     // No cache — wait for remote
// //     print('🌐 No cache — fetching from Appwrite');
// //     return _fetchAndSync(offset: 0);
// //   }
// //   List<ProductModel> loadFromLocal() => _local.loadProducts();
  

// //   // ── BACKGROUND SYNC ───────────────────────────────────
// //   Future<void> _syncInBackground() async {
// //     try {
// //       print('🔄 Background sync...');
// //       // Fetch ALL products to compare — not just page 1
// //       final remote = await _fetchAllProducts();
// //       if (remote.isNotEmpty) {
// //         final hasChanges = await _local.syncAllProducts(remote);
// //         if (hasChanges) {
// //           print('🆕 New products found — ${remote.length} total');
// //         } else {
// //           print('✅ No changes found');
// //         }
// //       }
// //     } catch (e) {
// //       print('⚠️ Background sync failed: $e');
// //     }
// //   }

// //   // Fetch all products by looping pages
// //   Future<List<ProductModel>> _fetchAllProducts() async {
// //     final all = <ProductModel>[];
// //     int offset = 0;

// //     while (true) {
// //       final page = await _fetchRemote(offset: offset);
// //       if (page.isEmpty) break;
// //       all.addAll(page);
// //       if (page.length < pageSize) break; // last page
// //       offset += page.length;
// //     }

// //     return all;
// //   }

// //   // ── NEXT PAGES ────────────────────────────────────────
// //   Future<List<ProductModel>> getNextPage(int offset) async {
// //     try {
// //       final remote = await _fetchRemote(offset: offset);
// //       if (remote.isNotEmpty) {
// //         await _local.appendProducts(remote);
// //       }
// //       return remote;
// //     } catch (e) {
// //       print('❌ getNextPage error: $e');
// //       return [];
// //     }
// //   }

// //   // ── CATEGORY FILTER ───────────────────────────────────
// //   Future<List<ProductModel>> getByCategory(String categoryId) async {
// //     // Client-side from Hive first
// //     final local = _local.loadProducts()
// //         .where((p) => p.categoryId == categoryId)
// //         .toList();

// //     try {
// //       final uri = _buildUri(queries: [
// //         jsonEncode({'method': 'equal', 'attribute': 'category', 'values': [categoryId]}),
// //         jsonEncode({'method': 'limit', 'values': [100]}),
// //       ]);
// //       final response = await http.get(uri, headers: _headers);
// //       final remote   = _parse(response);
// //       if (remote.isNotEmpty) return remote;
// //     } catch (_) {}

// //     return local;
// //   }

// //   // ── INTERNAL ──────────────────────────────────────────
// //   Future<List<ProductModel>> _fetchAndSync({required int offset}) async {
// //     try {
// //       final remote = await _fetchRemote(offset: offset);
// //       if (remote.isNotEmpty) {
// //         await _local.syncAllProducts(remote);
// //         print('💾 Saved ${remote.length} products to Hive');
// //       }
// //       return _local.loadProducts();
// //     } catch (e) {
// //       print('❌ _fetchAndSync error: $e');
// //       return _local.loadProducts();
// //     }
// //   }

// //   Future<List<ProductModel>> _fetchRemote({required int offset}) async {
// //     // ✅ Correct Appwrite 1.6+ query format
// //     final uri = _buildUri(queries: [
// //       jsonEncode({'method': 'limit',  'values': [pageSize]}),
// //       jsonEncode({'method': 'offset', 'values': [offset]}),
// //     ]);

// //     print('🌐 GET $uri');
// //     final response = await http.get(uri, headers: _headers);
// //     return _parse(response);
// //   }

// //   // ✅ Correct URI builder — no manual string concatenation
// //   Uri _buildUri({required List<String> queries}) {
// //     return Uri.parse(
// //       '${AppwriteService.endpoint}'
// //       '/databases/${AppwriteConstants.databaseId}'
// //       '/collections/${AppwriteConstants.productsCollectionId}'
// //       '/documents',
// //     ).replace(queryParameters: {'queries[]': queries});
// //   }

// //   List<ProductModel> _parse(http.Response response) {
// //     print('📡 Status: ${response.statusCode}');
// //     if (response.statusCode == 200) {
// //       final json = jsonDecode(response.body) as Map<String, dynamic>;
// //       final docs = json['documents'] as List<dynamic>;
// //       print('✅ Parsed ${docs.length} products');
// //       return docs.map((d) => ProductModel.fromMap(
// //         d as Map<String, dynamic>,
// //         d['\$id'] as String,
// //       )).toList();
// //     }
// //     print('❌ Error ${response.statusCode}: ${response.body}');
// //     return [];
// //   }
// // }



// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import 'package:grocery_app/core/constants/appwrite_constants.dart';
// import 'package:grocery_app/core/services/appwrite_service.dart';
// import 'package:grocery_app/core/services/local_db_service.dart';
// import 'package:grocery_app/data/models/product_model.dart';

// class ProductRepository {
//   final LocalDbService _local;
//   static const int pageSize = 10;

  

//   ProductRepository(this._local);



//   Map<String, String> get _headers => {
//     'X-Appwrite-Project': AppwriteService.projectId,
//     'Content-Type': 'application/json',
//   };

//   // ── LOCAL ACCESS ──────────────────────────────────────
//   List<ProductModel> loadFromLocal() => _local.loadProducts();

//   // ── FIRST PAGE ────────────────────────────────────────
//   // Returns local instantly, syncs remote in background
//   Future<List<ProductModel>> getFirstPage() async {
//     final cached = _local.loadProducts();

//     if (cached.isNotEmpty) {
//       print('📦 Returning ${cached.length} cached products');
//       _syncAllInBackground(); // fire and forget
//       return cached;
//     }

//     // No cache — must wait for remote
//     print('🌐 No cache — fetching from Appwrite');
//     return _fetchAndSave(offset: 0);
//   }

//   // ── BACKGROUND SYNC ───────────────────────────────────
//   // Fetches ALL remote products and updates Hive if anything changed
//   Future<void> _syncAllInBackground() async {
//     try {
//       print('🔄 Background sync started');
//       final all = await _fetchAll();
//       if (all.isNotEmpty) {
//         final changed = await _local.syncAllProducts(all);
//         print(changed ? '🆕 Sync: changes saved' : '✅ Sync: no changes');
//       }
//     } catch (e) {
//       print('⚠️ Background sync error: $e');
//     }
//   }

//   // Fetches every page until exhausted
//   Future<List<ProductModel>> _fetchAll() async {
//     final all    = <ProductModel>[];
//     int   offset = 0;

//     while (true) {
//       final page = await _fetchRemote(offset: offset);
//       if (page.isEmpty) break;
//       all.addAll(page);
//       if (page.length < pageSize) break;
//       offset += page.length;
//     }

//     print('🌐 fetchAll: ${all.length} total products');
//     return all;
//   }

//   // ── PAGINATION ────────────────────────────────────────
//   Future<List<ProductModel>> getNextPage(int offset) async {
//     try {
//       final remote = await _fetchRemote(offset: offset);
//       if (remote.isNotEmpty) {
//         await _local.appendProducts(remote);
//         print('➕ Page loaded: ${remote.length} products at offset $offset');
//       }
//       return remote;
//     } catch (e) {
//       print('❌ getNextPage error: $e');
//       return [];
//     }
//   }

//   // ── CATEGORY FILTER ───────────────────────────────────
//   Future<List<ProductModel>> getByCategory(String categoryId) async {
//     // Local first
//     final local = _local.loadProducts()
//         .where((p) => p.categoryId == categoryId)
//         .toList();

//     try {
//       final uri = _buildUri(queries: [
//         jsonEncode({'method': 'equal', 'attribute': 'category', 'values': [categoryId]}),
//         jsonEncode({'method': 'limit',  'values': [100]}),
//       ]);
//       final response = await http.get(uri, headers: _headers);
//       final remote   = _parse(response);
//       if (remote.isNotEmpty) return remote;
//     } catch (_) {}

//     return local;
//   }

//   // ── INTERNAL ──────────────────────────────────────────
//   Future<List<ProductModel>> _fetchAndSave({required int offset}) async {
//     try {
//       final remote = await _fetchRemote(offset: offset);
//       if (remote.isNotEmpty) {
//         await _local.syncAllProducts(remote);
//       }
//       return _local.loadProducts();
//     } catch (e) {
//       print('❌ _fetchAndSave error: $e');
//       return _local.loadProducts();
//     }
//   }

//   Future<List<ProductModel>> _fetchRemote({required int offset}) async {
//     final uri = _buildUri(queries: [
//       jsonEncode({'method': 'limit',  'values': [pageSize]}),
//       jsonEncode({'method': 'offset', 'values': [offset]}),
//     ]);

//     print('🌐 GET offset=$offset');
//     final response = await http.get(uri, headers: _headers);
//     return _parse(response);
//   }

//   Uri _buildUri({required List<String> queries}) {
//     return Uri.parse(
//       '${AppwriteService.endpoint}'
//       '/databases/${AppwriteConstants.databaseId}'
//       '/collections/${AppwriteConstants.productsCollectionId}'
//       '/documents',
//     ).replace(queryParameters: {'queries[]': queries});
//   }

//   List<ProductModel> _parse(http.Response response) {
//     if (response.statusCode == 200) {
//       final json = jsonDecode(response.body) as Map<String, dynamic>;
//       final docs = json['documents'] as List<dynamic>;
//       print('✅ Parsed ${docs.length} products');
//       return docs.map((d) => ProductModel.fromMap(
//         d as Map<String, dynamic>,
//         d['\$id'] as String,
//       )).toList();
//     }
//     print('❌ Error ${response.statusCode}: ${response.body}');
//     return [];
//   }
// }












// import 'dart:convert';
// import 'package:flutter/foundation.dart';
// import 'package:http/http.dart' as http;
// import 'package:grocery_app/core/constants/appwrite_constants.dart';
// import 'package:grocery_app/core/services/appwrite_service.dart';
// import 'package:grocery_app/core/services/local_db_service.dart';
// import 'package:grocery_app/data/models/product_model.dart';

// class ProductRepository {
//   final LocalDbService _local;
//   static const int pageSize = 10;

//   ProductRepository(this._local);

//   Map<String, String> get _headers => {
//     'X-Appwrite-Project': AppwriteService.projectId,
//     'Content-Type': 'application/json',
//   };

//   // ── LOCAL ─────────────────────────────────────────────
//   List<ProductModel> loadFromLocal() => _local.loadProducts();
//   int get localCount                 => _local.productCount;

//   // ── FIRST PAGE ────────────────────────────────────────
//   // Online: fetch remote first page, cache it, return it
//   // Offline: return cache
//   Future<List<ProductModel>> getFirstPage() async {
//     try {
//       final remote = await _fetchRemote(offset: 0);
//       if (remote.isNotEmpty) await _local.syncProducts(remote);
//       return remote;
//     } catch (_) {
//       // Offline fallback
//       return _local.loadProducts();
//     }
//   }

//   // ── NEXT PAGE ─────────────────────────────────────────
//  // product_repository.dart
// Future<List<ProductModel>> getPage(int offset) async {
//   try {
//     final page = await _fetchRemote(offset: offset);
//     if (page.isNotEmpty) {
//       await _local.syncProducts(page);   // ✅ persist every page you load
//     }
//     return page;
//   } catch (e) {
//     print('❌ getPage($offset): $e');
//     return [];
//   }
// }

//   // ── CATEGORY ──────────────────────────────────────────
//   Future<List<ProductModel>> getByCategory(String categoryId) async {
//     try {
//       final uri = _buildUri(queries: [
//         jsonEncode({'method': 'equal', 'attribute': 'categoryId',
//                     'values': [categoryId]}),
//         jsonEncode({'method': 'limit', 'values': [pageSize]}),
//       ]);
//       final remote = _parse(await http.get(uri, headers: _headers));
//       if (remote.isNotEmpty) return remote;
//     } catch (_) {}

//     // Offline fallback — filter from cache
//     return _local.loadProducts()
//         .where((p) => p.categoryId == categoryId)
//         .toList();
//   }

//   // ── HTTP ──────────────────────────────────────────────
//   Future<List<ProductModel>> _fetchRemote({required int offset}) async {
//     final uri = _buildUri(queries: [
//       jsonEncode({'method': 'limit',  'values': [pageSize]}),
//       jsonEncode({'method': 'offset', 'values': [offset]}),
//     ]);
//     print('🌐 GET offset=$offset');
//     return _parse(await http.get(uri, headers: _headers));
//   }

//   Uri _buildUri({required List<String> queries}) =>
//       Uri.parse(
//         '${AppwriteService.endpoint}'
//         '/databases/${AppwriteConstants.databaseId}'
//         '/collections/${AppwriteConstants.productsCollectionId}'
//         '/documents',
//       ).replace(queryParameters: {'queries[]': queries});

//   List<ProductModel> _parse(http.Response res) {
//     if (res.statusCode != 200) {
//       print('❌ HTTP ${res.statusCode}');
//       return [];
//     }
//     final docs = (jsonDecode(res.body)
//         as Map<String, dynamic>)['documents'] as List;
//     print('✅ Parsed ${docs.length} products');
//     return docs
//         .map((d) => ProductModel.fromMap(
//               d as Map<String, dynamic>, d['\$id'] as String))
//         .toList();
//   }

//   // lib/data/repositories/product_repository.dart
// // Add this method:

// // Future<List<ProductModel>> searchProducts(String query) async {
// //   try {
// //     // Appwrite supports search with 'search' query method
// //     final uri = _buildUri(queries: [
// //       jsonEncode({'method': 'search', 'attribute': 'name', 'values': [query]}),
// //       jsonEncode({'method': 'limit', 'values': [100]}),
// //     ]);

// //     print('🔍 Searching Appwrite for: $query');
// //     final response = await http.get(uri, headers: _headers);
// //     final results  = _parse(response);
// //     print('✅ Search found ${results.length} results');
// //     return results;
// //   } catch (e) {
// //     print('❌ Search error: $e — falling back to local');
// //     // Offline fallback — search Hive cache
// //     return _local.loadProducts()
// //         .where((p) =>
// //             p.name.toLowerCase().contains(query.toLowerCase()) ||
// //             p.description.toLowerCase().contains(query.toLowerCase()))
// //         .toList();
// //   }
// // }


// // lib/data/repositories/product_repository.dart

// // ── SEARCH — multi-field, wildcard prefix match ───────
// // Future<List<ProductModel>> searchProducts(
// //   String query, {
// //   bool isUrdu = false,
// // }) async {
// //   final trimmed = query.trim();
// //   if (trimmed.isEmpty) return [];

// //   final searchTerm = trimmed.endsWith('*') ? trimmed : '$trimmed*';

// //   final fields = isUrdu
// //       ? ['name_ur', 'description_ur']
// //       : ['name', 'description'];

// //   final results = <ProductModel>[];

// //   for (final field in fields) {
// //     try {
// //       final uri = _buildUri(queries: [
// //         jsonEncode({
// //           'method': 'search',
// //           'attribute': field,
// //           'values': [searchTerm],
// //         }),
// //         jsonEncode({'method': 'limit', 'values': [50]}),
// //       ]);

// //       // 👇 ADD THIS LINE — shows exactly what URL/query is being sent
// //       print('🌐 SEARCH REQUEST → field=$field term=$searchTerm uri=$uri');

// //       final response = await http.get(uri, headers: _headers);

// //       // 👇 ADD THIS LINE — shows status code + full response every time
// //       print('📥 SEARCH RESPONSE → field=$field status=${response.statusCode} body=${response.body}');

// //       if (response.statusCode != 200) {
// //         print('❌ Search failed on $field: ${response.statusCode} ${response.body}');
// //         continue;
// //       }

// //       results.addAll(_parse(response));
// //     } catch (e) {
// //       // 👇 ADD THIS LINE — catches network errors, timeouts, etc.
// //       print('⚠️ Search EXCEPTION on $field: $e');
// //     }
// //   }

// //   final unique = <String, ProductModel>{};
// //   for (final p in results) {
// //     unique[p.id] = p;
// //   }

// //   print('✅ Total unique online results: ${unique.length}'); // 👈 ADD THIS TOO

// //   if (unique.isNotEmpty) return unique.values.toList();

// //   print('🔄 Falling back to local cache search'); // 👈 ADD THIS TOO

// //   final lower = trimmed.toLowerCase();
// //   return _local.loadProducts().where((p) {
// //     return isUrdu
// //         ? (p.nameUr.toLowerCase().contains(lower) ||
// //            p.descriptionUr.toLowerCase().contains(lower))
// //         : (p.name.toLowerCase().contains(lower) ||
// //            p.description.toLowerCase().contains(lower));
// //   }).toList();
// // }







// Future<List<ProductModel>> searchProducts(
//   String query, {
//   bool isUrdu = false,
// }) async {
//   final trimmed = query.trim();
//   if (trimmed.isEmpty) return [];

//   final searchTerm = trimmed.endsWith('*') ? trimmed : '$trimmed*';

//   final fields = isUrdu
//       ? ['name_ur', 'description_ur']
//       : ['name', 'description'];

//   final results = <ProductModel>[];

//   for (final field in fields) {
//     try {
//       final uri = _buildUri(queries: [
//         jsonEncode({
//           'method': 'search',
//           'attribute': field,
//           'values': [searchTerm],
//         }),
//         jsonEncode({'method': 'limit', 'values': [50]}),
//       ]);

//       debugPrint('🌐 SEARCH REQUEST → field=$field term=$searchTerm uri=$uri');

//       final response = await http.get(uri, headers: _headers);

//       debugPrint('📥 SEARCH RESPONSE → field=$field status=${response.statusCode} body=${response.body}');

//       if (response.statusCode != 200) {
//         debugPrint('❌ Search failed on $field: ${response.statusCode} ${response.body}');
//         continue;
//       }

//       results.addAll(_parse(response));
//     } catch (e) {
//       debugPrint('⚠️ Search EXCEPTION on $field: $e');
//     }
//   }

//   final unique = <String, ProductModel>{};
//   for (final p in results) {
//     unique[p.id] = p;
//   }

//   debugPrint('✅ Total unique online results: ${unique.length}');

//   if (unique.isNotEmpty) return unique.values.toList();

//   debugPrint('🔄 Falling back to local cache search');

//   final lower = trimmed.toLowerCase();
//   return _local.loadProducts().where((p) {
//     return isUrdu
//         ? (p.nameUr.toLowerCase().contains(lower) ||
//            p.descriptionUr.toLowerCase().contains(lower))
//         : (p.name.toLowerCase().contains(lower) ||
//            p.description.toLowerCase().contains(lower));
//   }).toList();
// }
// // ── FETCH ALL WITH SERVER-SIDE SORT ──────────────────
// // Loops all pages until exhausted — returns every product sorted
// Future<List<ProductModel>> getAllSorted({
//   required String orderAttr,   // 'price' or 'name'
//   required bool   ascending,
// }) async {
//   final all    = <ProductModel>[];
//   int   offset = 0;

//   while (true) {
//     final uri = _buildUri(queries: [
//       jsonEncode({
//         'method':    ascending ? 'orderAsc' : 'orderDesc',
//         'attribute': orderAttr,
//       }),
//       jsonEncode({'method': 'limit',  'values': [100]}),
//       jsonEncode({'method': 'offset', 'values': [offset]}),
//     ]);

//     final response = await http.get(uri, headers: _headers);
//     final page     = _parse(response);

//     if (page.isEmpty) break;
//     all.addAll(page);
//     if (page.length < 100) break;
//     offset += page.length;
//   }

//   print('✅ getAllSorted(${ascending ? 'asc' : 'desc'} $orderAttr): ${all.length} products');
//   return all;
// }

// // ── FETCH ALL BY NAME A-Z ─────────────────────────────
// Future<List<ProductModel>> getAllByName() =>
//     getAllSorted(orderAttr: 'name', ascending: true);

// // ── FETCH ALL BY PRICE ASC ────────────────────────────
// Future<List<ProductModel>> getAllByPriceAsc() =>
//     getAllSorted(orderAttr: 'price', ascending: true);

// // ── FETCH ALL BY PRICE DESC ───────────────────────────
// Future<List<ProductModel>> getAllByPriceDesc() =>
//     getAllSorted(orderAttr: 'price', ascending: false);


// }















// import 'dart:convert';
// import 'package:flutter/foundation.dart';
// import 'package:http/http.dart' as http;
// import 'package:grocery_app/core/constants/appwrite_constants.dart';
// import 'package:grocery_app/core/services/appwrite_service.dart';
// import 'package:grocery_app/core/services/local_db_service.dart';
// import 'package:grocery_app/data/models/product_model.dart';

// class ProductRepository {
//   final LocalDbService _local;
//   static const int pageSize = 10;

//   ProductRepository(this._local);

//   Map<String, String> get _headers => {
//     'X-Appwrite-Project': AppwriteService.projectId,
//     'Content-Type': 'application/json',
//   };

//   // ── LOCAL ─────────────────────────────────────────────
//   List<ProductModel> loadFromLocal() => _local.loadProducts();
//   int get localCount => _local.productCount;

//   // ── FIRST PAGE ────────────────────────────────────────
//   Future<List<ProductModel>> getFirstPage() async {
//     try {
//       final remote = await _fetchRemote(offset: 0);
//       if (remote.isNotEmpty) await _local.syncProducts(remote);
//       return remote;
//     } catch (_) {
//       return _local.loadProducts();
//     }
//   }

//   // ── NEXT PAGE ─────────────────────────────────────────
//   Future<List<ProductModel>> getPage(int offset) async {
//     try {
//       final page = await _fetchRemote(offset: offset);
//       if (page.isNotEmpty) {
//         await _local.syncProducts(page);
//       }
//       return page;
//     } catch (e) {
//       print('❌ getPage($offset): $e');
//       return [];
//     }
//   }

//   // ── CATEGORY ──────────────────────────────────────────
//   Future<List<ProductModel>> getByCategory(String categoryId) async {
//     try {
//       final uri = _buildUri(queries: [
//         jsonEncode({'method': 'equal', 'attribute': 'categoryId',
//                     'values': [categoryId]}),
//         jsonEncode({'method': 'limit', 'values': [pageSize]}),
//       ]);
//       final remote = _parse(await http.get(uri, headers: _headers));
//       if (remote.isNotEmpty) return remote;
//     } catch (_) {}

//     return _local.loadProducts()
//         .where((p) => p.categoryId == categoryId)
//         .toList();
//   }

//   // ── SEARCH WITH URDU SUPPORT ──────────────────────────
//   // Future<List<ProductModel>> searchProducts(
//   //   String query, {
//   //   bool isUrdu = false,
//   // }) async {
//   //   final trimmed = query.trim();
//   //   if (trimmed.isEmpty) return [];

//   //   // Normalize the search term for better matching
//   //   final searchTerm = _normalizeSearchTerm(trimmed, isUrdu);
//   //   debugPrint('🔍 Search term: "$searchTerm" (Urdu: $isUrdu)');

//   //   final results = <ProductModel>[];
    
//   //   try {
//   //     if (isUrdu) {
//   //       // ── URDU SEARCH ──
//   //       // Search in Urdu fields with multiple variations
//   //       results.addAll(await _searchUrdu(searchTerm));
//   //     } else {
//   //       // ── ENGLISH SEARCH ──
//   //       results.addAll(await _searchEnglish(searchTerm));
//   //     }

//   //     // Remove duplicates
//   //     final unique = <String, ProductModel>{};
//   //     for (final p in results) {
//   //       unique[p.id] = p;
//   //     }

//   //     if (unique.isNotEmpty) {
//   //       debugPrint('✅ Total unique results: ${unique.length}');
//   //       return unique.values.toList();
//   //     }

//   //     // Fallback: Search all products locally
//   //     debugPrint('🔄 No online results, searching locally...');
//   //     return _searchLocal(trimmed, isUrdu);
      
//   //   } catch (e) {
//   //     debugPrint('❌ Search error: $e');
//   //     return _searchLocal(trimmed, isUrdu);
//   //   }
//   // }


//   // ── SEARCH — local (instant, script-agnostic) + remote (broad reach) ──
// Future<List<ProductModel>> searchProducts(String query) async {
//   final trimmed = query.trim();
//   if (trimmed.isEmpty) return [];

//   final unique = <String, ProductModel>{};

//   // 1) LOCAL FIRST — plain Dart .contains() works identically for
//   // English AND Urdu since it's raw string matching, not dependent
//   // on any database fulltext tokenizer. This guarantees Urdu search
//   // works for anything already cached, regardless of what Appwrite's
//   // fulltext index does with Urdu script.
//   final lower = trimmed.toLowerCase();
//   for (final p in _local.loadProducts()) {
//     final matches = p.name.toLowerCase().contains(lower) ||
//         p.nameUr.contains(trimmed) ||
//         p.description.toLowerCase().contains(lower) ||
//         p.descriptionUr.contains(trimmed);
//     if (matches) unique[p.id] = p;
//   }

//   // 2) REMOTE — extend coverage to products not yet cached locally.
//   // Appended '*' enables prefix matching so partial typing works.
//   final searchTerm = trimmed.endsWith('*') ? trimmed : '$trimmed*';

//   for (final field in ['name', 'name_ur', 'description', 'description_ur']) {
//     try {
//       final uri = _buildUri(queries: [
//         jsonEncode({'method': 'search', 'attribute': field, 'values': [searchTerm]}),
//         jsonEncode({'method': 'limit', 'values': [50]}),
//       ]);
//       final response = await http.get(uri, headers: _headers);

//       if (response.statusCode == 200) {
//         for (final p in _parse(response)) {
//           unique[p.id] = p;
//         }
//       } else {
//         debugPrint('❌ search failed field=$field status=${response.statusCode} body=${response.body}');
//       }
//     } catch (e) {
//       debugPrint('⚠️ search error field=$field: $e');
//     }
//   }

//   return unique.values.toList();
// }

//   // ── URDU SEARCH IMPLEMENTATION ────────────────────────
//   Future<List<ProductModel>> _searchUrdu(String searchTerm) async {
//     final results = <ProductModel>[];
//     final fields = ['name_ur', 'description_ur'];

//     for (final field in fields) {
//       try {
//         // Try 1: Direct search in Urdu field
//         final uri = _buildUri(queries: [
//           jsonEncode({
//             'method': 'search',
//             'attribute': field,
//             'values': [searchTerm],
//           }),
//           jsonEncode({'method': 'limit', 'values': [100]}),
//         ]);

//         debugPrint('🌐 Urdu search field=$field term=$searchTerm');
//         final response = await http.get(uri, headers: _headers);

//         if (response.statusCode == 200) {
//           final data = jsonDecode(response.body);
//           final documents = data['documents'] as List;
          
//           for (final doc in documents) {
//             final product = ProductModel.fromMap(
//               doc as Map<String, dynamic>, 
//               doc['\$id'] as String
//             );
            
//             // Check if any Urdu field matches (case-insensitive)
//             if (_urduMatches(product, searchTerm)) {
//               results.add(product);
//             }
//           }
          
//           debugPrint('✅ Urdu field $field found ${documents.length} documents, ${results.length} matching');
          
//           if (results.length >= 20) break;
//         }
//       } catch (e) {
//         debugPrint('⚠️ Urdu search error on $field: $e');
//       }
//     }

//     // If no results, try fetching all products and filtering
//     if (results.isEmpty) {
//       debugPrint('🔄 No Urdu results, fetching all products for filtering...');
//       try {
//         final allProducts = await _fetchAllProducts();
//         for (final product in allProducts) {
//           if (_urduMatches(product, searchTerm)) {
//             results.add(product);
//           }
//         }
//         debugPrint('✅ Found ${results.length} Urdu matches from ${allProducts.length} products');
//       } catch (e) {
//         debugPrint('❌ Failed to fetch all products: $e');
//       }
//     }

//     return results;
//   }

//   // ── ENGLISH SEARCH IMPLEMENTATION ─────────────────────
//   Future<List<ProductModel>> _searchEnglish(String searchTerm) async {
//     final results = <ProductModel>[];
//     final fields = ['name', 'description'];

//     for (final field in fields) {
//       try {
//         final uri = _buildUri(queries: [
//           jsonEncode({
//             'method': 'search',
//             'attribute': field,
//             'values': [searchTerm],
//           }),
//           jsonEncode({'method': 'limit', 'values': [100]}),
//         ]);

//         debugPrint('🌐 English search field=$field term=$searchTerm');
//         final response = await http.get(uri, headers: _headers);

//         if (response.statusCode == 200) {
//           final data = jsonDecode(response.body);
//           final documents = data['documents'] as List;
          
//           for (final doc in documents) {
//             final product = ProductModel.fromMap(
//               doc as Map<String, dynamic>, 
//               doc['\$id'] as String
//             );
            
//             // Check if any English field matches (case-insensitive)
//             if (_englishMatches(product, searchTerm)) {
//               results.add(product);
//             }
//           }
          
//           debugPrint('✅ English field $field found ${documents.length} documents, ${results.length} matching');
          
//           if (results.length >= 20) break;
//         }
//       } catch (e) {
//         debugPrint('⚠️ English search error on $field: $e');
//       }
//     }

//     // If no results, try fetching all products and filtering
//     if (results.isEmpty) {
//       debugPrint('🔄 No English results, fetching all products for filtering...');
//       try {
//         final allProducts = await _fetchAllProducts();
//         for (final product in allProducts) {
//           if (_englishMatches(product, searchTerm)) {
//             results.add(product);
//           }
//         }
//         debugPrint('✅ Found ${results.length} English matches from ${allProducts.length} products');
//       } catch (e) {
//         debugPrint('❌ Failed to fetch all products: $e');
//       }
//     }

//     return results;
//   }

//   // ── URDU MATCHING HELPERS ─────────────────────────────
//   bool _urduMatches(ProductModel product, String searchTerm) {
//     final nameUr = product.nameUr.toLowerCase();
//     final descUr = product.descriptionUr.toLowerCase();
//     final term = searchTerm.toLowerCase();

//     // Direct match
//     if (nameUr.contains(term) || descUr.contains(term)) {
//       return true;
//     }

//     // Remove Arabic diacritics for better matching
//     final normalizedName = _removeDiacritics(nameUr);
//     final normalizedDesc = _removeDiacritics(descUr);
//     final normalizedTerm = _removeDiacritics(term);

//     return normalizedName.contains(normalizedTerm) || 
//            normalizedDesc.contains(normalizedTerm);
//   }

//   // ── ENGLISH MATCHING HELPERS ──────────────────────────
//   bool _englishMatches(ProductModel product, String searchTerm) {
//     final name = product.name.toLowerCase();
//     final desc = product.description.toLowerCase();
//     final term = searchTerm.toLowerCase();

//     return name.contains(term) || desc.contains(term);
//   }

//   // ── NORMALIZE SEARCH TERM ─────────────────────────────
//   String _normalizeSearchTerm(String term, bool isUrdu) {
//     if (isUrdu) {
//       // Remove extra spaces and normalize Urdu text
//       return term.trim().replaceAll(RegExp(r'\s+'), ' ');
//     }
//     return term.trim().toLowerCase();
//   }

//   // ── REMOVE ARABIC DIACRITICS ──────────────────────────
//   String _removeDiacritics(String text) {
//     // Remove common Arabic diacritics
//     final diacritics = {
//       'َ': '', 'ً': '', 'ُ': '', 'ٌ': '', 'ِ': '', 'ٍ': '', 'ْ': '',
//       'ّ': '', 'ٰ': '', 'ۖ': '', 'ۗ': '', 'ۘ': '', 'ۙ': '', 'ۚ': '',
//       'ۛ': '', 'ۜ': '', '۞': '', '۟': '', '۠': '', 'ۡ': '', 'ۢ': '',
//       'ۣ': '', 'ۤ': '', 'ۧ': '', 'ۨ': '', '۪': '', '۫': '', '۬': '',
//       'ۭ': '',
//     };
    
//     String result = text;
//     diacritics.forEach((key, value) {
//       result = result.replaceAll(key, value);
//     });
    
//     return result;
//   }

//   // ── LOCAL SEARCH (FALLBACK) ──────────────────────────
//   List<ProductModel> _searchLocal(String query, bool isUrdu) {
//     final searchTerm = query.toLowerCase();
//     final allProducts = _local.loadProducts();
    
//     if (isUrdu) {
//       // Urdu search: normalize and match
//       final normalizedTerm = _removeDiacritics(searchTerm);
//       return allProducts.where((p) {
//         final nameUr = p.nameUr.toLowerCase();
//         final descUr = p.descriptionUr.toLowerCase();
//         final normalizedName = _removeDiacritics(nameUr);
//         final normalizedDesc = _removeDiacritics(descUr);
        
//         return nameUr.contains(searchTerm) ||
//                descUr.contains(searchTerm) ||
//                normalizedName.contains(normalizedTerm) ||
//                normalizedDesc.contains(normalizedTerm);
//       }).toList();
//     } else {
//       // English search: simple contains
//       return allProducts.where((p) =>
//           p.name.toLowerCase().contains(searchTerm) ||
//           p.description.toLowerCase().contains(searchTerm)
//       ).toList();
//     }
//   }

//   // ── FETCH ALL PRODUCTS ─────────────────────────────────
//   Future<List<ProductModel>> _fetchAllProducts() async {
//     List<ProductModel> allProducts = [];
//     int offset = 0;
//     const limit = 100;
//     bool hasMore = true;

//     while (hasMore) {
//       final uri = _buildUri(queries: [
//         jsonEncode({'method': 'limit', 'values': [limit]}),
//         jsonEncode({'method': 'offset', 'values': [offset]}),
//       ]);

//       final response = await http.get(uri, headers: _headers);
//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         final documents = data['documents'] as List;
//         final products = documents
//             .map((d) => ProductModel.fromMap(
//                   d as Map<String, dynamic>, 
//                   d['\$id'] as String
//                 ))
//             .toList();
//         allProducts.addAll(products);
        
//         hasMore = documents.length == limit;
//         offset += limit;
        
//         debugPrint('📦 Fetched ${allProducts.length} products so far');
//       } else {
//         hasMore = false;
//       }
//     }

//     debugPrint('📦 Total fetched: ${allProducts.length} products');
//     return allProducts;
//   }

//   // ── HTTP ──────────────────────────────────────────────
//   Future<List<ProductModel>> _fetchRemote({required int offset}) async {
//     final uri = _buildUri(queries: [
//       jsonEncode({'method': 'limit', 'values': [pageSize]}),
//       jsonEncode({'method': 'offset', 'values': [offset]}),
//     ]);
//     print('🌐 GET offset=$offset');
//     return _parse(await http.get(uri, headers: _headers));
//   }

//   Uri _buildUri({required List<String> queries}) =>
//       Uri.parse(
//         '${AppwriteService.endpoint}'
//         '/databases/${AppwriteConstants.databaseId}'
//         '/collections/${AppwriteConstants.productsCollectionId}'
//         '/documents',
//       ).replace(queryParameters: {'queries[]': queries});

//   List<ProductModel> _parse(http.Response res) {
//     if (res.statusCode != 200) {
//       print('❌ HTTP ${res.statusCode}');
//       return [];
//     }
//     final docs = (jsonDecode(res.body)
//         as Map<String, dynamic>)['documents'] as List;
//     print('✅ Parsed ${docs.length} products');
//     return docs
//         .map((d) => ProductModel.fromMap(
//               d as Map<String, dynamic>, d['\$id'] as String))
//         .toList();
//   }

//   // ── FETCH ALL WITH SERVER-SIDE SORT ──────────────────
//   Future<List<ProductModel>> getAllSorted({
//     required String orderAttr,
//     required bool ascending,
//   }) async {
//     final all = <ProductModel>[];
//     int offset = 0;

//     while (true) {
//       final uri = _buildUri(queries: [
//         jsonEncode({
//           'method': ascending ? 'orderAsc' : 'orderDesc',
//           'attribute': orderAttr,
//         }),
//         jsonEncode({'method': 'limit', 'values': [100]}),
//         jsonEncode({'method': 'offset', 'values': [offset]}),
//       ]);

//       final response = await http.get(uri, headers: _headers);
//       final page = _parse(response);

//       if (page.isEmpty) break;
//       all.addAll(page);
//       if (page.length < 100) break;
//       offset += page.length;
//     }

//     print('✅ getAllSorted(${ascending ? 'asc' : 'desc'} $orderAttr): ${all.length} products');
//     return all;
//   }

//   // ── FETCH ALL BY NAME A-Z ─────────────────────────────
//   Future<List<ProductModel>> getAllByName() =>
//       getAllSorted(orderAttr: 'name', ascending: true);

//   // ── FETCH ALL BY PRICE ASC ────────────────────────────
//   Future<List<ProductModel>> getAllByPriceAsc() =>
//       getAllSorted(orderAttr: 'price', ascending: true);

//   // ── FETCH ALL BY PRICE DESC ───────────────────────────
//   Future<List<ProductModel>> getAllByPriceDesc() =>
//       getAllSorted(orderAttr: 'price', ascending: false);
// }













// import 'dart:convert';
// import 'package:flutter/foundation.dart';
// import 'package:http/http.dart' as http;
// import 'package:grocery_app/core/constants/appwrite_constants.dart';
// import 'package:grocery_app/core/services/appwrite_service.dart';
// import 'package:grocery_app/core/services/local_db_service.dart';
// import 'package:grocery_app/data/models/product_model.dart';

// class ProductRepository {
//   final LocalDbService _local;
//   static const int pageSize = 10;

//   ProductRepository(this._local);

//   Map<String, String> get _headers => {
//     'X-Appwrite-Project': AppwriteService.projectId,
//     'Content-Type': 'application/json',
//   };

  

//   // ── LOCAL ─────────────────────────────────────────────
//   List<ProductModel> loadFromLocal() => _local.loadProducts();
//   int get localCount => _local.productCount;

//   // ── FIRST PAGE ────────────────────────────────────────
//   Future<List<ProductModel>> getFirstPage() async {
//     try {
//       final remote = await _fetchRemote(offset: 0);
//       if (remote.isNotEmpty) await _local.syncProducts(remote);
//       return remote;
//     } catch (_) {
//       return _local.loadProducts();
//     }
//   }

//   // ── NEXT PAGE ─────────────────────────────────────────
//   // ── NEXT PAGE ─────────────────────────────────────────
// Future<List<ProductModel>> getPage(int offset) async {
//   try {
//     final page = await _fetchRemote(offset: offset);
//     // ❌ removed: if (page.isNotEmpty) await _local.syncProducts(page);
//     return page;
//   } catch (e) {
//     print('❌ getPage($offset): $e');
//     return [];
//   }
// }



//   // ── CATEGORY ──────────────────────────────────────────
//   Future<List<ProductModel>> getByCategory(String categoryId) async {
//     try {
//       final uri = _buildUri(queries: [
//         jsonEncode({'method': 'equal', 'attribute': 'categoryId',
//                     'values': [categoryId]}),
//         jsonEncode({'method': 'limit', 'values': [pageSize]}),
//       ]);
//       final remote = _parse(await http.get(uri, headers: _headers));
//       if (remote.isNotEmpty) return remote;
//     } catch (_) {}

//     return _local.loadProducts()
//         .where((p) => p.categoryId == categoryId)
//         .toList();
//   }


//   // Add this method to your ProductRepository class

// // ── GET ALL FEATURED PRODUCTS (NO PAGINATION) ──────────
// Future<List<ProductModel>> getAllFeaturedProducts() async {
//   final allFeatured = <ProductModel>[];
//   int offset = 0;
//   const limit = 100;
//   bool hasMore = true;

//   while (hasMore) {
//     try {
//       final uri = _buildUri(queries: [
//         jsonEncode({
//           'method': 'equal',
//           'attribute': 'isFeatured',
//           'values': [true],
//         }),
//         jsonEncode({'method': 'limit', 'values': [limit]}),
//         jsonEncode({'method': 'offset', 'values': [offset]}),
//       ]);

//       final response = await http.get(uri, headers: _headers);
      
//       if (response.statusCode == 200) {
//         final page = _parse(response);
//         allFeatured.addAll(page);
        
//         hasMore = page.length == limit;
//         offset += limit;
//       } else {
//         hasMore = false;
//       }
//     } catch (e) {
//       print('❌ Error fetching featured: $e');
//       hasMore = false;
//     }
//   }

//   return allFeatured;
// }

//   // ── SEARCH — FIXED: Searches ALL products from Appwrite ──
//   Future<List<ProductModel>> searchProducts(String query) async {
//     final trimmed = query.trim();
//     if (trimmed.isEmpty) return [];

//     debugPrint('🔍 Searching for: "$trimmed"');
//     final unique = <String, ProductModel>{};

//     // Step 1: Search in local cache first (fast)
//     final lower = trimmed.toLowerCase();
//     final localResults = _local.loadProducts().where((p) =>
//         p.name.toLowerCase().contains(lower) ||
//         p.nameUr.contains(trimmed) ||
//         p.description.toLowerCase().contains(lower) ||
//         p.descriptionUr.contains(trimmed)).toList();
    
//     for (final p in localResults) {
//       unique[p.id] = p;
//     }
//     debugPrint('📦 Local cache results: ${localResults.length}');

//     // Step 2: Search ALL products from Appwrite (not just cached)
//     // Remove wildcard - use direct search
//     final searchTerm = trimmed;
    
//     // Search in all 4 fields
//     final fields = ['name', 'name_ur', 'description', 'description_ur'];
    
//     for (final field in fields) {
//       try {
//         // Use 'search' method without wildcard
//         final uri = _buildUri(queries: [
//           jsonEncode({
//             'method': 'search',
//             'attribute': field,
//             'values': [searchTerm],
//           }),
//           jsonEncode({'method': 'limit', 'values': [100]}),
//         ]);

//         debugPrint('🌐 Searching Appwrite field: $field');
//         final response = await http.get(uri, headers: _headers);

//         if (response.statusCode == 200) {
//           final results = _parse(response);
//           for (final p in results) {
//             unique[p.id] = p;
//           }
//           debugPrint('✅ Field $field: found ${results.length} results');
//         } else {
//           debugPrint('❌ Search failed on $field: ${response.statusCode}');
//         }
//       } catch (e) {
//         debugPrint('⚠️ Search error on $field: $e');
//       }
//     }

//     // Step 3: If Appwrite search returns nothing, fetch ALL products and filter
//     if (unique.isEmpty) {
//       debugPrint('🔄 No Appwrite search results, fetching all products...');
//       try {
//         final allProducts = await _fetchAllProducts();
//         for (final p in allProducts) {
//           if (p.name.toLowerCase().contains(lower) ||
//               p.nameUr.contains(trimmed) ||
//               p.description.toLowerCase().contains(lower) ||
//               p.descriptionUr.contains(trimmed)) {
//             unique[p.id] = p;
//           }
//         }
//         debugPrint('📦 Filtered from all ${allProducts.length} products: ${unique.length} results');
//       } catch (e) {
//         debugPrint('❌ Failed to fetch all products: $e');
//       }
//     }

//     final results = unique.values.toList();
//     debugPrint('✅ Total search results: ${results.length}');
//     return results;
//   }

//   // ── FETCH ALL PRODUCTS ─────────────────────────────────
//   Future<List<ProductModel>> _fetchAllProducts() async {
//     List<ProductModel> allProducts = [];
//     int offset = 0;
//     const limit = 100;
//     bool hasMore = true;

//     while (hasMore) {
//       final uri = _buildUri(queries: [
//         jsonEncode({'method': 'limit', 'values': [limit]}),
//         jsonEncode({'method': 'offset', 'values': [offset]}),
//       ]);

//       final response = await http.get(uri, headers: _headers);
//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         final documents = data['documents'] as List;
//         final products = documents
//             .map((d) => ProductModel.fromMap(
//                   d as Map<String, dynamic>, 
//                   d['\$id'] as String
//                 ))
//             .toList();
//         allProducts.addAll(products);
        
//         hasMore = documents.length == limit;
//         offset += limit;
        
//         debugPrint('📦 Fetched ${allProducts.length} products so far');
//       } else {
//         hasMore = false;
//       }
//     }

//     debugPrint('📦 Total fetched: ${allProducts.length} products');
//     return allProducts;
//   }

  

//   // ── HTTP ──────────────────────────────────────────────
//   Future<List<ProductModel>> _fetchRemote({required int offset}) async {
//     final uri = _buildUri(queries: [
//       jsonEncode({'method': 'limit', 'values': [pageSize]}),
//       jsonEncode({'method': 'offset', 'values': [offset]}),
//     ]);
//     print('🌐 GET offset=$offset');
//     return _parse(await http.get(uri, headers: _headers));
//   }

//   Uri _buildUri({required List<String> queries}) =>
//       Uri.parse(
//         '${AppwriteService.endpoint}'
//         '/databases/${AppwriteConstants.databaseId}'
//         '/collections/${AppwriteConstants.productsCollectionId}'
//         '/documents',
//       ).replace(queryParameters: {'queries[]': queries});

//   List<ProductModel> _parse(http.Response res) {
//     if (res.statusCode != 200) {
//       print('❌ HTTP ${res.statusCode}');
//       return [];
//     }
//     final docs = (jsonDecode(res.body)
//         as Map<String, dynamic>)['documents'] as List;
//     print('✅ Parsed ${docs.length} products');
//     return docs
//         .map((d) => ProductModel.fromMap(
//               d as Map<String, dynamic>, d['\$id'] as String))
//         .toList();
//   }

//   // ── FETCH ALL WITH SERVER-SIDE SORT ──────────────────
//   Future<List<ProductModel>> getAllSorted({
//     required String orderAttr,
//     required bool ascending,
//   }) async {
//     final all = <ProductModel>[];
//     int offset = 0;

//     while (true) {
//       final uri = _buildUri(queries: [
//         jsonEncode({
//           'method': ascending ? 'orderAsc' : 'orderDesc',
//           'attribute': orderAttr,
//         }),
//         jsonEncode({'method': 'limit', 'values': [100]}),
//         jsonEncode({'method': 'offset', 'values': [offset]}),
//       ]);

//       final response = await http.get(uri, headers: _headers);
//       final page = _parse(response);

//       if (page.isEmpty) break;
//       all.addAll(page);
//       if (page.length < 100) break;
//       offset += page.length;
//     }

//     print('✅ getAllSorted(${ascending ? 'asc' : 'desc'} $orderAttr): ${all.length} products');
//     return all;
//   }

//   // ── FETCH ALL BY NAME A-Z ─────────────────────────────
//   Future<List<ProductModel>> getAllByName() =>
//       getAllSorted(orderAttr: 'name', ascending: true);

//   // ── FETCH ALL BY PRICE ASC ────────────────────────────
//   Future<List<ProductModel>> getAllByPriceAsc() =>
//       getAllSorted(orderAttr: 'price', ascending: true);

//   // ── FETCH ALL BY PRICE DESC ───────────────────────────
//   Future<List<ProductModel>> getAllByPriceDesc() =>
//       getAllSorted(orderAttr: 'price', ascending: false);
// }



















// import 'dart:convert';
// import 'package:flutter/foundation.dart';
// import 'package:http/http.dart' as http;
// import 'package:grocery_app/core/constants/appwrite_constants.dart';
// import 'package:grocery_app/core/services/appwrite_service.dart';
// import 'package:grocery_app/core/services/local_db_service.dart';
// import 'package:grocery_app/data/models/product_model.dart';

// class ProductRepository {
//   final LocalDbService _local;
//   static const int pageSize = 10;

//   ProductRepository(this._local);

//   Map<String, String> get _headers => {
//     'X-Appwrite-Project': AppwriteService.projectId,
//     'Content-Type': 'application/json',
//   };

//   // ── LOCAL ─────────────────────────────────────────────
//   List<ProductModel> loadFromLocal() => _local.loadProducts();
//   int get localCount => _local.productCount;

//   // ── FIRST PAGE ────────────────────────────────────────
//   Future<List<ProductModel>> getFirstPage() async {
//     try {
//       final remote = await _fetchRemote(offset: 0);
//       if (remote.isNotEmpty) await _local.syncProducts(remote);
//       return remote;
//     } catch (_) {
//       return _local.loadProducts();
//     }
//   }

//   // ── NEXT PAGE ─────────────────────────────────────────
//   Future<List<ProductModel>> getPage(int offset) async {
//     try {
//       final page = await _fetchRemote(offset: offset);
//       return page;
//     } catch (e) {
//       print('❌ getPage($offset): $e');
//       return [];
//     }
//   }

//   // ── NEW: CATEGORY PAGINATION ─────────────────────────
//   // This is a NEW method that doesn't affect existing functionality
//   Future<List<ProductModel>> getCategoryProductsPage(String categoryId, int offset) async {
//     try {
//       const limit = 10;
      
//       // Build query with category filter
//       final queries = [
//         jsonEncode({
//           'method': 'equal',
//           'attribute': 'category',  // Field name in Appwrite
//           'values': [categoryId],
//         }),
//         jsonEncode({'method': 'limit', 'values': [limit]}),
//         jsonEncode({'method': 'offset', 'values': [offset]}),
//       ];

//       final uri = _buildUri(queries: queries);
//       print('🌐 Fetching category page: $categoryId offset: $offset');
      
//       final response = await http.get(uri, headers: _headers);
      
//       if (response.statusCode == 200) {
//         final products = _parse(response);
//         print('✅ Got ${products.length} products for category page');
//         return products;
//       } else {
//         print('❌ HTTP ${response.statusCode}');
//         return [];
//       }
//     } catch (e) {
//       print('❌ Error fetching category page: $e');
//       return [];
//     }
//   }

//   // ── CATEGORY (Existing - Keep as is) ──────────────────
//   Future<List<ProductModel>> getByCategory(String categoryId) async {
//     try {
//       final uri = _buildUri(queries: [
//         jsonEncode({'method': 'equal', 'attribute': 'categoryId',
//                     'values': [categoryId]}),
//         jsonEncode({'method': 'limit', 'values': [pageSize]}),
//       ]);
//       final remote = _parse(await http.get(uri, headers: _headers));
//       if (remote.isNotEmpty) return remote;
//     } catch (_) {}

//     return _local.loadProducts()
//         .where((p) => p.categoryId == categoryId)
//         .toList();
//   }

//   // ── GET ALL FEATURED PRODUCTS ──────────────────────────
//   Future<List<ProductModel>> getAllFeaturedProducts() async {
//     final allFeatured = <ProductModel>[];
//     int offset = 0;
//     const limit = 100;
//     bool hasMore = true;

//     while (hasMore) {
//       try {
//         final uri = _buildUri(queries: [
//           jsonEncode({
//             'method': 'equal',
//             'attribute': 'isFeatured',
//             'values': [true],
//           }),
//           jsonEncode({'method': 'limit', 'values': [limit]}),
//           jsonEncode({'method': 'offset', 'values': [offset]}),
//         ]);

//         final response = await http.get(uri, headers: _headers);
        
//         if (response.statusCode == 200) {
//           final page = _parse(response);
//           allFeatured.addAll(page);
          
//           hasMore = page.length == limit;
//           offset += limit;
//         } else {
//           hasMore = false;
//         }
//       } catch (e) {
//         print('❌ Error fetching featured: $e');
//         hasMore = false;
//       }
//     }

//     return allFeatured;
//   }

//   // ── SEARCH ──────────────────────────────────────────────
//   Future<List<ProductModel>> searchProducts(String query) async {
//     final trimmed = query.trim();
//     if (trimmed.isEmpty) return [];

//     debugPrint('🔍 Searching for: "$trimmed"');
//     final unique = <String, ProductModel>{};

//     // Step 1: Search in local cache first (fast)
//     final lower = trimmed.toLowerCase();
//     final localResults = _local.loadProducts().where((p) =>
//         p.name.toLowerCase().contains(lower) ||
//         p.nameUr.contains(trimmed) ||
//         p.description.toLowerCase().contains(lower) ||
//         p.descriptionUr.contains(trimmed)).toList();
    
//     for (final p in localResults) {
//       unique[p.id] = p;
//     }
//     debugPrint('📦 Local cache results: ${localResults.length}');

//     // Step 2: Search ALL products from Appwrite
//     final searchTerm = trimmed;
//     final fields = ['name', 'name_ur', 'description', 'description_ur'];
    
//     for (final field in fields) {
//       try {
//         final uri = _buildUri(queries: [
//           jsonEncode({
//             'method': 'search',
//             'attribute': field,
//             'values': [searchTerm],
//           }),
//           jsonEncode({'method': 'limit', 'values': [100]}),
//         ]);

//         debugPrint('🌐 Searching Appwrite field: $field');
//         final response = await http.get(uri, headers: _headers);

//         if (response.statusCode == 200) {
//           final results = _parse(response);
//           for (final p in results) {
//             unique[p.id] = p;
//           }
//           debugPrint('✅ Field $field: found ${results.length} results');
//         } else {
//           debugPrint('❌ Search failed on $field: ${response.statusCode}');
//         }
//       } catch (e) {
//         debugPrint('⚠️ Search error on $field: $e');
//       }
//     }

//     // Step 3: If Appwrite search returns nothing, fetch ALL products and filter
//     if (unique.isEmpty) {
//       debugPrint('🔄 No Appwrite search results, fetching all products...');
//       try {
//         final allProducts = await _fetchAllProducts();
//         for (final p in allProducts) {
//           if (p.name.toLowerCase().contains(lower) ||
//               p.nameUr.contains(trimmed) ||
//               p.description.toLowerCase().contains(lower) ||
//               p.descriptionUr.contains(trimmed)) {
//             unique[p.id] = p;
//           }
//         }
//         debugPrint('📦 Filtered from all ${allProducts.length} products: ${unique.length} results');
//       } catch (e) {
//         debugPrint('❌ Failed to fetch all products: $e');
//       }
//     }

//     final results = unique.values.toList();
//     debugPrint('✅ Total search results: ${results.length}');
//     return results;
//   }

//   // ── FETCH ALL PRODUCTS ─────────────────────────────────
//   Future<List<ProductModel>> _fetchAllProducts() async {
//     List<ProductModel> allProducts = [];
//     int offset = 0;
//     const limit = 100;
//     bool hasMore = true;

//     while (hasMore) {
//       final uri = _buildUri(queries: [
//         jsonEncode({'method': 'limit', 'values': [limit]}),
//         jsonEncode({'method': 'offset', 'values': [offset]}),
//       ]);

//       final response = await http.get(uri, headers: _headers);
//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         final documents = data['documents'] as List;
//         final products = documents
//             .map((d) => ProductModel.fromMap(
//                   d as Map<String, dynamic>, 
//                   d['\$id'] as String
//                 ))
//             .toList();
//         allProducts.addAll(products);
        
//         hasMore = documents.length == limit;
//         offset += limit;
        
//         debugPrint('📦 Fetched ${allProducts.length} products so far');
//       } else {
//         hasMore = false;
//       }
//     }

//     debugPrint('📦 Total fetched: ${allProducts.length} products');
//     return allProducts;
//   }

//   // ── HTTP ──────────────────────────────────────────────
//   Future<List<ProductModel>> _fetchRemote({required int offset}) async {
//     final uri = _buildUri(queries: [
//       jsonEncode({'method': 'limit', 'values': [pageSize]}),
//       jsonEncode({'method': 'offset', 'values': [offset]}),
//     ]);
//     print('🌐 GET offset=$offset');
//     return _parse(await http.get(uri, headers: _headers));
//   }

//   Uri _buildUri({required List<String> queries}) =>
//       Uri.parse(
//         '${AppwriteService.endpoint}'
//         '/databases/${AppwriteConstants.databaseId}'
//         '/collections/${AppwriteConstants.productsCollectionId}'
//         '/documents',
//       ).replace(queryParameters: {'queries[]': queries});

//   List<ProductModel> _parse(http.Response res) {
//     if (res.statusCode != 200) {
//       print('❌ HTTP ${res.statusCode}');
//       return [];
//     }
//     final docs = (jsonDecode(res.body)
//         as Map<String, dynamic>)['documents'] as List;
//     print('✅ Parsed ${docs.length} products');
//     return docs
//         .map((d) => ProductModel.fromMap(
//               d as Map<String, dynamic>, d['\$id'] as String))
//         .toList();
//   }

//   // ── FETCH ALL WITH SERVER-SIDE SORT ──────────────────
//   Future<List<ProductModel>> getAllSorted({
//     required String orderAttr,
//     required bool ascending,
//   }) async {
//     final all = <ProductModel>[];
//     int offset = 0;

//     while (true) {
//       final uri = _buildUri(queries: [
//         jsonEncode({
//           'method': ascending ? 'orderAsc' : 'orderDesc',
//           'attribute': orderAttr,
//         }),
//         jsonEncode({'method': 'limit', 'values': [100]}),
//         jsonEncode({'method': 'offset', 'values': [offset]}),
//       ]);

//       final response = await http.get(uri, headers: _headers);
//       final page = _parse(response);

//       if (page.isEmpty) break;
//       all.addAll(page);
//       if (page.length < 100) break;
//       offset += page.length;
//     }

//     print('✅ getAllSorted(${ascending ? 'asc' : 'desc'} $orderAttr): ${all.length} products');
//     return all;
//   }

//   // ── FETCH ALL BY NAME A-Z ─────────────────────────────
//   Future<List<ProductModel>> getAllByName() =>
//       getAllSorted(orderAttr: 'name', ascending: true);

//   // ── FETCH ALL BY PRICE ASC ────────────────────────────
//   Future<List<ProductModel>> getAllByPriceAsc() =>
//       getAllSorted(orderAttr: 'price', ascending: true);

//   // ── FETCH ALL BY PRICE DESC ───────────────────────────
//   Future<List<ProductModel>> getAllByPriceDesc() =>
//       getAllSorted(orderAttr: 'price', ascending: false);
// }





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

  List<ProductModel> loadFromLocal() => _local.loadProducts();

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
        final products = _parse(response);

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
    return _local
        .loadProducts()
        .where(
          (p) => p.categoryId == categoryId,
        )
        .take(pageSize)
        .toList();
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

    // brand (en) → brand_ur (ur)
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
    return _parse(response);
  } catch (e) {
    debugPrint('❌ getCategoryProductsFiltered: $e');
    return [];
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

        // If Appwrite returned less than requested,
        // there is nothing more to load.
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

    return allFeatured;
  }

  // ============================================================
  // SEARCH
  // ============================================================

  /// Searches products without ever downloading the entire
  /// 1,000-product catalog.
  ///
  /// Search fields:
  /// - name
  /// - name_ur
  /// - description
  /// - description_ur
  ///
  /// Each field is limited to searchPageSize.
  ///
  /// Maximum raw results:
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

    final unique = <String, ProductModel>{};

    // ==========================================================
    // STEP 1 - LOCAL CACHE
    // ==========================================================

    final lower = trimmed.toLowerCase();

    // FIX (muse branch): search the FULL Hive cache, not the
    // 10-item first-page fallback — otherwise products beyond
    // the first page are invisible to search and to the agent.
    final localResults = _local
        .loadAllCachedProducts()
        .where(
          (p) =>
              p.name.toLowerCase().contains(lower) ||
              p.nameUr.contains(trimmed) ||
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

    // ==========================================================
    // STEP 2 - APPWRITE SEARCH
    // ==========================================================

    // Appwrite full-text search requires at least 3 characters.
    //
    // Do NOT send short queries to Appwrite.
    if (trimmed.length < 3) {
      debugPrint(
        'ℹ️ Search "$trimmed" is shorter than 3 characters.',
      );

      return unique.values.take(maxSearchResults).toList();
    }

    final fields = <String>[
      'name',
      'name_ur',
      'description',
      'description_ur',
    ];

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

    // ==========================================================
    // IMPORTANT:
    // NO "_fetchAllProducts()" FALLBACK
    // ==========================================================
    //
    // The old implementation downloaded the complete catalog
    // if search returned zero results.
    //
    // With 1,000 products that could cause 1,000 database reads
    // from one search.
    //
    // We intentionally do NOT do that anymore.

    final results = unique.values
        .take(maxSearchResults)
        .toList();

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
    //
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
    // FIX (muse branch): stable order for pagination. Without
    // an orderBy, Appwrite returns pages in its default order,
    // so a newly added product can shift pages and cause
    // duplicates or missing items while scrolling.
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

    return _parse(response);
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