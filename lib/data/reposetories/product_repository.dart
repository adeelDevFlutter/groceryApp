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












import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:grocery_app/core/constants/appwrite_constants.dart';
import 'package:grocery_app/core/services/appwrite_service.dart';
import 'package:grocery_app/core/services/local_db_service.dart';
import 'package:grocery_app/data/models/product_model.dart';

class ProductRepository {
  final LocalDbService _local;
  static const int pageSize = 10;

  ProductRepository(this._local);

  Map<String, String> get _headers => {
    'X-Appwrite-Project': AppwriteService.projectId,
    'Content-Type': 'application/json',
  };

  // ── LOCAL ─────────────────────────────────────────────
  List<ProductModel> loadFromLocal() => _local.loadProducts();
  int get localCount                 => _local.productCount;

  // ── FIRST PAGE ────────────────────────────────────────
  // Online: fetch remote first page, cache it, return it
  // Offline: return cache
  Future<List<ProductModel>> getFirstPage() async {
    try {
      final remote = await _fetchRemote(offset: 0);
      if (remote.isNotEmpty) await _local.syncProducts(remote);
      return remote;
    } catch (_) {
      // Offline fallback
      return _local.loadProducts();
    }
  }

  // ── NEXT PAGE ─────────────────────────────────────────
  Future<List<ProductModel>> getPage(int offset) async {
    try {
      return await _fetchRemote(offset: offset);
    } catch (e) {
      print('❌ getPage($offset): $e');
      return [];
    }
  }

  // ── CATEGORY ──────────────────────────────────────────
  Future<List<ProductModel>> getByCategory(String categoryId) async {
    try {
      final uri = _buildUri(queries: [
        jsonEncode({'method': 'equal', 'attribute': 'categoryId',
                    'values': [categoryId]}),
        jsonEncode({'method': 'limit', 'values': [pageSize]}),
      ]);
      final remote = _parse(await http.get(uri, headers: _headers));
      if (remote.isNotEmpty) return remote;
    } catch (_) {}

    // Offline fallback — filter from cache
    return _local.loadProducts()
        .where((p) => p.categoryId == categoryId)
        .toList();
  }

  // ── HTTP ──────────────────────────────────────────────
  Future<List<ProductModel>> _fetchRemote({required int offset}) async {
    final uri = _buildUri(queries: [
      jsonEncode({'method': 'limit',  'values': [pageSize]}),
      jsonEncode({'method': 'offset', 'values': [offset]}),
    ]);
    print('🌐 GET offset=$offset');
    return _parse(await http.get(uri, headers: _headers));
  }

  Uri _buildUri({required List<String> queries}) =>
      Uri.parse(
        '${AppwriteService.endpoint}'
        '/databases/${AppwriteConstants.databaseId}'
        '/collections/${AppwriteConstants.productsCollectionId}'
        '/documents',
      ).replace(queryParameters: {'queries[]': queries});

  List<ProductModel> _parse(http.Response res) {
    if (res.statusCode != 200) {
      print('❌ HTTP ${res.statusCode}');
      return [];
    }
    final docs = (jsonDecode(res.body)
        as Map<String, dynamic>)['documents'] as List;
    print('✅ Parsed ${docs.length} products');
    return docs
        .map((d) => ProductModel.fromMap(
              d as Map<String, dynamic>, d['\$id'] as String))
        .toList();
  }

  // lib/data/repositories/product_repository.dart
// Add this method:

// Future<List<ProductModel>> searchProducts(String query) async {
//   try {
//     // Appwrite supports search with 'search' query method
//     final uri = _buildUri(queries: [
//       jsonEncode({'method': 'search', 'attribute': 'name', 'values': [query]}),
//       jsonEncode({'method': 'limit', 'values': [100]}),
//     ]);

//     print('🔍 Searching Appwrite for: $query');
//     final response = await http.get(uri, headers: _headers);
//     final results  = _parse(response);
//     print('✅ Search found ${results.length} results');
//     return results;
//   } catch (e) {
//     print('❌ Search error: $e — falling back to local');
//     // Offline fallback — search Hive cache
//     return _local.loadProducts()
//         .where((p) =>
//             p.name.toLowerCase().contains(query.toLowerCase()) ||
//             p.description.toLowerCase().contains(query.toLowerCase()))
//         .toList();
//   }
// }


// lib/data/repositories/product_repository.dart

// ── SEARCH WITH OPTIONAL SORT ─────────────────────────
Future<List<ProductModel>> searchProducts(String query) async {
  try {
    final uri = _buildUri(queries: [
      jsonEncode({'method': 'search', 'attribute': 'name', 'values': [query]}),
      jsonEncode({'method': 'limit', 'values': [100]}),
    ]);
    final response = await http.get(uri, headers: _headers);
    return _parse(response);
  } catch (e) {
    final lower = query.toLowerCase();
    return _local.loadProducts()
        .where((p) => p.name.toLowerCase().contains(lower))
        .toList();
  }
}

// ── FETCH ALL WITH SERVER-SIDE SORT ──────────────────
// Loops all pages until exhausted — returns every product sorted
Future<List<ProductModel>> getAllSorted({
  required String orderAttr,   // 'price' or 'name'
  required bool   ascending,
}) async {
  final all    = <ProductModel>[];
  int   offset = 0;

  while (true) {
    final uri = _buildUri(queries: [
      jsonEncode({
        'method':    ascending ? 'orderAsc' : 'orderDesc',
        'attribute': orderAttr,
      }),
      jsonEncode({'method': 'limit',  'values': [100]}),
      jsonEncode({'method': 'offset', 'values': [offset]}),
    ]);

    final response = await http.get(uri, headers: _headers);
    final page     = _parse(response);

    if (page.isEmpty) break;
    all.addAll(page);
    if (page.length < 100) break;
    offset += page.length;
  }

  print('✅ getAllSorted(${ascending ? 'asc' : 'desc'} $orderAttr): ${all.length} products');
  return all;
}

// ── FETCH ALL BY NAME A-Z ─────────────────────────────
Future<List<ProductModel>> getAllByName() =>
    getAllSorted(orderAttr: 'name', ascending: true);

// ── FETCH ALL BY PRICE ASC ────────────────────────────
Future<List<ProductModel>> getAllByPriceAsc() =>
    getAllSorted(orderAttr: 'price', ascending: true);

// ── FETCH ALL BY PRICE DESC ───────────────────────────
Future<List<ProductModel>> getAllByPriceDesc() =>
    getAllSorted(orderAttr: 'price', ascending: false);


}