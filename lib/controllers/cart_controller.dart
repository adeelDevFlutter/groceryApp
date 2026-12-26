import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:grocery_app/core/constants/widgetHelpers.dart';

import 'package:grocery_app/data/models/cart_model.dart';
import 'package:grocery_app/data/models/product_model.dart';

class CartController extends GetxController {
  List<CartModel> cartItems = [];

  // CART SAVE: tokri phone par (GetStorage) save hoti hai —
  // app band/crash ho jaye to wapas aa jati hai. Order ho
  // jane par clearCart() isay saaf kar deta hai.
  static const String _storageKey = 'saved_cart_items';

  @override
  void onInit() {
    super.onInit();
    _restoreCart();
  }

  void _restoreCart() {
    try {
      final raw = GetStorage().read(_storageKey);
      if (raw is! List) return;
      final restored = <CartModel>[];
      for (final entry in raw) {
        if (entry is! Map) continue;
        final map = Map<String, dynamic>.from(entry);
        final productMap = map['product'];
        if (productMap is! Map) continue;
        final product = ProductModel.fromMap(
          Map<String, dynamic>.from(productMap),
          map['id']?.toString() ?? '',
        );
        if (product.id.isEmpty) continue;
        final qty = (map['quantity'] as num?)?.toInt() ?? 1;
        if (qty <= 0) continue;
        final service = map['service'];
        restored.add(CartModel(
          product: product,
          quantity: qty,
          cylinderData: service is Map &&
                  service['service'] == 'cylinder'
              ? CylinderServiceData(
                  size: service['size']?.toString() ?? '')
              : null,
          photocopyData: service is Map &&
                  service['fileId'] != null
              ? PhotocopyServiceData.fromJson(
                  Map<String, dynamic>.from(service))
              : null,
        ));
      }
      cartItems = restored;
    } catch (_) {
      // Save shuda tokri kharab ho to khaali tokri se shuru
      // karo, app kabhi crash na ho.
      cartItems = [];
    }
  }

  void _saveCart() {
    try {
      GetStorage().write(
        _storageKey,
        cartItems
            .map((e) => {
                  'id': e.product.id,
                  'quantity': e.quantity,
                  'product': {
                    ...e.product.toMap(),
                    'discountPercent': e.product.discountPercent,
                  },
                  'service': e.toServiceJson(),
                })
            .toList(),
      );
    } catch (_) {
      // Save na ho to bhi tokri memory mein chalti rahe.
    }
  }

  /// Card stepper ke liye: is product ki tokri mein tadaad.
  int quantityOf(String productId) {
    for (final e in cartItems) {
      if (e.product.id == productId && e.product.isRegularProduct) {
        return e.quantity;
      }
    }
    return 0;
  }
  bool isInCart(String productId) {
  return cartItems.any((item) => item.product.id == productId);
}

  void addToCart({
  required ProductModel product,
  required int quantity,
  dynamic serviceData, // CylinderServiceData | PhotocopyServiceData | null
}) {
  // GUEST CART: guest bhi tokri bhar sakta hai — login sirf
  // checkout/order par manga jata hai (cart summary + voice).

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

    _saveCart();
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

  _saveCart();
  update();
}

  void removeItem(String id) {
    cartItems.removeWhere((e) => e.product.id == id);
    _saveCart();
    update();
  }

  void increaseQuantity(String id) {
    final i = cartItems.indexWhere((e) => e.product.id == id);
    if (i != -1) {
      // Stock se zyada na barhe (service products par stock
      // wala usool nahi lagta).
      final product = cartItems[i].product;
      if (product.isRegularProduct &&
          cartItems[i].quantity >= product.stock) {
        return;
      }
      cartItems[i].quantity++;
      _saveCart();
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
      _saveCart();
      update();
    }
  }

  void clearCart() {
    cartItems.clear();
    _saveCart();
    update();
  }

  double get totalAmount =>
      cartItems.fold(0.0, (sum, e) => sum + e.totalPrice);

  int get totalItems =>
      cartItems.fold(0, (sum, e) => sum + e.quantity);
}