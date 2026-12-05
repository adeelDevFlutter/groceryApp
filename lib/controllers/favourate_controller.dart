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
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:grocery_app/controllers/profile_controllers.dart';
import 'package:grocery_app/core/services/guest_mode_service.dart';
import 'package:grocery_app/core/services/local_db_service.dart';
import 'package:grocery_app/core/services/notification_service.dart';
import 'package:grocery_app/data/models/product_model.dart';
import 'package:grocery_app/data/reposetories/product_repository.dart';

class FavouritesController extends GetxController {
  final LocalDbService _local;

  FavouritesController(this._local);
  

  List<ProductModel> favourites = [];

  @override
  void onInit() {
    super.onInit();
    _loadFromHive();
    _resubscribeFavourites();
    // Fallback restock check — a few seconds after startup, so
    // it never blocks the first frame.
    Future.delayed(
      const Duration(seconds: 3),
      checkRestockForFavourites,
    );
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

  /// Fallback restock check (Dec 2026): the push alert depends
  /// on the admin panel sending to the product's topic. If that
  /// send ever fails — or the admin never sends — the user still
  /// finds out. On startup, every favourite that was out of
  /// stock is checked against fresh Appwrite data, and any that
  /// are back in stock get a loud in-app alert. Same rule as the
  /// push alert: only when notifications are on.
  Future<void> checkRestockForFavourites() async {
    try {
      final outOfStock =
          favourites.where((p) => p.stock <= 0).toList();
      if (outOfStock.isEmpty) return;
      if (!Get.isRegistered<ProductRepository>()) return;

      final fresh = await Get.find<ProductRepository>()
          .getProductsByIds(outOfStock.map((p) => p.id).toList());
      if (fresh.isEmpty) return;

      final backInStock = fresh.where((p) => p.stock > 0).toList();
      if (backInStock.isEmpty) return;

      // Update the stored favourites so this alert fires once.
      for (final f in backInStock) {
        final i = favourites.indexWhere((p) => p.id == f.id);
        if (i != -1) favourites[i] = f;
      }
      await _local.saveFavourites(favourites);
      update();

      // Same rule as the push alert: only if notifications on.
      if (Get.isRegistered<ProfileController>() &&
          !Get.find<ProfileController>().notificationsEnabled) {
        return;
      }

      Get.snackbar(
        '🔔 Back in Stock!',
        '${backInStock.map((p) => p.name).join(', ')} '
        '${backInStock.length == 1 ? 'is' : 'are'} '
        'back in stock. Order now!',
        snackPosition: SnackPosition.TOP,
        backgroundColor: const Color(0xFF4CAF50),
        colorText: Colors.white,
        duration: const Duration(seconds: 5),
      );
    } catch (e) {
      print('⚠️ Restock check failed: $e');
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