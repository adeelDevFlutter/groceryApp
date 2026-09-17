// lib/controllers/favourate_controller.dart
// import 'package:get/get.dart';
// import 'package:grocery_app/core/services/local_db_service.dart';
// import 'package:grocery_app/data/models/product_model.dart';

// class FavouritesController extends GetxController {
//   final LocalDbService _local;

//   FavouritesController(this._local);

//   List<ProductModel> favourites = [];

//   @override
//   void onInit() {
//     super.onInit();
//     _loadFromHive();
//   }

//   // ── Load from Hive on startup ─────────────────────────
//   void _loadFromHive() {
//     favourites = _local.loadFavourites();
//     print('💾 Loaded ${favourites.length} favourites from Hive');
//     update();
//   }

//   bool isFavourite(String id) => favourites.any((p) => p.id == id);

//   // ── Toggle — await save to guarantee persistence ──────
//   Future<void> toggleFavourite(ProductModel product) async {
//     if (isFavourite(product.id)) {
//       favourites.removeWhere((p) => p.id == product.id);
//     } else {
//       favourites.add(product);
//     }
//     await _local.saveFavourites(favourites); // ← await here
//     print('💾 Saved ${favourites.length} favourites to Hive');
//     update();
//   }

//   Future<void> removeFromFavourites(String id) async {
//     favourites.removeWhere((p) => p.id == id);
//     await _local.saveFavourites(favourites); // ← await here
//     update();
//   }

//   Future<void> clearFavourites() async {
//     favourites.clear();
//     await _local.saveFavourites(favourites); // ← await here
//     update();
//   }

//   int get totalCount => favourites.length;
// }


// lib/controllers/favourate_controller.dart
import 'package:get/get.dart';

import 'package:grocery_app/core/services/guest_mode_service.dart';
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

  void _loadFromHive() {
    favourites = _local.loadFavourites();
    print('💾 Loaded ${favourites.length} favourites from Hive');
    update();
  }

  bool isFavourite(String id) =>
      favourites.any((p) => p.id == id);

  Future<void> toggleFavourite(ProductModel product) async {
    // ── Guest check ───────────────────────────────────
    if (Get.find<GuestService>().isGuest) {
      GuestService.showLoginPrompt(
          action: 'save items to favourites');
      return;
    }

    if (isFavourite(product.id)) {
      favourites.removeWhere((p) => p.id == product.id);
    } else {
      favourites.add(product);
    }
    await _local.saveFavourites(favourites);
    print('💾 Saved ${favourites.length} favourites to Hive');
    update();
  }

  Future<void> removeFromFavourites(String id) async {
    favourites.removeWhere((p) => p.id == id);
    await _local.saveFavourites(favourites);
    update();
  }

  Future<void> clearFavourites() async {
    favourites.clear();
    await _local.saveFavourites(favourites);
    update();
  }

  int get totalCount => favourites.length;
}