// import 'dart:convert';
// import 'package:get/get.dart';
// import 'package:get_storage/get_storage.dart';
// import 'package:grocery_app/data/models/product_model.dart';

// class FavouritesController extends GetxController {
//   List<ProductModel> favourites = [];
  
//   // ✅ GetStorage instance
//   final _box = GetStorage();
//   static const _key = 'favourites';

//   @override
//   void onInit() {
//     super.onInit();
//     loadFavourites();
//   }

//   bool isFavourite(String productId) {
//     return favourites.any((p) => p.id == productId);
//   }

//   void addToFavourites(ProductModel product) {
//     if (!isFavourite(product.id)) {
//       favourites.add(product);
//       saveFavourites();
//       update();
//     }
//   }

//   void removeFromFavourites(String productId) {
//     favourites.removeWhere((p) => p.id == productId);
//     saveFavourites();
//     update();
//   }

//   void toggleFavourite(ProductModel product) {
//     if (isFavourite(product.id)) {
//       removeFromFavourites(product.id);
//     } else {
//       addToFavourites(product);
//     }
//   }

//   void clearFavourites() {
//     favourites.clear();
//     saveFavourites();
//     update();
//   }

//   // ✅ Synchronous save — no async needed, no platform channel
//   void saveFavourites() {
//     try {
//       final data = favourites.map((p) => {
//         'id': p.id,
//         'name': p.name,
//         'price': p.price,
//         'imageId': p.imageId,
//         'categoryId': p.categoryId,
//         'description': p.description,
//         'unit': p.unit,
//         'isAvailable': p.isAvailable,
//         'isFeatured': p.isFeatured,
//         'stock': p.stock,
//       }).toList();

//       _box.write(_key, jsonEncode(data));
//       print('✅ Favourites saved: ${favourites.length} items');
//     } catch (e) {
//       print('❌ saveFavourites error: $e');
//     }
//   }

//   // ✅ Synchronous load — no async needed
//   void loadFavourites() {
//     try {
//       final jsonString = _box.read<String>(_key);

//       if (jsonString == null) {
//         print('ℹ️ No favourites found in storage');
//         return;
//       }

//       final List decoded = jsonDecode(jsonString);

//       favourites = decoded.map((item) {
//         return ProductModel(
//           id: item['id'],
//           name: item['name'],
//           price: (item['price'] as num).toDouble(),
//           imageId: item['imageId'],
//           categoryId: item['categoryId'],
//           description: item['description'],
//           unit: item['unit'],
//           isAvailable: item['isAvailable'],
//           isFeatured: item['isFeatured'],
//           stock: item['stock'],
//         );
//       }).toList();

//       print('✅ Favourites loaded: ${favourites.length} items');
//       update();
//     } catch (e) {
//       print('❌ loadFavourites error: $e');
//       favourites = [];
//       update();
//     }
//   }

//   double get totalFavouritesValue {
//     return favourites.fold(0.0, (sum, p) => sum + p.price);
//   }

//   int get totalCount => favourites.length;
// }



// lib/controllers/favourites_controller.dart
// lib/controllers/favourate_controller.dart
import 'package:get/get.dart';
import 'package:grocery_app/core/services/local_db_service.dart';
import 'package:grocery_app/data/models/product_model.dart';

class FavouritesController extends GetxController {
  final LocalDbService _local;

  FavouritesController(this._local);

  List<ProductModel> favourites = [];

  @override
  void onInit() {
    super.onInit();
    _loadFromHive();
  }

  // ── Load from Hive on startup ─────────────────────────
  void _loadFromHive() {
    favourites = _local.loadFavourites();
    print('💾 Loaded ${favourites.length} favourites from Hive');
    update();
  }

  bool isFavourite(String id) => favourites.any((p) => p.id == id);

  // ── Toggle — await save to guarantee persistence ──────
  Future<void> toggleFavourite(ProductModel product) async {
    if (isFavourite(product.id)) {
      favourites.removeWhere((p) => p.id == product.id);
    } else {
      favourites.add(product);
    }
    await _local.saveFavourites(favourites); // ← await here
    print('💾 Saved ${favourites.length} favourites to Hive');
    update();
  }

  Future<void> removeFromFavourites(String id) async {
    favourites.removeWhere((p) => p.id == id);
    await _local.saveFavourites(favourites); // ← await here
    update();
  }

  Future<void> clearFavourites() async {
    favourites.clear();
    await _local.saveFavourites(favourites); // ← await here
    update();
  }

  int get totalCount => favourites.length;
}