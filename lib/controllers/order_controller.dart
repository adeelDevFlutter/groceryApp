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
import 'package:grocery_app/core/constants/appwrite_constants.dart';
import 'package:grocery_app/core/constants/widgetHelpers.dart';
import 'package:grocery_app/core/services/appwrite_service.dart';
import 'package:grocery_app/core/services/connectivity_service.dart';
import 'package:grocery_app/data/models/cart_model.dart';
import 'package:grocery_app/data/models/order_model.dart';
import 'package:grocery_app/data/models/product_model.dart';
import 'package:grocery_app/data/reposetories/order_repository.dart';
import 'package:http/http.dart' as http;

class OrderController extends GetxController {
  final OrderRepository _repo = OrderRepository();

  List<OrderModel> orders = [];
  bool isLoading = false;
  bool isPlacing = false;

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
  if (_user == null) { orders = []; update(); return; }

  // ✅ Don't attempt network call offline
  if (!Get.find<ConnectivityService>().isOnline.value) {
    orders = [];
    update();
    return;
  }

  isLoading = true;
  update();

  try {
    final result = await _repo.getOrdersByUser(_user!.uid);
    result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    orders = result;
  } catch (e) {
    print('❌ loadOrders: $e');
    orders = [];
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
      // EXISTING STOCK DEDUCTION
      // ─────────────────────────────────────────
      for (final cartItem in items) {
        try {
          // Service products don't use normal stock
          if (cartItem.isService) {
            continue;
          }

          final ctrl = Get.find<ProductController>();

          final idx = ctrl.allProducts.indexWhere(
            (p) => p.id == cartItem.product.id,
          );

          final currentStock = idx != -1
              ? ctrl.allProducts[idx].stock
              : cartItem.product.stock;

          final newStock =
              (currentStock - cartItem.quantity).clamp(0, 999999);

          await _updateProductStock(
            cartItem.product.id,
            newStock,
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
              stock: newStock,

              // IMPORTANT: preserve new fields
              serviceType: p.serviceType,
              cylinderSize: p.cylinderSize,
            );

            ctrl.update();
          }

          print(
            '📦 Stock deducted: ${cartItem.product.name} '
            '$currentStock → $newStock',
          );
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

// Add this helper method to OrderController:
Future<void> _updateProductStock(String productId, int stock) async {
  final uri = Uri.parse(
    '${AppwriteService.endpoint}'
    '/databases/${AppwriteConstants.databaseId}'
    '/collections/${AppwriteConstants.productsCollectionId}'
    '/documents/$productId',
  );
  await http.patch(
    uri,
    headers: {
      'X-Appwrite-Project': AppwriteService.projectId,
      'Content-Type': 'application/json',
    },
    body: jsonEncode({'data': {'stock': stock}}),
  );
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