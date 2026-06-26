import 'package:get/get.dart';


class HomeController extends GetxController {
  // final FirestoreService _service = FirestoreService();

  /// 🔄 STATE
  var isLoading = true.obs;

  /// 📦 DATA
  var products = <Map<String, dynamic>>[].obs;
  var filteredProducts = <Map<String, dynamic>>[].obs;

  /// 🧺 CATEGORIES (temporary static)
  var categories = [
    {
      "name": "Fruits",
      "image": "https://i.imgur.com/1bX5QH6.png"
    },
    {
      "name": "Vegetables",
      "image": "https://i.imgur.com/3ZQ3Z4P.png"
    },
    {
      "name": "Dairy",
      "image": "https://i.imgur.com/x0KFBHT.png"
    },
    {
      "name": "Bakery",
      "image": "https://i.imgur.com/QCNbOAo.png"
    },
  ];

  /// 🎯 FILTER STATES
  var selectedCategory = ''.obs;
  var minPrice = 0.0.obs;
  var maxPrice = 10000.0.obs;
  var inStockOnly = false.obs;

  @override
  void onInit() {
    fetchProducts();
    super.onInit();
  }

  /// 📥 FETCH PRODUCTS FROM FIREBASE
  void fetchProducts() async {
    try {
      isLoading.value = true;

      // final data = await _service.getProducts();

      // products.value = data;
      // filteredProducts.value = data;

    } catch (e) {
      print("Error fetching products: $e");
    } finally {
      isLoading.value = false;
    }
  }

  /// 🔍 APPLY FILTERS
  void applyFilters() {
    filteredProducts.value = products.where((product) {
      final categoryMatch = selectedCategory.value.isEmpty ||
          product['category'] == selectedCategory.value;

      final priceMatch = product['price'] >= minPrice.value &&
          product['price'] <= maxPrice.value;

      final stockMatch =
          !inStockOnly.value || (product['stock'] ?? 0) > 0;

      return categoryMatch && priceMatch && stockMatch;
    }).toList();
  }

  /// 🧺 SELECT CATEGORY
  void selectCategory(String category) {
    if (selectedCategory.value == category) {
      selectedCategory.value = '';
    } else {
      selectedCategory.value = category;
    }
    applyFilters();
  }

  /// 💰 SET PRICE RANGE
  void setPriceRange(double min, double max) {
    minPrice.value = min;
    maxPrice.value = max;
    applyFilters();
  }

  /// 📦 TOGGLE STOCK FILTER
  void toggleStock(bool value) {
    inStockOnly.value = value;
    applyFilters();
  }

  /// 🔄 RESET FILTERS
  void resetFilters() {
    selectedCategory.value = '';
    minPrice.value = 0;
    maxPrice.value = 10000;
    inStockOnly.value = false;

    filteredProducts.value = products;
  }
}