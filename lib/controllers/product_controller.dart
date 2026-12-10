

//       message: 'Connect to internet to load more products',


//     debugPrint(
//       '❌ getServiceProducts($categoryId): $e',

 
//           p.name.toLowerCase().contains(lower) ||
//           p.nameUr.contains(query.trim()) ||
//           p.description.toLowerCase().contains(lower) ||
//         p.name.toLowerCase().contains(lower) ||


import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:grocery_app/controllers/language_controller.dart';
import 'package:grocery_app/core/helpers/product_type.dart';
import 'package:grocery_app/core/services/connectivity_service.dart';
import 'package:grocery_app/data/models/category_model.dart';
import 'package:grocery_app/data/models/product_model.dart';
import 'package:grocery_app/data/reposetories/product_repository.dart';

class ProductController extends GetxController
    with WidgetsBindingObserver {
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

// Brand + type filter: types are derived from the brand's own
// products (see ProductType), so the sheet only shows types
// that brand really has. brandCategoryProducts is the bulk
// source list — type filtering and load-more page locally from
// it, so no extra Appwrite reads are spent per type tap.
final RxList<String> availableTypes = <String>[].obs;
final RxString selectedType = ''.obs;
final RxBool isTypesLoading = false.obs;
List<ProductModel> brandCategoryProducts = [];

  // ============================================================
  // OTHER STATE
  // ============================================================
  bool _isSyncing = false;

  // ------------------------------------------------------------
  // FEATURED REFRESH THROTTLE
  // ------------------------------------------------------------
  // Minimum gap between automatic featured refreshes (app
  // resume). Pull-to-refresh is user-initiated and always
  // refreshes. 90 seconds keeps Appwrite reads low when the
  // user keeps switching apps — featured is max 10 docs,
  // so one refresh is one request.
  static const _featuredRefreshMinGap =
      Duration(seconds: 90);

  DateTime? _lastFeaturedRefreshAt;

  bool get isOnline => _online;

  bool get _online => _connectivity.isOnline.value;

  // ============================================================
  // INIT
  // ============================================================
  @override
  void onInit() {
    super.onInit();

    WidgetsBinding.instance.addObserver(this);

    ever(
      _connectivity.isOnline,
      _onConnectivityChanged,
    );

    loadInitial();

    loadAllFeaturedProducts();
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _searchDebounce?.cancel();
    super.onClose();
  }

  // ------------------------------------------------------------
  // APP LIFECYCLE — refresh featured when coming back to the app.
  // Throttled: at most once per _featuredRefreshMinGap, so
  // switching apps repeatedly does not burn Appwrite reads.
  // ------------------------------------------------------------
  @override
  void didChangeAppLifecycleState(
    AppLifecycleState state,
  ) {
    if (state == AppLifecycleState.resumed) {
      refreshFeaturedProductsThrottled();
    }
  }

  /// Featured refresh with throttle — used by the app-resume
  /// lifecycle hook only. Returns early when the last featured
  /// refresh (initial load, pull-to-refresh, or a previous
  /// resume) was less than [_featuredRefreshMinGap] ago.
  Future<void> refreshFeaturedProductsThrottled() async {
    final last = _lastFeaturedRefreshAt;

    if (last != null &&
        DateTime.now().difference(last) <
            _featuredRefreshMinGap) {
      return;
    }

    await loadAllFeaturedProducts();
  }

  /// Home pull-to-refresh: normal products AND featured
  /// products, both fresh. Always runs (user-initiated), no
  /// throttle. Sequential on purpose — [loadInitial] resets
  /// the product lists first, then featured loads on top.
  Future<void> refreshHome() async {
    await loadInitial();
    await loadAllFeaturedProducts();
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

        // A fresh Appwrite read just happened — stamp it so
        // the throttled app-resume refresh knows when the
        // featured list was last actually refreshed.
        _lastFeaturedRefreshAt = DateTime.now();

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
  selectedType.value = '';
  availableTypes.clear();
  brandCategoryProducts.clear();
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
///
/// [type] is optional: the sheet always passes a type together
/// with a brand. A type without a brand never happens in the
/// sheet flow; if it does, the brand == '' clear branch below
/// runs (safe default).
Future<void> applyBrandFilter({
  required String categoryId,
  required String brand,                       // '' = clear
  String type = '',
}) async {
  // ----------------------------------------------------------
  // CLEAR (brand empty — including a type-only call)
  // ----------------------------------------------------------
  if (brand.trim().isEmpty) {
    selectedBrand.value = '';
    selectedType.value = '';
    availableTypes.clear();
    brandCategoryProducts.clear();
    filteredProducts.clear();
    _filteredOffset = 0;
    _filteredHasMore = true;
    isFilteredLoading.value = false;
    return;
  }

  selectedBrand.value = brand;
  selectedType.value = type;
  _filteredOffset = 0;
  _filteredHasMore = true;
  filteredProducts.clear();
  isFilteredLoading.value = true;
  isTypesLoading.value = true;

  try {
    // Bulk-fetch the brand's products once (capped at 100),
    // then derive the type chips from what the brand really has.
    brandCategoryProducts =
        await _repo.getBrandCategoryProducts(
      categoryId: categoryId,
      brand: brand,
    );

    availableTypes.assignAll(
      ProductType.deriveTypes(brandCategoryProducts),
    );

    // Local type filter — no extra Appwrite read per type tap.
    final source = type.isEmpty
        ? brandCategoryProducts
        : brandCategoryProducts
            .where(
              (p) => ProductType.deriveType(p) == type,
            )
            .toList();

    filteredProducts.assignAll(
      source.take(ProductRepository.pageSize),
    );
    _filteredOffset = filteredProducts.length;
    _filteredHasMore =
        source.length > ProductRepository.pageSize;
  } finally {
    isFilteredLoading.value = false;
    isTypesLoading.value = false;
  }
}

Future<void> loadMoreFiltered(String categoryId) async {
  // No brand selected — nothing to page through.
  if (selectedBrand.value.isEmpty) return;

  if (!_filteredHasMore || isFilteredLoading.value) return;

  // Local paging from the bulk-fetched brand list: the type
  // filter and the next page both come from memory, so no
  // Appwrite read is spent here. categoryId is kept in the
  // signature because callers already pass it.
  isFilteredLoading.value = true;
  try {
    final source = selectedType.value.isEmpty
        ? brandCategoryProducts
        : brandCategoryProducts
            .where(
              (p) =>
                  ProductType.deriveType(p) ==
                  selectedType.value,
            )
            .toList();

    if (_filteredOffset >= source.length) {
      _filteredHasMore = false;
      return;
    }

    final next = source
        .skip(_filteredOffset)
        .take(ProductRepository.pageSize)
        .toList();

    filteredProducts.addAll(next);
    _filteredOffset += next.length;
    _filteredHasMore = _filteredOffset < source.length;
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

    selectedType.value = '';
    availableTypes.clear();
    brandCategoryProducts.clear();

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
    // SEARCH START RULE (muse branch): search starts at 2
    // letters. A 1-letter query searches nothing — no cache
    // search, no Appwrite call, 0 reads.
    // ----------------------------------------------------------
    if (trimmed.length < 2) {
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
        // DISCOUNT (muse branch): effective (discounted) price
        // se sort karo — discount 0 ho to `price` hi hai.
        products.sort(
          (a, b) => a.discountedPrice.compareTo(
            b.discountedPrice,
          ),
        );
        break;

      case 'price_desc':
        products.sort(
          (a, b) => b.discountedPrice.compareTo(
            a.discountedPrice,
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