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













// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/controllers/language_controller.dart';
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
//   List<ProductModel> searchResults  = [];
// bool isSearching                  = false;
// bool isSearchLoading              = false;
// String currentQuery               = '';

//   bool isLoading     = false;
//   bool isLoadingMore = false;
//   bool hasMore       = true;
//   bool isOffline     = false;
//   int  _offset       = 0;

//   // detail state
//   int    quantity         = 1;
//   int    currentImage     = 0;
//   String currentProductId = '';
//   List<ProductModel> sortedResults   = [];
//   List<ProductModel> allFeaturedProducts = [];
// bool isSortLoading                 = false;
// String activeSort                  = 'default';
// bool _isSyncing = false;
// // Add to ProductController
// bool get isOnline => _online;
  

//   bool get _online => _connectivity.isOnline.value;

//   @override
//   void onInit() {
//     super.onInit();
//     ever(_connectivity.isOnline, _onConnectivityChanged);
//     loadInitial();
//     loadAllFeaturedProducts(); 
//   }



// void _onConnectivityChanged(bool online) {
//   if (!online) { isOffline = true; update(); return; }
//   isOffline = false;
//   if (allProducts.isEmpty) {
//     loadInitial();
//   } else if (!_isSyncing) {
//     // Only refresh if not mid-pagination
//      if (allFeaturedProducts.isEmpty || _online) {
//     loadAllFeaturedProducts(); // ← ADD THIS
//   }
//     _refreshFirstPage();
//   }
// }
  

  


//  // product_controller.dart — replace loadInitial() with this:
// Future<void> loadInitial() async {
//   _offset = 0;
//   hasMore = true;

//   // Step 1 — show cache instantly (zero delay)
//   final cached = _repo.loadFromLocal();
//   if (cached.isNotEmpty) {
//     _setProducts(cached);
//     print('📦 Showing ${cached.length} cached products instantly');
//   } else {
//     isLoading = true;
//     update();
//   }

//   // Step 2 — fetch fresh from remote (normal async, no isolate)
//   if (_online) {
//     try {
//       final fresh = await _repo.getFirstPage();
//       if (fresh.isNotEmpty) _setProducts(fresh);
//     } catch (e) {
//       print('❌ loadInitial fetch: $e');
//     } finally {
//       isLoading = false;
//       update();
//     }
//   } else {
//     isOffline = true;
//     hasMore   = false;
//     isLoading = false;
//     update();
//   }
// }

// Future<void> loadAllFeaturedProducts() async {
//   try {
//     // First check cache
//     final cached = _repo.loadFromLocal();
//     final cachedFeatured = cached.where((p) => p.isFeatured).toList();
    
//     if (cachedFeatured.isNotEmpty) {
//       allFeaturedProducts = cachedFeatured;
//       update();
//     }

//     // Then fetch from server if online
//     if (_online) {
//       final fresh = await _repo.getAllFeaturedProducts();
//       if (fresh.isNotEmpty) {
//         allFeaturedProducts = fresh;
//         update();
//       }
//     }
//   } catch (e) {
//     print('❌ loadAllFeaturedProducts: $e');
//     // Fallback: extract from allProducts
//     allFeaturedProducts = allProducts.where((p) => p.isFeatured).toList();
//     update();
//   }
  
// }



// // Add this method to ProductController (keep everything else as is)

// // ── CATEGORY PAGINATION (NEW) ──────────────────────────
// Future<List<ProductModel>> fetchCategoryProducts(String categoryId, {int offset = 0}) async {
//   try {
//     if (_online) {
//       // Use the new category pagination method
//       final products = await _repo.getCategoryProductsPage(categoryId, offset);
//       if (products.isNotEmpty) {
//         return products;
//       }
//     }
    
//     // Fallback to local cache
//     final localProducts = _repo.loadFromLocal()
//         .where((p) => p.categoryId == categoryId)
//         .skip(offset)
//         .take(ProductRepository.pageSize)
//         .toList();
    
//     return localProducts;
//   } catch (e) {
//     print('❌ fetchCategoryProducts error: $e');
//     return _repo.loadFromLocal()
//         .where((p) => p.categoryId == categoryId)
//         .skip(offset)
//         .take(ProductRepository.pageSize)
//         .toList();
//   }
// }






// Future<List<ProductModel>> _fetchProducts(ProductRepository repo) =>
//     repo.getFirstPage();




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
//       final seen = allProducts.map((p) => p.id).toSet();
//       final fresh = page.where((p) => !seen.contains(p.id)).toList();

//       for (final product in fresh) {
//         allProducts.add(product);
//         if (selectedCategory == null) {
//           displayProducts.add(product);
//         }
//         // ← ADD THIS: Check if new product is featured
//         if (product.isFeatured && !allFeaturedProducts.any((p) => p.id == product.id)) {
//           allFeaturedProducts.add(product);
//         }
//       }
      
//       _offset += fresh.length;
//       hasMore = page.length >= ProductRepository.pageSize;
//       update();
//     }
//   } catch (e) {
//     print('❌ loadMore: $e');
//     hasMore = false;
//   } finally {
//     isLoadingMore = false;
//     update();
//   }
// }

// // Update _refreshFirstPage() — skip if paginating:
// Future<void> _refreshFirstPage() async {
//   if (_isSyncing) return; // ← don't run during loadMore
//   try {
//     final fresh = await _repo.getFirstPage();
//     if (fresh.isNotEmpty && _offset <= ProductRepository.pageSize) {
//       _setProducts(fresh);
//     }
//   } catch (_) {}
// }



//   // ── CATEGORY FILTER ───────────────────────────────────
//   Future<void> filterByCategory(CategoryModel category) async {
//     if (selectedCategory?.id == category.id) { clearFilter(); return; }

//     selectedCategory = category;
//     isLoading        = true;
//     displayProducts  = allProducts
//         .where((p) => p.categoryId == category.id)
//         .toList();
//     update();

//     if (_online) {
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



// Future<List<ProductModel>> getServiceProducts(String categoryId) async {
//   try {
//     // First use products already loaded in memory.
//     final localProducts = allProducts
//         .where((p) => p.categoryId == categoryId)
//         .toList();

//     if (localProducts.isNotEmpty) {
//       return localProducts;
//     }

//     // If not loaded yet, get them directly from Appwrite.
//     final products = await _repo.getByCategory(categoryId);

//     return products;
//   } catch (e) {
//     debugPrint(
//       '❌ getServiceProducts($categoryId): $e',
//     );

//     return [];
//   }
// }
 

//   void _setProducts(List<ProductModel> products) {
//   allProducts = List<ProductModel>.from(products);
//   displayProducts = List<ProductModel>.from(products);

//   _offset = allProducts.length;
//   hasMore = allProducts.length >= ProductRepository.pageSize;

//   update();
// }

//   // List<ProductModel> get featuredProducts =>
//   //     allProducts.where((p) => p.isFeatured).toList();

//   List<ProductModel> get featuredProducts {
//   // Return all featured products (not just first page)
//   if (allFeaturedProducts.isNotEmpty) {
//     return allFeaturedProducts;
//   }
//   // Fallback to allProducts
//   return allProducts.where((p) => p.isFeatured).toList();
// }

//   bool get hasProducts => allProducts.isNotEmpty;

//   void initializeProduct(String productId) {
//     if (currentProductId == productId) return;
//     currentProductId = productId;
//     quantity         = 1;
//     currentImage     = 0;
//     update();
//   }

// Future<void> searchProducts(String query) async {
//   currentQuery = query;

//   if (query.trim().isEmpty) {
//     isSearching = false;
//     searchResults = [];
//     isSearchLoading = false;
//     update();
//     return;
//   }

//   isSearching = true;
//   isSearchLoading = true;
//   update();

//   try {
//     // Search from repository (which now searches ALL products)
//     searchResults = await _repo.searchProducts(query.trim());
//     debugPrint('🔍 Search results: ${searchResults.length}');
    
//     // If still empty, fallback to local in-memory
//     if (searchResults.isEmpty) {
//       final lower = query.trim().toLowerCase();
//       searchResults = allProducts.where((p) =>
//           p.name.toLowerCase().contains(lower) ||
//           p.nameUr.contains(query.trim()) ||
//           p.description.toLowerCase().contains(lower) ||
//           p.descriptionUr.contains(query.trim())).toList();
//       debugPrint('📦 Fallback in-memory results: ${searchResults.length}');
//     }
//   } catch (e) {
//     debugPrint('❌ searchProducts error: $e');
//     final lower = query.trim().toLowerCase();
//     searchResults = allProducts.where((p) =>
//         p.name.toLowerCase().contains(lower) ||
//         p.nameUr.contains(query.trim())).toList();
//   }

//   isSearchLoading = false;
//   update();
// }

// // Helper to detect if text contains Urdu characters
// bool _isUrduText(String text) {
//   // Urdu Unicode range: 0600-06FF
//   final urduRegex = RegExp(r'[\u0600-\u06FF]');
//   return urduRegex.hasMatch(text);
// }

// void clearSearch() {
//   currentQuery  = '';
//   searchResults = [];
//   isSearching   = false;
//   update();
// }


// // lib/controllers/product_controller.dart
// Future<List<ProductModel>> searchFromAppwrite(String query) async {
//   try {
//     return await _repo.searchProducts(query);
//   } catch (e) {
//     print('❌ searchFromAppwrite: $e');
//     // Fallback to local
//     final lower = query.toLowerCase();
//     return allProducts
//         .where((p) => p.name.toLowerCase().contains(lower))
//         .toList();
//   }
// }

// Future<void> applySortFromServer(String sort) async {
//   activeSort = sort;

//   if (sort == 'default') {
//     // Back to normal paginated view
//     sortedResults = [];
//     isSortLoading = false;
//     update();
//     return;
//   }

//   isSortLoading = true;
//   update();

//   try {
//     switch (sort) {
//       case 'price_asc':
//         sortedResults = await _repo.getAllByPriceAsc();
//         break;
//       case 'price_desc':
//         sortedResults = await _repo.getAllByPriceDesc();
//         break;
//       case 'name':
//         sortedResults = await _repo.getAllByName();
//         break;
//     }
//   } catch (e) {
//     print('❌ applySortFromServer: $e');
//     // Fallback — sort local cache
//     sortedResults = List.from(allProducts);
//     switch (sort) {
//       case 'price_asc':
//         sortedResults.sort((a, b) => a.price.compareTo(b.price));
//         break;
//       case 'price_desc':
//         sortedResults.sort((a, b) => b.price.compareTo(a.price));
//         break;
//       case 'name':
//         sortedResults.sort((a, b) => a.name.compareTo(b.name));
//         break;
//     }
//   }

//   isSortLoading = false;
//   update();
// }

// // void clearSort() {
// //   activeSort    = 'default';
// //   sortedResults = [];
// //   update();
// // }

// void clearSortSilent() {
//   activeSort    = 'default';
//   sortedResults = [];
//   // NO update()
// }

//   void increaseQuantity() { quantity++; update(); }
//   void decreaseQuantity() { if (quantity > 1) { quantity--; update(); } }
//   void changeImage(int i) { currentImage = i; update(); }
//   void resetQuantity()    { quantity = 1; update(); }
// }










import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:grocery_app/controllers/language_controller.dart';
import 'package:grocery_app/core/services/connectivity_service.dart';
import 'package:grocery_app/data/models/category_model.dart';
import 'package:grocery_app/data/models/product_model.dart';
import 'package:grocery_app/data/reposetories/product_repository.dart';

class ProductController extends GetxController {
  final ProductRepository _repo;
  final ConnectivityService _connectivity;

  ProductController(
    this._repo,
    this._connectivity,
  );

  // ============================================================
  // PRODUCTS
  // ============================================================

  List<ProductModel> allProducts = [];

  List<ProductModel> displayProducts = [];

  CategoryModel? selectedCategory;

  // ============================================================
  // SEARCH
  // ============================================================

  List<ProductModel> searchResults = [];

  bool isSearching = false;
  bool isSearchLoading = false;

  String currentQuery = '';

  Timer? _searchDebounce;

  // Used to prevent an old search response from replacing
  // a newer search response.
  int _searchRequestId = 0;

  // ============================================================
  // NORMAL PRODUCT PAGINATION
  // ============================================================

  bool isLoading = false;
  bool isLoadingMore = false;

  bool hasMore = true;

  bool isOffline = false;

  int _offset = 0;

  // ============================================================
  // CATEGORY PAGINATION
  // ============================================================

  int _categoryOffset = 0;

  bool isCategoryLoadingMore = false;

  bool get isCategoryActive => selectedCategory != null;

  // ============================================================
  // SORTING
  // ============================================================

  List<ProductModel> sortedResults = [];

  bool isSortLoading = false;

  String activeSort = 'default';

  int _sortOffset = 0;

  bool hasMoreSorted = true;

  bool isSortedLoadingMore = false;

  // ============================================================
  // FEATURED
  // ============================================================

  List<ProductModel> allFeaturedProducts = [];

  // ============================================================
  // PRODUCT DETAIL STATE
  // ============================================================

  int quantity = 1;

  int currentImage = 0;

  String currentProductId = '';



  final RxString selectedBrand = ''.obs;         // current filter
final RxMap<String, String> availableBrands = <String, String>{}.obs;
final RxBool isBrandsLoading = false.obs;
final RxBool isFilteredLoading = false.obs;
final RxList<ProductModel> filteredProducts = <ProductModel>[].obs;
int _filteredOffset = 0;
bool _filteredHasMore = true;

  // ============================================================
  // OTHER STATE
  // ============================================================

  bool _isSyncing = false;

  bool get isOnline => _online;

  bool get _online => _connectivity.isOnline.value;

  // ============================================================
  // INIT
  // ============================================================

  @override
  void onInit() {
    super.onInit();

    ever(
      _connectivity.isOnline,
      _onConnectivityChanged,
    );

    loadInitial();

    loadAllFeaturedProducts();
  }

  @override
  void onClose() {
    _searchDebounce?.cancel();
    super.onClose();
  }

  // ============================================================
  // CONNECTIVITY
  // ============================================================

  void _onConnectivityChanged(bool online) {
    if (!online) {
      isOffline = true;
      update();
      return;
    }

    isOffline = false;

    if (allProducts.isEmpty) {
      loadInitial();
    } else if (!_isSyncing) {
      // Refresh only when necessary.
      _refreshFirstPage();

      // Refresh featured products when coming online.
      if (allFeaturedProducts.isEmpty) {
        loadAllFeaturedProducts();
      }
    }
  }

  // ============================================================
  // INITIAL LOAD
  // ============================================================

  Future<void> loadInitial() async {
    _offset = 0;
    hasMore = true;

    // Reset normal product state.
    selectedCategory = null;

    // Don't allow an old sort to affect normal pagination.
    activeSort = 'default';
    sortedResults = [];
    _sortOffset = 0;
    hasMoreSorted = true;

    // ----------------------------------------------------------
    // STEP 1: SHOW LOCAL CACHE IMMEDIATELY
    // ----------------------------------------------------------

    final cached = _repo.loadFromLocal();

    if (cached.isNotEmpty) {
      _setProducts(cached);

      debugPrint(
        '📦 Showing ${cached.length} cached products instantly',
      );
    } else {
      isLoading = true;
      update();
    }

    // ----------------------------------------------------------
    // STEP 2: FETCH FIRST REMOTE PAGE
    // ----------------------------------------------------------

    if (_online) {
      try {
        final fresh = await _repo.getFirstPage();

        if (fresh.isNotEmpty) {
          _setProducts(fresh);
        }
      } catch (e) {
        debugPrint(
          '❌ loadInitial fetch: $e',
        );
      } finally {
        isLoading = false;
        update();
      }
    } else {
      isOffline = true;

      // If we have cached products, allow the user to browse them.
      hasMore = false;

      isLoading = false;

      update();
    }
  }


  Future<void> _refreshFirstPage() async {
  // Don't refresh while another sync is already running.
  if (_isSyncing) return;

  // Don't replace the current list while user is viewing
  // category or sorted results.
  if (selectedCategory != null || activeSort != 'default') return;

  try {
    _isSyncing = true;

    final fresh = await _repo.getFirstPage();

    if (fresh.isNotEmpty) {
      _setProducts(fresh);
    }
  } catch (e) {
    debugPrint('❌ _refreshFirstPage error: $e');
  } finally {
    _isSyncing = false;
  }
}

  // ============================================================
  // FEATURED PRODUCTS
  // ============================================================

  Future<void> loadAllFeaturedProducts() async {
    try {
      // --------------------------------------------------------
      // FIRST: USE LOCAL CACHE
      // --------------------------------------------------------

      final cached = _repo.loadFromLocal();

      final cachedFeatured = cached
          .where((p) => p.isFeatured)
          .toList();

      if (cachedFeatured.isNotEmpty) {
        allFeaturedProducts = cachedFeatured;

        update();
      }

      // --------------------------------------------------------
      // SECOND: GET FRESH FEATURED PRODUCTS
      // --------------------------------------------------------

      if (_online) {
        final fresh =
            await _repo.getAllFeaturedProducts();

        if (fresh.isNotEmpty) {
          allFeaturedProducts = fresh;

          update();
        }
      }
    } catch (e) {
      debugPrint(
        '❌ loadAllFeaturedProducts: $e',
      );

      // Safe fallback.
      allFeaturedProducts = allProducts
          .where((p) => p.isFeatured)
          .toList();

      update();
    }
  }

  // ============================================================
  // NORMAL + CATEGORY + SORT PAGINATION
  // ============================================================

  /// Your existing UI can continue calling:
  ///
  /// controller.loadMore()
  ///
  /// This method now automatically knows whether it should load:
  ///
  /// 1. Normal products
  /// 2. Category products
  /// 3. Sorted products
  Future<void> loadMore() async {
    // ----------------------------------------------------------
    // SORTED MODE
    // ----------------------------------------------------------

    if (activeSort != 'default') {
      await loadMoreSorted();

      return;
    }

    // ----------------------------------------------------------
    // CATEGORY MODE
    // ----------------------------------------------------------

    if (selectedCategory != null) {
      await loadMoreCategory();

      return;
    }

    // ----------------------------------------------------------
    // NORMAL ALL PRODUCTS MODE
    // ----------------------------------------------------------

    await loadMoreProducts();
  }

  // ============================================================
  // NORMAL ALL PRODUCTS PAGINATION
  // ============================================================

  Future<void> loadMoreProducts() async {
    if (isLoadingMore ||
        !hasMore ||
        selectedCategory != null ||
        activeSort != 'default') {
      return;
    }

    if (!_online) {
      hasMore = false;

      update();

      return;
    }

    isLoadingMore = true;

    update();

    try {
      final page = await _repo.getPage(
        _offset,
      );

      // No more products.
      if (page.isEmpty) {
        hasMore = false;

        return;
      }

      // Prevent duplicates.
      final seenIds = allProducts
          .map((p) => p.id)
          .toSet();

      final fresh = page
          .where(
            (p) => !seenIds.contains(p.id),
          )
          .toList();

      if (fresh.isEmpty) {
        hasMore = false;

        return;
      }

      // Add to main list.
      allProducts.addAll(fresh);

      // Add to current display.
      displayProducts.addAll(fresh);

      // Add newly discovered featured products.
      for (final product in fresh) {
        if (product.isFeatured &&
            !allFeaturedProducts.any(
              (p) => p.id == product.id,
            )) {
          allFeaturedProducts.add(product);
        }
      }

      _offset += fresh.length;

      hasMore =
          page.length >= ProductRepository.pageSize;

      debugPrint(
        '📦 Loaded next page: '
        '${fresh.length} products '
        '| total=${allProducts.length}',
      );
    } catch (e) {
      debugPrint(
        '❌ loadMoreProducts: $e',
      );
    } finally {
      isLoadingMore = false;

      update();
    }
  }

  // ============================================================
  // CATEGORY PAGINATION
  // ============================================================

  Future<List<ProductModel>> fetchCategoryProducts(
    String categoryId, {
    int offset = 0,
  }) async {
    try {
      if (_online) {
        final products =
            await _repo.getCategoryProductsPage(
          categoryId,
          offset,
        );

        if (products.isNotEmpty) {
          return products;
        }
      }

      // --------------------------------------------------------
      // OFFLINE FALLBACK
      // --------------------------------------------------------

      final localProducts = _repo
          .loadFromLocal()
          .where(
            (p) => p.categoryId == categoryId,
          )
          .skip(offset)
          .take(
            ProductRepository.pageSize,
          )
          .toList();

      return localProducts;
    } catch (e) {
      debugPrint(
        '❌ fetchCategoryProducts error: $e',
      );

      return _repo
          .loadFromLocal()
          .where(
            (p) => p.categoryId == categoryId,
          )
          .skip(offset)
          .take(
            ProductRepository.pageSize,
          )
          .toList();
    }
  }

  // ============================================================
  // LOAD MORE CATEGORY
  // ============================================================

  Future<void> loadMoreCategory() async {
    if (selectedCategory == null) {
      return;
    }

    if (isCategoryLoadingMore ||
        !hasMore) {
      return;
    }

    if (!_online) {
      hasMore = false;

      update();

      return;
    }

    isCategoryLoadingMore = true;

    update();

    try {
      final categoryId =
          selectedCategory!.id;

      final page =
          await _repo.getCategoryProductsPage(
        categoryId,
        _categoryOffset,
      );

      if (page.isEmpty) {
        hasMore = false;

        return;
      }

      // Prevent duplicates.
      final existingIds = displayProducts
          .map((p) => p.id)
          .toSet();

      final fresh = page
          .where(
            (p) => !existingIds.contains(p.id),
          )
          .toList();

      if (fresh.isEmpty) {
        hasMore = false;

        return;
      }

      displayProducts.addAll(fresh);

      _categoryOffset += fresh.length;

      hasMore =
          page.length >= ProductRepository.pageSize;

      debugPrint(
        '📂 Category loaded: '
        '${fresh.length} '
        '| category total=${displayProducts.length}',
      );
    } catch (e) {
      debugPrint(
        '❌ loadMoreCategory: $e',
      );
    } finally {
      isCategoryLoadingMore = false;

      update();
    }
  }

  // ============================================================
  // CATEGORY FILTER
  // ============================================================

  Future<void> filterByCategory(
    CategoryModel category,
  ) async {
    // Tapping same category again clears it.
    if (selectedCategory?.id == category.id) {
      clearFilter();

      return;
    }

    // ----------------------------------------------------------
    // RESET CATEGORY STATE
    // ----------------------------------------------------------

    selectedCategory = category;

    _categoryOffset = 0;

    hasMore = true;

    isLoading = true;

    // Clear previous sorted state.
    activeSort = 'default';

    sortedResults = [];

    _sortOffset = 0;

    hasMoreSorted = true;

    // ----------------------------------------------------------
    // SHOW LOCAL PRODUCTS FIRST
    // ----------------------------------------------------------

    displayProducts = allProducts
        .where(
          (p) => p.categoryId == category.id,
        )
        .take(
          ProductRepository.pageSize,
        )
        .toList();

    _categoryOffset = displayProducts.length;

    if (displayProducts.isNotEmpty) {
      hasMore =
          displayProducts.length >=
              ProductRepository.pageSize;

      update();
    } else {
      update();
    }

    // ----------------------------------------------------------
    // FETCH FRESH FIRST CATEGORY PAGE
    // ----------------------------------------------------------

    if (_online) {
      try {
        final remote =
            await _repo.getCategoryProductsPage(
          category.id,
          0,
        );

        if (remote.isNotEmpty) {
          displayProducts =
              List<ProductModel>.from(remote);

          _categoryOffset =
              remote.length;

          hasMore =
              remote.length >=
                  ProductRepository.pageSize;
        } else {
          hasMore = false;
        }
      } catch (e) {
        debugPrint(
          '❌ filterByCategory error: $e',
        );
      }
    }

    isLoading = false;

    update();
  }




  /// Call when entering a category screen.
Future<void> initCategoryFilters(String categoryId) async {
  selectedBrand.value = '';
  availableBrands.clear();
  isBrandsLoading.value = true;

  try {
    final brands = await _repo.getBrandsForCategory(categoryId);
    availableBrands.assignAll(brands);
  } finally {
    isBrandsLoading.value = false;
  }
}
String displayBrand(String englishKey, bool isUrdu) {
  final ur = availableBrands[englishKey] ?? '';
  return isUrdu && ur.isNotEmpty ? ur : englishKey;
}

/// Change brand filter → reload products.
Future<void> applyBrandFilter({
  required String categoryId,
  required String brand,                       // '' = clear
}) async {
  selectedBrand.value = brand;
  _filteredOffset = 0;
  _filteredHasMore = true;
  filteredProducts.clear();
  isFilteredLoading.value = true;

  try {
    final page = await _repo.getCategoryProductsFiltered(
      categoryId: categoryId,
      brand: brand,
      offset: 0,
    );

    filteredProducts.assignAll(page);
    _filteredOffset = page.length;
    _filteredHasMore = page.length >= ProductRepository.pageSize;
  } finally {
    isFilteredLoading.value = false;
  }
}

Future<void> loadMoreFiltered(String categoryId) async {
  if (!_filteredHasMore || isFilteredLoading.value) return;

  isFilteredLoading.value = true;
  try {
    final page = await _repo.getCategoryProductsFiltered(
      categoryId: categoryId,
      brand: selectedBrand.value,
      offset: _filteredOffset,
    );

    if (page.isEmpty) {
      _filteredHasMore = false;
    } else {
      filteredProducts.addAll(page);
      _filteredOffset += page.length;
      _filteredHasMore = page.length >= ProductRepository.pageSize;
    }
  } finally {
    isFilteredLoading.value = false;
  }
}

bool get hasFilteredMore => _filteredHasMore;

  // ============================================================
  // CLEAR CATEGORY
  // ============================================================

  void clearFilter() {
    selectedCategory = null;

    _categoryOffset = 0;

    // Return to normal product list.
    displayProducts =
        List<ProductModel>.from(allProducts);

    _offset = allProducts.length;

    hasMore = true;

    activeSort = 'default';

    sortedResults = [];

    _sortOffset = 0;

    hasMoreSorted = true;

    update();
  }

  // ============================================================
  // SERVICE PRODUCTS
  // ============================================================

  Future<List<ProductModel>> getServiceProducts(
    String categoryId,
  ) async {
    try {
      // First use products already loaded in memory.
      final localProducts = allProducts
          .where(
            (p) => p.categoryId == categoryId,
          )
          .toList();

      if (localProducts.isNotEmpty) {
        return localProducts;
      }

      // If not loaded yet, get first category page.
      final products =
          await _repo.getCategoryProductsPage(
        categoryId,
        0,
      );

      return products;
    } catch (e) {
      debugPrint(
        '❌ getServiceProducts($categoryId): $e',
      );

      return [];
    }
  }

  // ============================================================
  // PRODUCT SETTER
  // ============================================================

  void _setProducts(
    List<ProductModel> products,
  ) {
    allProducts =
        List<ProductModel>.from(products);

    displayProducts =
        List<ProductModel>.from(products);

    _offset = allProducts.length;

    hasMore =
        allProducts.length >=
            ProductRepository.pageSize;

    update();
  }

  // ============================================================
  // FEATURED GETTER
  // ============================================================

  List<ProductModel> get featuredProducts {
    if (allFeaturedProducts.isNotEmpty) {
      return allFeaturedProducts;
    }

    return allProducts
        .where(
          (p) => p.isFeatured,
        )
        .toList();
  }

  // ============================================================
  // PRODUCT STATE
  // ============================================================

  bool get hasProducts =>
      allProducts.isNotEmpty;

  // ============================================================
  // PRODUCT DETAIL
  // ============================================================

  void initializeProduct(
    String productId,
  ) {
    if (currentProductId == productId) {
      return;
    }

    currentProductId = productId;

    quantity = 1;

    currentImage = 0;

    update();
  }

  // ============================================================
  // SEARCH - MAIN METHOD
  // ============================================================

  /// Search with debounce.
  ///
  /// This protects Appwrite when the user types:
  ///
  /// m
  /// mi
  /// mil
  /// milk
  ///
  /// Instead of immediately making an Appwrite request for
  /// every keystroke, we wait 400ms.
  Future<void> searchProducts(
    String query,
  ) async {
    currentQuery = query;

    // Cancel previous pending search.
    _searchDebounce?.cancel();

    final trimmed = query.trim();

    // ----------------------------------------------------------
    // EMPTY SEARCH
    // ----------------------------------------------------------

    if (trimmed.isEmpty) {
      _searchRequestId++;

      isSearching = false;

      searchResults = [];

      isSearchLoading = false;

      update();

      return;
    }

    // ----------------------------------------------------------
    // SEARCH STATE
    // ----------------------------------------------------------

    isSearching = true;

    isSearchLoading = true;

    update();

    // Unique ID for this search.
    final requestId = ++_searchRequestId;

    // ----------------------------------------------------------
    // DEBOUNCE
    // ----------------------------------------------------------

    final completer = Completer<void>();

    _searchDebounce = Timer(
      const Duration(milliseconds: 400),
      () async {
        try {
          // If another search happened, don't continue.
          if (requestId != _searchRequestId) {
            completer.complete();

            return;
          }

          final results =
              await _repo.searchProducts(trimmed);

          // Ignore old result.
          if (requestId != _searchRequestId) {
            completer.complete();

            return;
          }

          searchResults = results;

          debugPrint(
            '🔍 Search "$trimmed": '
            '${searchResults.length} results',
          );

          // ----------------------------------------------------
          // LOCAL FALLBACK
          // ----------------------------------------------------

          if (searchResults.isEmpty) {
            final lower =
                trimmed.toLowerCase();

            searchResults = allProducts
                .where(
                  (p) =>
                      p.name
                          .toLowerCase()
                          .contains(lower) ||
                      p.nameUr
                          .contains(trimmed) ||
                      p.description
                          .toLowerCase()
                          .contains(lower) ||
                      p.descriptionUr
                          .contains(trimmed),
                )
                .toList();
          }
        } catch (e) {
          debugPrint(
            '❌ searchProducts error: $e',
          );

          // Ignore result if it is from an old search.
          if (requestId != _searchRequestId) {
            completer.complete();

            return;
          }

          final lower =
              trimmed.toLowerCase();

          searchResults = allProducts
              .where(
                (p) =>
                    p.name
                        .toLowerCase()
                        .contains(lower) ||
                    p.nameUr.contains(trimmed) ||
                    p.description
                        .toLowerCase()
                        .contains(lower) ||
                    p.descriptionUr
                        .contains(trimmed),
              )
              .toList();
        }

        // ------------------------------------------------------
        // FINISH
        // ------------------------------------------------------

        if (requestId == _searchRequestId) {
          isSearchLoading = false;

          update();
        }

        if (!completer.isCompleted) {
          completer.complete();
        }
      },
    );

    await completer.future;
  }

  // ============================================================
  // DIRECT APPWRITE SEARCH
  // ============================================================

  /// Kept for your existing HomeView code.
  ///
  /// This method directly returns results and does not alter
  /// searchResults.
  Future<List<ProductModel>> searchFromAppwrite(
    String query,
  ) async {
    final trimmed = query.trim();

    if (trimmed.isEmpty) {
      return [];
    }

    try {
      final results =
          await _repo.searchProducts(trimmed);

      return results;
    } catch (e) {
      debugPrint(
        '❌ searchFromAppwrite: $e',
      );

      // Safe local fallback.
      final lower =
          trimmed.toLowerCase();

      return allProducts
          .where(
            (p) =>
                p.name
                    .toLowerCase()
                    .contains(lower) ||
                p.nameUr.contains(trimmed) ||
                p.description
                    .toLowerCase()
                    .contains(lower) ||
                p.descriptionUr
                    .contains(trimmed),
          )
          .toList();
    }
  }

  // ============================================================
  // CLEAR SEARCH
  // ============================================================

  void clearSearch() {
    _searchDebounce?.cancel();

    _searchRequestId++;

    currentQuery = '';

    searchResults = [];

    isSearching = false;

    isSearchLoading = false;

    update();
  }

  // ============================================================
  // SORT
  // ============================================================

  /// Server-side sorting with pagination.
  ///
  /// First request returns only 10 products.
  ///
  /// loadMore() will automatically load the next 10.
  Future<void> applySortFromServer(
    String sort,
  ) async {
    activeSort = sort;

    // ----------------------------------------------------------
    // DEFAULT
    // ----------------------------------------------------------

    if (sort == 'default') {
      sortedResults = [];

      _sortOffset = 0;

      hasMoreSorted = true;

      isSortLoading = false;

      update();

      return;
    }

    // ----------------------------------------------------------
    // RESET SORT PAGINATION
    // ----------------------------------------------------------

    _sortOffset = 0;

    hasMoreSorted = true;

    sortedResults = [];

    isSortLoading = true;

    update();

    try {
      final page =
          await _getSortedPage(
        sort,
        0,
      );

      // If user changed sort while request was running,
      // don't overwrite the new state.
      if (activeSort != sort) {
        return;
      }

      sortedResults =
          List<ProductModel>.from(page);

      _sortOffset = page.length;

      hasMoreSorted =
          page.length >=
              ProductRepository.sortPageSize;

      debugPrint(
        '🔃 Sort "$sort": '
        '${sortedResults.length} products loaded',
      );
    } catch (e) {
      debugPrint(
        '❌ applySortFromServer: $e',
      );

      // --------------------------------------------------------
      // OFFLINE FALLBACK
      // --------------------------------------------------------

      sortedResults =
          List<ProductModel>.from(allProducts);

      _sortLocalList(
        sortedResults,
        sort,
      );

      hasMoreSorted = false;
    }

    isSortLoading = false;

    update();
  }

  // ============================================================
  // SORT PAGE REQUEST
  // ============================================================

  Future<List<ProductModel>> _getSortedPage(
    String sort,
    int offset,
  ) async {
    switch (sort) {
      case 'price_asc':
        return _repo.getPriceAscPage(
          offset: offset,
        );

      case 'price_desc':
        return _repo.getPriceDescPage(
          offset: offset,
        );

      case 'name':
        return _repo.getNamePage(
          offset: offset,
        );

      default:
        return [];
    }
  }

  // ============================================================
  // LOAD MORE SORTED
  // ============================================================

  Future<void> loadMoreSorted() async {
    if (activeSort == 'default') {
      return;
    }

    if (isSortedLoadingMore ||
        !hasMoreSorted) {
      return;
    }

    if (!_online) {
      hasMoreSorted = false;

      update();

      return;
    }

    isSortedLoadingMore = true;

    update();

    try {
      final sortAtRequest =
          activeSort;

      final page =
          await _getSortedPage(
        sortAtRequest,
        _sortOffset,
      );

      // User may have changed sorting while request
      // was running.
      if (activeSort != sortAtRequest) {
        return;
      }

      if (page.isEmpty) {
        hasMoreSorted = false;

        return;
      }

      final existingIds = sortedResults
          .map((p) => p.id)
          .toSet();

      final fresh = page
          .where(
            (p) => !existingIds.contains(p.id),
          )
          .toList();

      if (fresh.isEmpty) {
        hasMoreSorted = false;

        return;
      }

      sortedResults.addAll(fresh);

      _sortOffset += fresh.length;

      hasMoreSorted =
          page.length >=
              ProductRepository.sortPageSize;

      debugPrint(
        '🔃 Sort "$activeSort": '
        '+${fresh.length} '
        '| total=${sortedResults.length}',
      );
    } catch (e) {
      debugPrint(
        '❌ loadMoreSorted: $e',
      );
    } finally {
      isSortedLoadingMore = false;

      update();
    }
  }

  // ============================================================
  // LOCAL SORT FALLBACK
  // ============================================================

  void _sortLocalList(
    List<ProductModel> products,
    String sort,
  ) {
    switch (sort) {
      case 'price_asc':
        products.sort(
          (a, b) => a.price.compareTo(
            b.price,
          ),
        );
        break;

      case 'price_desc':
        products.sort(
          (a, b) => b.price.compareTo(
            a.price,
          ),
        );
        break;

      case 'name':
        products.sort(
          (a, b) => a.name.compareTo(
            b.name,
          ),
        );
        break;
    }
  }

  // ============================================================
  // CLEAR SORT
  // ============================================================

  void clearSortSilent() {
    activeSort = 'default';

    sortedResults = [];

    _sortOffset = 0;

    hasMoreSorted = true;

    // Intentionally NO update().
  }

  // ============================================================
  // QUANTITY
  // ============================================================

  void increaseQuantity() {
    quantity++;

    update();
  }

  void decreaseQuantity() {
    if (quantity > 1) {
      quantity--;

      update();
    }
  }

  void changeImage(int i) {
    currentImage = i;

    update();
  }

  void resetQuantity() {
    quantity = 1;

    update();
  }
}