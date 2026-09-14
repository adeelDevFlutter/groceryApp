
// // lib/controllers/cart_controller.dart
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/data/models/cart_model.dart';
// import 'package:grocery_app/data/models/product_model.dart';

// class CartController extends GetxController {
//   List<CartModel> cartItems = [];

//   // void addToCart({required ProductModel product, required int quantity}) {
//   //   final i = cartItems.indexWhere((e) => e.product.id == product.id);
//   //   if (i != -1) {
//   //     cartItems[i].quantity += quantity;
//   //   } else {
//   //     cartItems.add(CartModel(product: product, quantity: quantity));
//   //   }
//   //   update();
//   // }
//   // lib/controllers/cart_controller.dart
// void addToCart({required ProductModel product, required int quantity}) {
//   // ── Double check stock ────────────────────────
//   if (product.stock <= 0 || !product.isAvailable) {
    
//     return;
//   }

//   final i = cartItems.indexWhere((e) => e.product.id == product.id);
//   if (i != -1) {
//     // Check if adding more would exceed stock
//     final newQty = cartItems[i].quantity + quantity;
//     if (newQty > product.stock) {
//       Get.snackbar(
//         '⚠️ Stock Limit',
//         'Only ${product.stock} units available for ${product.name}',
//         snackPosition: SnackPosition.BOTTOM,
//         backgroundColor: const Color(0xFFFF9800),
//         colorText: Colors.white,
//         margin: const EdgeInsets.all(16),
//         borderRadius: 12,
//         duration: const Duration(seconds: 3),
//       );
//       return;
//     }
//     cartItems[i].quantity += quantity;
//   } else {
//     cartItems.add(CartModel(product: product, quantity: quantity));
//   }
//   update();
// }

//   void removeItem(String id) {
//     cartItems.removeWhere((e) => e.product.id == id);
//     update();
//   }

//   void increaseQuantity(String id) {
//     final i = cartItems.indexWhere((e) => e.product.id == id);
//     if (i != -1) { cartItems[i].quantity++; update(); }
//   }

//   void decreaseQuantity(String id) {
//     final i = cartItems.indexWhere((e) => e.product.id == id);
//     if (i != -1) {
//       if (cartItems[i].quantity > 1) {
//         cartItems[i].quantity--;
//       } else {
//         removeItem(id);
//       }
//       update();
//     }
//   }

//   void clearCart() { cartItems.clear(); update(); }

//   double get totalAmount =>
//       cartItems.fold(0.0, (sum, e) => sum + e.totalPrice);

//   int get totalItems =>
//       cartItems.fold(0, (sum, e) => sum + e.quantity);
// }



// lib/controllers/cart_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/core/constants/app_dialogues.dart';
import 'package:grocery_app/core/constants/widgetHelpers.dart';
import 'package:grocery_app/core/services/guest_mode_service.dart';

import 'package:grocery_app/data/models/cart_model.dart';
import 'package:grocery_app/data/models/product_model.dart';

class CartController extends GetxController {
  List<CartModel> cartItems = [];
  bool isInCart(String productId) {
  return cartItems.any((item) => item.product.id == productId);
}

  void addToCart({
  required ProductModel product,
  required int quantity,
  dynamic serviceData, // CylinderServiceData | PhotocopyServiceData | null
}) {
  // ── Guest check ───────────────────────────────────
  if (Get.find<GuestService>().isGuest) {
    AppDialogs.showLoginRequired(
      action: 'add items to your cart',
    );
    return;
  }

  // ── SERVICE PRODUCTS ─────────────────────────────
  // Cylinder and photocopy don't use normal stock logic.
  if (!product.isRegularProduct) {
    cartItems.add(
      CartModel(
        product: product,
        quantity: quantity,
        cylinderData: serviceData is CylinderServiceData
            ? serviceData
            : null,
        photocopyData: serviceData is PhotocopyServiceData
            ? serviceData
            : null,
      ),
    );

    update();
    return;
  }

  // ── EXISTING NORMAL PRODUCT LOGIC ────────────────
  if (product.stock <= 0 || !product.isAvailable) {
    WidgetHelpers.errorSnackbar(
      'out_of_stock'.tr,
      '${product.name} is currently unavailable',
    );
    return;
  }

  final i = cartItems.indexWhere(
    (e) => e.product.id == product.id,
  );

  if (i != -1) {
    final newQty = cartItems[i].quantity + quantity;

    if (newQty > product.stock) {
      Get.snackbar(
        '⚠️ Stock Limit',
        'Only ${product.stock} units available for ${product.name}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFFF9800),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
        duration: const Duration(seconds: 3),
      );
      return;
    }

    cartItems[i].quantity += quantity;
  } else {
    cartItems.add(
      CartModel(
        product: product,
        quantity: quantity,
      ),
    );
  }

  update();
}

  void removeItem(String id) {
    cartItems.removeWhere((e) => e.product.id == id);
    update();
  }

  void increaseQuantity(String id) {
    final i = cartItems.indexWhere((e) => e.product.id == id);
    if (i != -1) {
      cartItems[i].quantity++;
      update();
    }
  }

  void decreaseQuantity(String id) {
    final i = cartItems.indexWhere((e) => e.product.id == id);
    if (i != -1) {
      if (cartItems[i].quantity > 1) {
        cartItems[i].quantity--;
      } else {
        removeItem(id);
      }
      update();
    }
  }

  void clearCart() {
    cartItems.clear();
    update();
  }

  double get totalAmount =>
      cartItems.fold(0.0, (sum, e) => sum + e.totalPrice);

  int get totalItems =>
      cartItems.fold(0, (sum, e) => sum + e.quantity);
}