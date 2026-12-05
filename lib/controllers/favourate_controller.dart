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

import 'package:grocery_app/controllers/profile_controllers.dart';
import 'package:grocery_app/core/services/guest_mode_service.dart';
import 'package:grocery_app/core/services/local_db_service.dart';
import 'package:grocery_app/core/services/notification_service.dart';
import 'package:grocery_app/data/models/product_model.dart';

class FavouritesController extends GetxController {
  final LocalDbService _local;

  FavouritesController(this._local);
  

  List<ProductModel> favourites = [];

  @override
  void onInit() {
    super.onInit();
    _loadFromHive();
    _resubscribeFavourites();
  }

  /// If notifications are on, (re)subscribe to every
  /// favourite's restock topic — e.g. after app restart, or if
  /// notifications were turned on before this controller
  /// existed.
  Future<void> _resubscribeFavourites() async {
    try {
      if (!Get.isRegistered<ProfileController>()) return;
      if (!Get.find<ProfileController>().notificationsEnabled) return;
      for (final product in favourites) {
        await NotificationService.subscribeRestockProduct(product.id);
      }
    } catch (e) {
      print('⚠️ Restock resubscribe failed: $e');
    }
  }

  /// Subscribes to a product's restock topic only when the user
  /// has notifications turned on. If notifications are off (or
  /// the profile controller is not registered yet), do nothing
  /// — the user will be subscribed when they turn
  /// notifications on.
  Future<void> _subscribeRestockIfEnabled(String productId) async {
    try {
      if (!Get.isRegistered<ProfileController>()) return;
      if (!Get.find<ProfileController>().notificationsEnabled) return;
      await NotificationService.subscribeRestockProduct(productId);
    } catch (e) {
      print('⚠️ Restock subscribe failed: $e');
    }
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

    // Restock notifications (muse branch): only users who
    // favourited THIS product get its restock alert — and only
    // if notifications are on. Subscribe on favourite,
    // unsubscribe on un-favourite.
    if (isFavourite(product.id)) {
      await _subscribeRestockIfEnabled(product.id);
    } else {
      await NotificationService.unsubscribeRestockProduct(product.id);
    }
  }

  Future<void> removeFromFavourites(String id) async {
    favourites.removeWhere((p) => p.id == id);
    await _local.saveFavourites(favourites);
    update();
    await NotificationService.unsubscribeRestockProduct(id);
  }

  Future<void> clearFavourites() async {
    // Unsubscribe from every favourite's restock topic first.
    for (final product in List.of(favourites)) {
      await NotificationService.unsubscribeRestockProduct(product.id);
    }
    favourites.clear();
    await _local.saveFavourites(favourites);
    update();
  }

  int get totalCount => favourites.length;
}