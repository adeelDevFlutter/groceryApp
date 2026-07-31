// // import 'package:get/get.dart';
// // import 'package:grocery_app/data/models/category_model.dart';
// // import 'package:grocery_app/data/models/product_model.dart';
// // import 'package:grocery_app/data/reposetories/product_repository.dart';



// // class ProductController extends GetxController {

// //   final ProductRepository repository =
// //       ProductRepository();
// //   List<ProductModel> allProducts    = [];
// //   List<ProductModel> products = [];
// //   String? selectedCategoryId;
// //   CategoryModel? selectedCategory;  
// //   int quantity = 1;

// //   int currentImage = 0;
// //   String currentProductId = '';
// //     bool isLoading = true;

// //   @override
// //   void onInit() {
// //     super.onInit();

// //     loadProducts();
// //   }

// //   List<ProductModel> get featuredProducts =>
// //       allProducts.where((p) => p.isFeatured).toList();

// //   void initializeProduct(String productId) {
// //     if (currentProductId != productId) {
// //       currentProductId = productId;
// //       quantity     = 1;
// //       currentImage = 0;
// //       update();
// //     }
// //   }


// //   // void loadProducts() {

// //   //   products = repository.getProducts();

// //   //   update();
// //   // }

// //     Future<void> loadProducts() async {
// //     isLoading = true;
// //     update();
// //     allProducts = await repository.getProducts();
// //     products    = allProducts;
// //     isLoading   = false;
// //     update();
// //   }

// //    void filterByCategory(CategoryModel category) {
// //     if (selectedCategory?.id == category.id) {
// //       clearFilter();
// //       return;
// //     }
// //     selectedCategory = category;
// //     // Filter client-side — fast, no extra network call
// //     products = allProducts
// //         .where((p) => p.categoryId == category.id)
// //         .toList();
// //     update();
// //   }

// //   void clearFilter() {
// //     selectedCategory = null;
// //     products = allProducts;
// //     update();
// //   }

  

  


// //   void increaseQuantity() {

// //     quantity++;

// //     update();
// //   }

// //   void decreaseQuantity() {

// //     if (quantity > 1) {

// //       quantity--;

// //       update();
// //     }
// //   }

// //   void changeImage(int index) {

// //     currentImage = index;

// //     update();
// //   }

// //   void resetQuantity() {

// //     quantity = 1;

// //     update();
// //   }
// // }


// // lib/controllers/product_controller.dart
// // lib/controllers/product_controller.dart
// // import 'package:flutter/material.dart';
// // import 'package:get/get.dart';
// // import 'package:grocery_app/core/services/connectivity_service.dart';
// // import 'package:grocery_app/data/models/category_model.dart';
// // import 'package:grocery_app/data/models/product_model.dart';
// // import 'package:grocery_app/data/reposetories/product_repository.dart';

// // class ProductController extends GetxController {
// //   final ProductRepository   _repo;
// //   final ConnectivityService _connectivity;

// //   ProductController(this._repo, this._connectivity);

// //   List<ProductModel> allProducts     = [];
// //   List<ProductModel> displayProducts = [];
// //   CategoryModel?     selectedCategory;
// //   bool isLoading     = false;
// //   bool isLoadingMore = false;
// //   bool hasMore       = true;
// //   bool isOffline     = false;
// //   int  _currentOffset = 0;

// //   int    quantity         = 1;
// //   int    currentImage     = 0;
// //   String currentProductId = '';

// //   @override
// //   void onInit() {
// //     super.onInit();
// //     ever(_connectivity.isOnline, _onConnectivityChanged);
// //     loadInitial();
// //   }

// //   void _onConnectivityChanged(bool online) {
// //     if (online && allProducts.isEmpty) {
// //       loadInitial();
// //     } else if (online) {
// //       // Background refresh — update UI if new products found
// //       _repo.getFirstPage().then((_) {
// //         // Reload from Hive after background sync completes
// //         Future.delayed(const Duration(seconds: 2), () {
// //           _reloadFromHive();
// //         });
// //       });
// //     }
// //   }

// //   // Reload from Hive and update UI if count changed
// //   void _reloadFromHive() {
// //     final fresh = _repo.loadFromLocal();
// //     if (fresh.length != allProducts.length) {
// //       allProducts     = fresh;
// //       displayProducts = fresh;
// //       _currentOffset  = fresh.length;
// //       hasMore         = fresh.length >= ProductRepository.pageSize;
// //       print('🔄 UI updated with ${fresh.length} products from Hive');
// //       update();
// //     }
// //   }

// //   // ── INITIAL LOAD ──────────────────────────────────────
// //   Future<void> loadInitial() async {
// //     isLoading = true;
// //     isOffline = false;
// //     update();

// //     print('🔄 loadInitial()');

// //     try {
// //       // Step 1: show cached data instantly
// //       final cached = _repo.loadFromLocal();
// //       if (cached.isNotEmpty) {
// //         allProducts     = cached;
// //         displayProducts = cached;
// //         _currentOffset  = cached.length;
// //         hasMore         = cached.length >= ProductRepository.pageSize;
// //         isLoading       = false;
// //         update(); // show UI immediately with cached data

// //         print('📦 Showed ${cached.length} cached products instantly');

// //         // Step 2: sync in background — getFirstPage handles this
// //         final fresh = await _repo.getFirstPage();
// //         if (fresh.length != allProducts.length) {
// //           allProducts     = fresh;
// //           displayProducts = fresh;
// //           _currentOffset  = fresh.length;
// //           hasMore         = fresh.length >= ProductRepository.pageSize;
// //           update();
// //           print('🆕 UI updated with ${fresh.length} fresh products');
// //         }
// //       } else {
// //         // No cache — fetch and wait
// //         final products  = await _repo.getFirstPage();
// //         allProducts     = products;
// //         displayProducts = products;
// //         _currentOffset  = products.length;
// //         hasMore         = products.length >= ProductRepository.pageSize;
// //         isLoading       = false;
// //         update();
// //       }
// //     } catch (e) {
// //       print('❌ loadInitial error: $e');
// //       isOffline = !_connectivity.isOnline.value;
// //       isLoading = false;
// //       update();
// //     }
// //   }

// //   // ── LOAD MORE ─────────────────────────────────────────
// //   Future<void> loadMore() async {
// //     if (isLoadingMore || !hasMore || selectedCategory != null) return;
// //     if (!_connectivity.isOnline.value) {
// //       _showOfflineSnackbar('load more products');
// //       return;
// //     }

// //     isLoadingMore = true;
// //     update();

// //     final more = await _repo.getNextPage(_currentOffset);

// //     if (more.isEmpty) {
// //       hasMore = false;
// //     } else {
// //       final existingIds = allProducts.map((p) => p.id).toSet();
// //       final fresh = more.where((p) => !existingIds.contains(p.id)).toList();
// //       allProducts.addAll(fresh);
// //       displayProducts.addAll(fresh);
// //       _currentOffset += more.length;
// //       hasMore = more.length >= ProductRepository.pageSize;
// //     }

// //     isLoadingMore = false;
// //     update();
// //   }

// //   // ── CATEGORY FILTER ───────────────────────────────────
// //   Future<void> filterByCategory(CategoryModel category) async {
// //     if (selectedCategory?.id == category.id) {
// //       clearFilter();
// //       return;
// //     }

// //     selectedCategory = category;
// //     isLoading        = true;
// //     update();

// //     displayProducts = allProducts
// //         .where((p) => p.categoryId == category.id)
// //         .toList();

// //     if (_connectivity.isOnline.value) {
// //       final remote = await _repo.getByCategory(category.id);
// //       if (remote.isNotEmpty) displayProducts = remote;
// //     }

// //     isLoading = false;
// //     update();
// //   }

// //   void clearFilter() {
// //     selectedCategory = null;
// //     displayProducts  = allProducts;
// //     update();
// //   }

// //   List<ProductModel> get featuredProducts =>
// //       allProducts.where((p) => p.isFeatured).toList();

// //   bool get hasProducts => allProducts.isNotEmpty;

// //   void _showOfflineSnackbar(String action) {
// //     Get.snackbar(
// //       'You\'re offline',
// //       'Please reconnect to $action',
// //       snackPosition: SnackPosition.BOTTOM,
// //       backgroundColor: const Color(0xFF323232),
// //       colorText: const Color(0xFFFFFFFF),
// //       margin: const EdgeInsets.all(12),
// //       borderRadius: 12,
// //       duration: const Duration(seconds: 3),
// //       icon: const Icon(Icons.wifi_off, color: Colors.white, size: 18),
// //     );
// //   }

// //   void initializeProduct(String productId) {
// //     if (currentProductId != productId) {
// //       currentProductId = productId;
// //       quantity         = 1;
// //       currentImage     = 0;
// //       update();
// //     }
// //   }

// //   void increaseQuantity() { quantity++; update(); }
// //   void decreaseQuantity() { if (quantity > 1) { quantity--; update(); } }
// //   void changeImage(int i)  { currentImage = i; update(); }
// //   void resetQuantity()     { quantity = 1; update(); }
// // }





// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/core/services/connectivity_service.dart';
// import 'package:grocery_app/data/models/category_model.dart';
// import 'package:grocery_app/data/models/product_model.dart';
// import 'package:grocery_app/data/reposetories/product_repository.dart';

// class ProductController extends GetxController {
//   final ProductRepository   _repo;
//   final ConnectivityService _connectivity;

//   ProductController(this._repo, this._connectivity);

//   List<ProductModel> allProducts     = [];
//   List<ProductModel> displayProducts = [];
//   CategoryModel?     selectedCategory;

//   bool isLoading      = false;
//   bool isLoadingMore  = false;
//   bool hasMore        = true;
//   bool isOffline      = false;
//   int  _currentOffset = 0;

//   // detail state
//   int    quantity         = 1;
//   int    currentImage     = 0;
//   String currentProductId = '';

//   @override
//   void onInit() {
//     super.onInit();
//     print('✅ ProductController.onInit() called'); // ✅ add this
//     ever(_connectivity.isOnline, _onConnectivityChanged);
//     loadInitial();
//   }

//   // ── CONNECTIVITY CHANGE ───────────────────────────────
//   void _onConnectivityChanged(bool online) {
//     if (!online) return;

//     if (allProducts.isEmpty) {
//       // Was offline with no cache — load now
//       loadInitial();
//     } else {
//       // Back online — background sync, then refresh UI if changed
//       _repo.getFirstPage().then((_) {
//         final fresh = _repo.loadFromLocal();
//         if (fresh.length != allProducts.length) {
//           _updateProducts(fresh);
//           print('🔄 Connectivity restored — UI refreshed');
//         }
//       });
//     }
//   }

//   // ── INITIAL LOAD ──────────────────────────────────────
//   // Future<void> loadInitial() async {
//   //   print('🔄 loadInitial()');

//   //   // Step 1 — show Hive cache instantly (no loading spinner)
//   //   final cached = _repo.loadFromLocal();
//   //   if (cached.isNotEmpty) {
//   //     _updateProducts(cached);
//   //     print('📦 Instantly showed ${cached.length} cached products');

//   //     // Step 2 — fetch remote in background, update if changed
//   //     _backgroundRefresh();
//   //     return;
//   //   }

//   //   // No cache — show spinner and wait for remote
//   //   isLoading = true;
//   //   update();

//   //   try {
//   //     final products = await _repo.getFirstPage();
//   //     _updateProducts(products);
//   //     print('✅ Loaded ${products.length} products from remote');
//   //   } catch (e) {
//   //     print('❌ loadInitial error: $e');
//   //     isOffline = !_connectivity.isOnline.value;
//   //   }

//   //   isLoading = false;
//   //   update();
//   // }

//  Future<void> loadInitial() async {
//   print('🔄 loadInitial() CALLED'); // ✅ add this as absolute first line
//   print('🔄 repo: $_repo');
//   print('🔄 connectivity: $_connectivity');
//   print('🔄 loadInitial()');

//   final cached = _repo.loadFromLocal();
//   print('📦 Cache check: ${cached.length} products found in Hive'); // ✅ add this

//   if (cached.isNotEmpty) {
//     _updateProducts(cached);
//     print('📦 Instantly showed ${cached.length} cached products');
//     _backgroundRefresh();
//     return;
//   }

//   isLoading = true;
//   update();

//   try {
//     final products = await _repo.getFirstPage();
//     _updateProducts(products);
//     print('✅ Loaded ${products.length} products from remote');
//   } catch (e) {
//     print('❌ loadInitial error: $e');
//     isOffline = !_connectivity.isOnline.value;

//     final fallback = _repo.loadFromLocal();
//     print('📦 Fallback cache: ${fallback.length} products'); // ✅ add this
//     if (fallback.isNotEmpty) {
//       _updateProducts(fallback);
//     }
//   }

//   isLoading = false;
//   update();
// }

//   // Background refresh — updates UI silently if new products found
//   Future<void> _backgroundRefresh() async {
//     try {
//       await _repo.getFirstPage(); // triggers _syncAllInBackground internally
//       final fresh = _repo.loadFromLocal();

//       if (fresh.length != allProducts.length) {
//         _updateProducts(fresh);
//         print('🆕 Background refresh: ${fresh.length} products');
//       }
//     } catch (e) {
//       print('⚠️ Background refresh error: $e');
//     }
//   }

//   void _updateProducts(List<ProductModel> products) {
//     allProducts     = products;
//     displayProducts = products;
//     _currentOffset  = products.length;
//     // hasMore = true if last batch was full page
//     hasMore         = products.length % ProductRepository.pageSize == 0
//                       && products.isNotEmpty;
//     update();
//   }

//   // ── LOAD MORE ─────────────────────────────────────────
//   Future<void> loadMore() async {
//     if (isLoadingMore || !hasMore || selectedCategory != null) return;

//     // Check real internet before attempting
//     final online = await _connectivity.checkAndAlert(
//       message: 'Connect to internet to load more products',
//     );
//     if (!online) return;

//     isLoadingMore = true;
//     update();

//     print('📄 Loading page at offset $_currentOffset');

//     final more = await _repo.getNextPage(_currentOffset);

//     if (more.isEmpty) {
//       hasMore = false;
//       print('📄 No more products');
//     } else {
//       // Deduplicate before adding
//       final existingIds = allProducts.map((p) => p.id).toSet();
//       final fresh       = more.where((p) => !existingIds.contains(p.id)).toList();

//       if (fresh.isNotEmpty) {
//         allProducts.addAll(fresh);
//         displayProducts.addAll(fresh);
//         _currentOffset  += more.length;
//         hasMore          = more.length >= ProductRepository.pageSize;
//         print('✅ Added ${fresh.length} new products — total ${allProducts.length}');
//       } else {
//         hasMore = false;
//       }
//     }

//     isLoadingMore = false;
//     update();
//   }

//   // ── CATEGORY FILTER ───────────────────────────────────
//   Future<void> filterByCategory(CategoryModel category) async {
//     if (selectedCategory?.id == category.id) {
//       clearFilter();
//       return;
//     }

//     selectedCategory = category;
//     isLoading        = true;
//     update();

//     // Local filter first
//     displayProducts = allProducts
//         .where((p) => p.categoryId == category.id)
//         .toList();

//     // Remote for completeness if online
//     if (_connectivity.isOnline.value) {
//       final remote = await _repo.getByCategory(category.id);
//       if (remote.isNotEmpty) displayProducts = remote;
//     }

//     isLoading = false;
//     update();
//   }

//   void clearFilter() {
//     selectedCategory = null;
//     displayProducts  = allProducts;
//     update();
//   }

//   // ── HELPERS ───────────────────────────────────────────
//   List<ProductModel> get featuredProducts =>
//       allProducts.where((p) => p.isFeatured).toList();

//   bool get hasProducts => allProducts.isNotEmpty;

//   void initializeProduct(String productId) {
//     if (currentProductId != productId) {
//       currentProductId = productId;
//       quantity         = 1;
//       currentImage     = 0;
//       update();
//     }
//   }

//   void increaseQuantity() { quantity++; update(); }
//   void decreaseQuantity() { if (quantity > 1) { quantity--; update(); } }
//   void changeImage(int i)  { currentImage = i; update(); }
//   void resetQuantity()     { quantity = 1; update(); }
// }













import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/core/services/connectivity_service.dart';
import 'package:grocery_app/data/models/category_model.dart';
import 'package:grocery_app/data/models/product_model.dart';
import 'package:grocery_app/data/reposetories/product_repository.dart';

class ProductController extends GetxController {
  final ProductRepository   _repo;
  final ConnectivityService _connectivity;

  ProductController(this._repo, this._connectivity);

  List<ProductModel> allProducts     = [];
  
  List<ProductModel> displayProducts = [];
  CategoryModel?     selectedCategory;
  List<ProductModel> searchResults  = [];
bool isSearching                  = false;
bool isSearchLoading              = false;
String currentQuery               = '';

  bool isLoading     = false;
  bool isLoadingMore = false;
  bool hasMore       = true;
  bool isOffline     = false;
  int  _offset       = 0;

  // detail state
  int    quantity         = 1;
  int    currentImage     = 0;
  String currentProductId = '';
  List<ProductModel> sortedResults   = [];
bool isSortLoading                 = false;
String activeSort                  = 'default';
bool _isSyncing = false;
  

  bool get _online => _connectivity.isOnline.value;

  @override
  void onInit() {
    super.onInit();
    ever(_connectivity.isOnline, _onConnectivityChanged);
    loadInitial();
  }

  // ── CONNECTIVITY ──────────────────────────────────────
  // void _onConnectivityChanged(bool online) {
  //   if (!online) { isOffline = true; update(); return; }
  //   isOffline = false;
  //   // Back online — reload fresh first page only
  //   allProducts.isEmpty ? loadInitial() : _refreshFirstPage();
  // }

void _onConnectivityChanged(bool online) {
  if (!online) { isOffline = true; update(); return; }
  isOffline = false;
  if (allProducts.isEmpty) {
    loadInitial();
  } else if (!_isSyncing) {
    // Only refresh if not mid-pagination
    _refreshFirstPage();
  }
}
  

  // ── INITIAL LOAD ──────────────────────────────────────
  // Future<void> loadInitial() async {
  //   _offset = 0;
  //   hasMore = true;

  //   if (_online) {
  //     // ✅ Online: show cache instantly then replace with fresh
  //     final cached = _repo.loadFromLocal();
  //     if (cached.isNotEmpty) {
  //       _setProducts(cached);
  //     } else {
  //       isLoading = true;
  //       update();
  //     }

  //     try {
  //       final fresh = await _repo.getFirstPage();
  //       if (fresh.isNotEmpty) _setProducts(fresh);
  //     } catch (e) {
  //       print('❌ loadInitial remote: $e');
  //     } finally {
  //       isLoading = false;
  //       update();
  //     }
  //   } else {
  //     // ✅ Offline: show cache only
  //     isOffline = true;
  //     final cached = _repo.loadFromLocal();
  //     if (cached.isNotEmpty) {
  //       _setProducts(cached);
  //       hasMore = false; // no pagination offline
  //     } else {
  //       isLoading = false;
  //     }
  //     update();
  //   }
  // }

 // product_controller.dart — replace loadInitial() with this:
Future<void> loadInitial() async {
  _offset = 0;
  hasMore = true;

  // Step 1 — show cache instantly (zero delay)
  final cached = _repo.loadFromLocal();
  if (cached.isNotEmpty) {
    _setProducts(cached);
    print('📦 Showing ${cached.length} cached products instantly');
  } else {
    isLoading = true;
    update();
  }

  // Step 2 — fetch fresh from remote (normal async, no isolate)
  if (_online) {
    try {
      final fresh = await _repo.getFirstPage();
      if (fresh.isNotEmpty) _setProducts(fresh);
    } catch (e) {
      print('❌ loadInitial fetch: $e');
    } finally {
      isLoading = false;
      update();
    }
  } else {
    isOffline = true;
    hasMore   = false;
    isLoading = false;
    update();
  }
}
Future<List<ProductModel>> _fetchProducts(ProductRepository repo) =>
    repo.getFirstPage();

  // Silent first-page refresh when coming back online
  // Future<void> _refreshFirstPage() async {
  //   try {
  //     final fresh = await _repo.getFirstPage();
  //     if (fresh.isNotEmpty) {
  //       // Only reset if on first page still
  //       if (_offset <= ProductRepository.pageSize) {
  //         _setProducts(fresh);
  //       }
  //     }
  //   } catch (_) {}
  // }

  // ── LOAD MORE ─────────────────────────────────────────
  // Future<void> loadMore() async {
  //   if (isLoadingMore || !hasMore || selectedCategory != null) return;
  //   if (!_online) { hasMore = false; update(); return; }

  //   isLoadingMore = true;
  //   update();

  //   try {
  //     final page = await _repo.getPage(_offset);

  //     if (page.isEmpty) {
  //       hasMore = false;
  //     } else {
  //       final seen  = allProducts.map((p) => p.id).toSet();
  //       final fresh = page.where((p) => !seen.contains(p.id)).toList();

  //       if (fresh.isNotEmpty) {
  //         allProducts.addAll(fresh);
  //         displayProducts.addAll(fresh);
  //         _offset += fresh.length;
  //         hasMore  = page.length >= ProductRepository.pageSize;
  //         print('✅ +${fresh.length} — total ${allProducts.length}');
  //       } else {
  //         hasMore = false;
  //       }
  //     }
  //   } catch (e) {
  //     print('❌ loadMore: $e');
  //     hasMore = false;
  //   } finally {
  //     isLoadingMore = false;
  //     update();
  //   }
  // }

  Future<void> loadMore() async {
  if (isLoadingMore || !hasMore || selectedCategory != null) return;
  if (!_online) { hasMore = false; update(); return; }

  isLoadingMore = true;
  _isSyncing    = true; // ← block background sync
  update();

  try {
    final page = await _repo.getPage(_offset);

    if (page.isEmpty) {
      hasMore = false;
    } else {
      final seen  = allProducts.map((p) => p.id).toSet();
      final fresh = page.where((p) => !seen.contains(p.id)).toList();

      // if (fresh.isNotEmpty) {
      //   allProducts.addAll(fresh);
      //   displayProducts.addAll(fresh);
      //   _offset += fresh.length;
      //   hasMore  = page.length >= ProductRepository.pageSize;
      //   print('✅ +${fresh.length} — total ${allProducts.length}');
      // } else {
      //   hasMore = false;
      // }
      for (final product in fresh) {
  if (!allProducts.any((e) => e.id == product.id)) {
    allProducts.add(product);

    if (selectedCategory == null) {
      displayProducts.add(product);
    }
  }
}
    }
  } catch (e) {
    print('❌ loadMore: $e');
    hasMore = false;
  } finally {
    isLoadingMore = false;
    _isSyncing    = false; // ← allow sync again
    update();
  }
}

// Update _refreshFirstPage() — skip if paginating:
Future<void> _refreshFirstPage() async {
  if (_isSyncing) return; // ← don't run during loadMore
  try {
    final fresh = await _repo.getFirstPage();
    if (fresh.isNotEmpty && _offset <= ProductRepository.pageSize) {
      _setProducts(fresh);
    }
  } catch (_) {}
}



  // ── CATEGORY FILTER ───────────────────────────────────
  Future<void> filterByCategory(CategoryModel category) async {
    if (selectedCategory?.id == category.id) { clearFilter(); return; }

    selectedCategory = category;
    isLoading        = true;
    displayProducts  = allProducts
        .where((p) => p.categoryId == category.id)
        .toList();
    update();

    if (_online) {
      final remote = await _repo.getByCategory(category.id);
      if (remote.isNotEmpty) displayProducts = remote;
    }

    isLoading = false;
    update();
  }

  void clearFilter() {
    selectedCategory = null;
    displayProducts  = allProducts;
    update();
  }

  // ── HELPERS ───────────────────────────────────────────
  // void _setProducts(List<ProductModel> products) {
  //   allProducts     = products;
  //   displayProducts = products;
  //   _offset         = products.length;
  //   hasMore         = products.length >= ProductRepository.pageSize;
  //   update();
  // }

  void _setProducts(List<ProductModel> products) {
  allProducts = List<ProductModel>.from(products);
  displayProducts = List<ProductModel>.from(products);

  _offset = allProducts.length;
  hasMore = allProducts.length >= ProductRepository.pageSize;

  update();
}

  List<ProductModel> get featuredProducts =>
      allProducts.where((p) => p.isFeatured).toList();

  bool get hasProducts => allProducts.isNotEmpty;

  void initializeProduct(String productId) {
    if (currentProductId == productId) return;
    currentProductId = productId;
    quantity         = 1;
    currentImage     = 0;
    update();
  }

  Future<void> searchProducts(String query) async {
  currentQuery = query;

  if (query.trim().isEmpty) {
    // Back to normal — clear search
    isSearching   = false;
    searchResults = [];
    update();
    return;
  }

  isSearching     = true;
  isSearchLoading = true;
  update();

  try {
    if (_connectivity.isOnline.value) {
      // Online — search Appwrite (finds ALL products across all pages)
      searchResults = await _repo.searchProducts(query.trim());
    } else {
      // Offline — search Hive cache only
      searchResults = _repo.loadFromLocal()
          .where((p) =>
              p.name.toLowerCase().contains(query.toLowerCase()) ||
              p.description.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }
  } catch (e) {
    // Fallback to local
    searchResults = _repo.loadFromLocal()
        .where((p) =>
            p.name.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  isSearchLoading = false;
  update();
}

void clearSearch() {
  currentQuery  = '';
  searchResults = [];
  isSearching   = false;
  update();
}


// lib/controllers/product_controller.dart
Future<List<ProductModel>> searchFromAppwrite(String query) async {
  try {
    return await _repo.searchProducts(query);
  } catch (e) {
    print('❌ searchFromAppwrite: $e');
    // Fallback to local
    final lower = query.toLowerCase();
    return allProducts
        .where((p) => p.name.toLowerCase().contains(lower))
        .toList();
  }
}

Future<void> applySortFromServer(String sort) async {
  activeSort = sort;

  if (sort == 'default') {
    // Back to normal paginated view
    sortedResults = [];
    isSortLoading = false;
    update();
    return;
  }

  isSortLoading = true;
  update();

  try {
    switch (sort) {
      case 'price_asc':
        sortedResults = await _repo.getAllByPriceAsc();
        break;
      case 'price_desc':
        sortedResults = await _repo.getAllByPriceDesc();
        break;
      case 'name':
        sortedResults = await _repo.getAllByName();
        break;
    }
  } catch (e) {
    print('❌ applySortFromServer: $e');
    // Fallback — sort local cache
    sortedResults = List.from(allProducts);
    switch (sort) {
      case 'price_asc':
        sortedResults.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'price_desc':
        sortedResults.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'name':
        sortedResults.sort((a, b) => a.name.compareTo(b.name));
        break;
    }
  }

  isSortLoading = false;
  update();
}

// void clearSort() {
//   activeSort    = 'default';
//   sortedResults = [];
//   update();
// }

void clearSortSilent() {
  activeSort    = 'default';
  sortedResults = [];
  // NO update()
}

  void increaseQuantity() { quantity++; update(); }
  void decreaseQuantity() { if (quantity > 1) { quantity--; update(); } }
  void changeImage(int i) { currentImage = i; update(); }
  void resetQuantity()    { quantity = 1; update(); }
}