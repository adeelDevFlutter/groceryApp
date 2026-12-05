// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/data/models/cart_model.dart';
// import 'package:grocery_app/data/models/order_model.dart';
// import 'package:grocery_app/data/reposetories/order_repository.dart';

// class OrderController extends GetxController {
//   final OrderRepository _repo = OrderRepository();

//   List<OrderModel> orders = [];
//   bool isLoading = false;
//   bool isPlacing = false;

//   User? get _user => FirebaseAuth.instance.currentUser;

//   @override
//   void onInit() {
//     super.onInit();
//     loadOrders();
//   }

//   Future<void> loadOrders() async {
//     if (_user == null) {
//       orders = [];
//       update();
//       return;
//     }

//     isLoading = true;
//     update();

//     final result = await _repo.getOrdersByUser(_user!.uid);
//     result.sort((a, b) => b.createdAt.compareTo(a.createdAt));

//     orders = result;
//     isLoading = false;
//     update();
//   }

//   // ✅ Fetch full user data from Firestore
//   Future<Map<String, String>> _getUserData() async {
//     try {
//       final uid = _user?.uid;
//       if (uid == null) return {'email': '', 'phone': ''};

//       final doc = await FirebaseFirestore.instance
//           .collection('users')
//           .doc(uid)
//           .get();

//       if (!doc.exists) return {'email': '', 'phone': ''};

//       final data = doc.data()!;
//       return {
//         'email': data['email'] ?? _user?.email ?? '',
//         'phone': data['phone'] ?? '',   // ✅ comes from Firestore, not FirebaseAuth
//         'name':  data['name']  ?? '',
//       };
//     } catch (e) {
//       print('❌ _getUserData error: $e');
//       return {'email': _user?.email ?? '', 'phone': ''};
//     }
//   }

//   // ✅ Separate method to get phone only (used in checkout UI)
//   Future<String> getUserPhone() async {
//     final data = await _getUserData();
//     return data['phone'] ?? '';
//   }

//   Future<bool> placeOrder({
//     required List<CartModel> items,
//     required double totalAmount,
//     required String address,
//   }) async {
//     if (_user == null) {
//       Get.snackbar('Login Required', 'Please login to place an order');
//       return false;
//     }

//     isPlacing = true;
//     update();

//     // ✅ Fetch real email + phone from Firestore
//     final userData = await _getUserData();
//     final email    = userData['email']  ?? '';
//     final phone    = userData['phone']  ?? '';

//     print('📦 Placing order — email: $email | phone: $phone');

//     final order = await _repo.placeOrder(
//       userId:      _user!.uid,
//       userEmail:   email,   // ✅ from Firestore
//       phone:       phone,   // ✅ from Firestore
//       items:       items,
//       totalAmount: totalAmount,
//       address:     address,
//     );

//     isPlacing = false;

//     if (order != null) {
//       orders.insert(0, order);
//       update();
//       Get.snackbar(
//         '🎉 Order Placed!',
//         'Your order #${order.id.substring(0, 8).toUpperCase()} is confirmed',
//         snackPosition: SnackPosition.BOTTOM,
//         backgroundColor: const Color(0xFF4CAF50),
//         colorText: Colors.white,
//         borderRadius: 16,
//         margin: const EdgeInsets.all(16),
//       );
//       return true;
//     }

//     Get.snackbar('Error', 'Failed to place order. Try again.');
//     return false;
//   }

//   String statusLabel(OrderStatus s) {
//     switch (s) {
//       case OrderStatus.pending:   return 'Pending';
//       case OrderStatus.confirmed: return 'Confirmed';
//       case OrderStatus.preparing: return 'Preparing';
//       case OrderStatus.delivered: return 'Delivered';
//       case OrderStatus.cancelled: return 'Cancelled';
//     }
//   }

//   Color statusColor(OrderStatus s) {
//     switch (s) {
//       case OrderStatus.pending:   return const Color(0xFFFF9800);
//       case OrderStatus.confirmed: return const Color(0xFF2196F3);
//       case OrderStatus.preparing: return const Color(0xFF9C27B0);
//       case OrderStatus.delivered: return const Color(0xFF4CAF50);
//       case OrderStatus.cancelled: return const Color(0xFFF44336);
//     }
//   }
// }



// lib/controllers/order_controller.dart
// lib/controllers/order_controller.dart
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/product_controller.dart';
import 'package:grocery_app/controllers/profile_controllers.dart';
import 'package:grocery_app/core/constants/widgetHelpers.dart';
import 'package:grocery_app/core/services/connectivity_service.dart';
import 'package:grocery_app/data/models/cart_model.dart';
import 'package:grocery_app/data/models/order_model.dart';
import 'package:grocery_app/data/models/product_model.dart';
import 'package:grocery_app/data/reposetories/order_repository.dart';

class OrderController extends GetxController {
  final OrderRepository _repo = OrderRepository();

  List<OrderModel> orders = [];
  bool isLoading = false;
  bool isPlacing = false;
  // Agle page ke orders bache hain ya nahi (pagination).
  bool hasMoreOrders = true;

  // OrderController(OrderRepository orderRepository);

  User? get _user => FirebaseAuth.instance.currentUser;

  @override
  void onInit() {
    super.onInit();
    loadOrders();
  }

  // Future<void> loadOrders() async {
  //   if (_user == null) { orders = []; update(); return; }
  //   isLoading = true;
  //   update();
  //   final result = await _repo.getOrdersByUser(_user!.uid);
  //   result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  //   orders    = result;
  //   isLoading = false;
  //   update();
  // }

Future<void> loadOrders() async {
  if (_user == null) { orders = []; hasMoreOrders = false; update(); return; }

  // ✅ Don't attempt network call offline
  if (!Get.find<ConnectivityService>().isOnline.value) {
    orders = [];
    hasMoreOrders = false;
    update();
    return;
  }

  isLoading = true;
  update();

  try {
    final result = await _repo.getOrdersByUser(_user!.uid);
    result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    orders = result;
    // Poora page (20) mila to agla page ho sakta hai.
    hasMoreOrders = result.length >= 20;
  } catch (e) {
    print('❌ loadOrders: $e');
    orders = [];
    hasMoreOrders = false;
  } finally {
    isLoading = false;
    update();
  }
}

/// Agle 20 orders load karo (order history ki pagination).
/// Orders view isay list ke end par scroll hone par call kar sakta hai.
Future<void> loadMoreOrders() async {
  if (_user == null || isLoading || !hasMoreOrders) return;

  if (!Get.find<ConnectivityService>().isOnline.value) return;

  isLoading = true;
  update();

  try {
    final result = await _repo.getOrdersByUser(
      _user!.uid,
      offset: orders.length,
    );
    result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    orders.addAll(result);
    hasMoreOrders = result.length >= 20;
  } catch (e) {
    print('❌ loadMoreOrders: $e');
  } finally {
    isLoading = false;
    update();
  }
}
  // Fetch name, email, phone from Firestore
  Future<Map<String, String>> _getUserData() async {
    try {
      final uid = _user?.uid;
      if (uid == null) return {};
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();
      if (!doc.exists) return {'email': _user?.email ?? ''};
      final data = doc.data()!;
      return {
        'name':  data['name']  ?? '',
        'email': data['email'] ?? _user?.email ?? '',
        'phone': data['phone'] ?? '',
      };
    } catch (e) {
      return {'email': _user?.email ?? ''};
    }
  }

  // lib/controllers/order_controller.dart


Future<bool> placeOrder({
  required List<CartModel> items,
  required double totalAmount,
  required String address,
  required String whatsapp,
  String note = '', 
}) async {
  // GUEST: guest user order nahi kar sakta — login zaroori hai.
  // Isi liye orders ke liye koi "any" permission nahi chahiye:
  // har order sirf logged-in user ke naam par banta hai.
  if (_user == null) {
    Get.snackbar(
      'Login Required',
      'Please login to place an order',
    );
    return false;
  }

  isPlacing = true;
  update();

  try {
    final userData = await _getUserData();

    // ─────────────────────────────────────────────
    // Collect service data
    // ─────────────────────────────────────────────
    String? serviceDataJson;

    for (final item in items) {
      if (item.isService) {
        serviceDataJson = jsonEncode(
          item.toServiceJson(),
        );
        break;
      }
    }

    // ─────────────────────────────────────────────
    // FRESH STOCK CHECK — order banne se pehle
    // ─────────────────────────────────────────────
    // Har item ka Appwrite se fresh stock check karo (local cache
    // purana ho sakta hai). Stock kam ho to order roko aur saaf
    // wajah batao — order banta hi nahi.
    // Fresh stock mil na sake (network/server error) to local
    // cached stock se check karo; tab bhi kam ho to roko.
    for (final item in items) {
      if (item.isService) continue;

      final freshStock =
          await _repo.fetchProductStock(item.product.id);

      // Fresh stock na mile to local cached stock se check karo.
      // ProductController na mila to cart wale product ka stock lo.
      int localStock = item.product.stock;
      try {
        localStock = Get.find<ProductController>()
            .allProducts
            .firstWhere(
              (p) => p.id == item.product.id,
              orElse: () => item.product,
            )
            .stock;
      } catch (_) {}

      final availableStock = freshStock ?? localStock;

      if (availableStock < item.quantity) {
        isPlacing = false;
        update();
        WidgetHelpers.errorSnackbar(
          'Out of Stock',
          '${item.product.displayName(false)} ka stock khatam hai '
          '(bache: $availableStock, chahiye: ${item.quantity}). '
          'Quantity kam karke dobara try karein.',
        );
        return false;
      }
    }

    // ─────────────────────────────────────────────
    // EXISTING repository order creation
    // ─────────────────────────────────────────────
    final order = await _repo.placeOrder(
      userId: _user!.uid,
      userEmail: userData['email'] ?? '',
      phone: whatsapp,
      items: items,
      totalAmount: totalAmount,
      address: address,
      note: note,  

      // NEW
      serviceDataJson: serviceDataJson,
    );

    isPlacing = false;

    if (order != null) {
      orders.insert(0, order);
      update();

        // ─────────────────────────────────────────
  // SYNC DEFAULTS TO PROFILE (IF EMPTY)
  // ─────────────────────────────────────────
  try {
    await Get.find<ProfileController>()
        .syncFromCheckoutIfEmpty(
      address: address,
      phone: whatsapp,
    );
  } catch (e) {
    debugPrint('⚠️ Profile sync skipped: $e');
  }

      // ─────────────────────────────────────────
      // STOCK DEDUCTION (order ke baad)
      // ─────────────────────────────────────────
      // Pehle se fresh check ho chuka hai (upar), ab Appwrite mein
      // stock kam karo. decrementProductStock fresh stock dobara
      // parh kar minus karta hai — local cached stock se nahi.
      // NOTE: Appwrite mein transaction nahi hota, is liye ye
      // best-effort hai; fail ho to order phir bhi bana rehta hai
      // aur warning log hoti hai (pehle jaisa behaviour).
      for (final cartItem in items) {
        try {
          // Service products don't use normal stock
          if (cartItem.isService) {
            continue;
          }

          final newStock = await _repo.decrementProductStock(
            cartItem.product.id,
            cartItem.quantity,
          );

          // Appwrite update na ho sake to local model ko purane
          // tareeqe se update karo (sirf screen par dikhane ke liye).
          final localStock = newStock ??
              (() {
                try {
                  final ctrl = Get.find<ProductController>();
                  final idx = ctrl.allProducts.indexWhere(
                    (p) => p.id == cartItem.product.id,
                  );
                  return (idx != -1
                          ? ctrl.allProducts[idx].stock
                          : cartItem.product.stock) -
                      cartItem.quantity;
                } catch (_) {
                  return cartItem.product.stock - cartItem.quantity;
                }
              })().clamp(0, 999999);

          try {
            final ctrl = Get.find<ProductController>();

            final idx = ctrl.allProducts.indexWhere(
              (p) => p.id == cartItem.product.id,
            );

            if (idx != -1) {
              final p = ctrl.allProducts[idx];

              ctrl.allProducts[idx] = ProductModel(
                id: p.id,
                name: p.name,
                nameUr: p.nameUr,
                price: p.price,
                imageId: p.imageId,
                categoryId: p.categoryId,
                description: p.description,
                descriptionUr: p.descriptionUr,
                unit: p.unit,
                isAvailable: p.isAvailable,
                isFeatured: p.isFeatured,
                stock: localStock,

                // IMPORTANT: preserve new fields
                serviceType: p.serviceType,
                cylinderSize: p.cylinderSize,
                brand: p.brand,
                brandUr: p.brandUr,
              );

              ctrl.update();
            }
          } catch (_) {}

          if (newStock == null) {
            print(
              '⚠️ Stock deduct failed (Appwrite): '
              '${cartItem.product.id} — local stock $localStock rakha',
            );
          }
        } catch (e) {
          print(
            '⚠️ Stock deduct failed: '
            '${cartItem.product.id}: $e',
          );
        }
      }

      WidgetHelpers.successSnackbar(
        'Order Placed',
        'Your order has been placed successfully',
      );

      return true;
    }
  } catch (e) {
    print('❌ placeOrder error: $e');
  }

  isPlacing = false;
  update();

  WidgetHelpers.errorSnackbar(
    'Error',
    'Failed to place order. Try again.',
  );

  return false;
}

  String statusLabel(OrderStatus s) {
    switch (s) {
      case OrderStatus.pending:   return 'Pending';
      case OrderStatus.confirmed: return 'Confirmed';
      case OrderStatus.preparing: return 'Preparing';
      case OrderStatus.delivered: return 'Delivered';
      case OrderStatus.cancelled: return 'Cancelled';
    }
  }

  Color statusColor(OrderStatus s) {
    switch (s) {
      case OrderStatus.pending:   return const Color(0xFFFF9800);
      case OrderStatus.confirmed: return const Color(0xFF2196F3);
      case OrderStatus.preparing: return const Color(0xFF9C27B0);
      case OrderStatus.delivered: return const Color(0xFF4CAF50);
      case OrderStatus.cancelled: return const Color(0xFFF44336);
    }
  }
}