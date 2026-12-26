import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/product_controller.dart';
import 'package:grocery_app/core/services/notification_service.dart';
import 'package:grocery_app/controllers/profile_controllers.dart';
import 'package:grocery_app/core/constants/delevery_constants.dart';
import 'package:grocery_app/core/constants/widgetHelpers.dart';
import 'package:grocery_app/core/services/appwrite_auth_service.dart';
import 'package:grocery_app/core/services/connectivity_service.dart';
import 'package:grocery_app/data/models/cart_model.dart';
import 'package:grocery_app/data/models/order_model.dart';
import 'package:grocery_app/data/models/product_model.dart';
import 'package:grocery_app/data/reposetories/order_repository.dart';
import 'package:grocery_app/data/reposetories/product_repository.dart';

class OrderController extends GetxController {
  final OrderRepository _repo = OrderRepository();

  List<OrderModel> orders = [];
  bool isLoading = false;
  bool isPlacing = false;
  // Agle page ke orders bache hain ya nahi (pagination).
  bool hasMoreOrders = true;


  User? get _user => FirebaseAuth.instance.currentUser;

  @override
  void onInit() {
    super.onInit();
    loadOrders();
  }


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
    // FIX 15 (muse branch): orders Appwrite user ID se aate hain
    // (Firebase UID se NAHI — Appwrite `user:` permission sirf
    // apni ID se match karta hai). Session na ho (purana login,
    // logout ke baad) to pehle restore / Remember Me se dobara
    // banane ki koshish karo; na bane to history khali dikhao,
    // crash ya 401 loop nahi.
    final appwriteUserId =
        await AppwriteAuthService.ensureSessionForCurrentUser(
      firebaseEmail: _user?.email,
    );
    if (appwriteUserId == null) {
      orders = [];
      hasMoreOrders = false;
      isLoading = false;
      update();
      return;
    }

    final result = await _repo.getOrdersByUser(appwriteUserId);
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
    final appwriteUserId =
        await AppwriteAuthService.ensureSessionForCurrentUser(
      firebaseEmail: _user?.email,
    );
    if (appwriteUserId == null) return;

    final result = await _repo.getOrdersByUser(
      appwriteUserId,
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
  // DELIVERY SLOT (muse branch): 'ASAP' ya
  // 'YYYY-MM-DD|HH:MM-HH:MM'. Khali ho to ASAP.
  String deliverySlot = '',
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

  // MINIMUM ORDER (aakhri hifazati rok — cart, WhatsApp aur
  // voice teeno yahin aate hain): saaman ki qeemat Rs 1,000
  // se kam ho to order nahi jayega.
  final itemsSubtotal =
      items.fold(0.0, (sum, e) => sum + e.totalPrice);
  if (itemsSubtotal < DeliveryConstants.minimumOrderAmount) {
    Get.snackbar(
      'minimum_order_msg'.trParams({
        'amount': (DeliveryConstants.minimumOrderAmount -
                itemsSubtotal)
            .toStringAsFixed(0),
      }),
      '',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.orange,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 3),
    );
    return false;
  }

  // FIX 15 (muse branch): order banane se pehle Appwrite session
  // tayyar karo. Session na ho to order 401 par fail hone ki
  // bajaye user ko saaf wajah batao — ek dafa logout karke
  // dobara login karne se session ban jata hai.
  final appwriteUserId =
      await AppwriteAuthService.ensureSessionForCurrentUser(
    firebaseEmail: _user!.email,
  );
  if (appwriteUserId == null) {
    WidgetHelpers.errorSnackbar(
      'Order nahi ban saka',
      'Appwrite session nahi bana — ek dafa logout karke dobara '
      'login karein, phir order karein.',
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
    // FIX 23 (muse branch): TAAZA imageId — order banne se pehle
    // ─────────────────────────────────────────────
    // Cart ke products Hive cache se bhi aa sakte hain (6 ghante
    // tak purane). Brand swap (Dec 5) ke baad purane imageId wali
    // files bucket se delete ho chuki hain (live check: Banana /
    // Potato ke purane imageId 404 dete hain) — is liye cart wale
    // purane imageId se bana order history mein image nahi
    // dikhata. Har item ka taaza imageId EK query mein lao;
    // SIRF imageId badlo — price/qty/name waisa hi rahe.
    // Fetch fail ho to cart jaisa hai waisa hi order banega —
    // order kabhi image ki wajah se nahi rukega.
    List<CartModel> orderItems = items;
    try {
      final fresh = await Get.find<ProductRepository>()
          .getProductsByIds(
        items.map((e) => e.product.id).toList(),
      );
      if (fresh.isNotEmpty) {
        final byId = {for (final p in fresh) p.id: p};
        orderItems = items.map((e) {
          final p = byId[e.product.id];
          final freshImageId = p?.imageId.trim() ?? '';
          if (freshImageId.isEmpty ||
              freshImageId == e.product.imageId) {
            return e;
          }
          final old = e.product;
          return CartModel(
            product: ProductModel(
              id: old.id,
              name: old.name,
              nameUr: old.nameUr,
              price: old.price,
              // DISCOUNT (muse branch): SIRF imageId badlo —
              // purani discount hi rakho, taaki user ko cart
              // mein dikhi price hi charge ho (taaza discount
              // agle load par lagega, order ke beech mein nahi).
              discountPercent: old.discountPercent,
              imageId: freshImageId,
              categoryId: old.categoryId,
              description: old.description,
              descriptionUr: old.descriptionUr,
              unit: old.unit,
              isAvailable: old.isAvailable,
              isFeatured: old.isFeatured,
              stock: old.stock,
              serviceType: old.serviceType,
              cylinderSize: old.cylinderSize,
              brand: old.brand,
              brandUr: old.brandUr,
            ),
            quantity: e.quantity,
            cylinderData: e.cylinderData,
            photocopyData: e.photocopyData,
          );
        }).toList();
      }
    } catch (e) {
      debugPrint('⚠️ Order image refresh failed, cart as-is: $e');
    }

    // ─────────────────────────────────────────────
    // EXISTING repository order creation
    // ─────────────────────────────────────────────
    // userId yahan Appwrite user ID hai (upar ensure kiya gaya),
    // Firebase UID nahi — Appwrite `user:` permission sirf apni
    // ID se match karta hai.
    final order = await _repo.placeOrder(
      userId: appwriteUserId,
      userEmail: userData['email'] ?? '',
      phone: whatsapp,
      items: orderItems,
      totalAmount: totalAmount,
      address: address,
      note: note,
      deliverySlot: deliverySlot,

      // NEW
      serviceDataJson: serviceDataJson,
    );

    isPlacing = false;

    if (order != null) {
      // "Order mil gaya" notification — peeche chalti hai,
      // order flow nahi rukta.
      // Pehle token taza save, phir notification call —
      // Function user_tokens se token parhti hai.
      NotificationService.saveTokenForCurrentUser().then(
        (_) => NotificationService.notifyOrderPlaced(order.id),
      );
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
                discountPercent: p.discountPercent,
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

  // ── USER CANCEL (muse branch, Dec 2026) ─────────────
  // ADMIN CONTRACT: sirf PENDING order cancel ho sakta hai
  // (confirmed ke baad nahi). Repository status 'cancelled'
  // karta hai + statusHistory mein 'cancelled' append karta
  // hai. Kamyabi par history dobara load karo taaki timeline
  // foran red cancelled state dikhaye.
  Future<bool> cancelOrder(OrderModel order) async {
    if (order.status != OrderStatus.pending) return false;

    final ok = await _repo.cancelOrder(order);
    if (!ok) {
      WidgetHelpers.errorSnackbar(
        'error'.tr,
        'cancel_failed'.tr,
      );
      return false;
    }

    await loadOrders();

    WidgetHelpers.successSnackbar(
      'order_cancelled'.tr,
      'order_cancelled_msg'.tr,
    );
    return true;
  }

  String statusLabel(OrderStatus s) {    switch (s) {
      case OrderStatus.pending:   return 'Pending';
      case OrderStatus.confirmed: return 'Confirmed';
      case OrderStatus.preparing: return 'Preparing';
      case OrderStatus.onTheWay:  return 'On the way';
      case OrderStatus.delivered: return 'Delivered';
      case OrderStatus.cancelled: return 'Cancelled';
    }
  }

  Color statusColor(OrderStatus s) {
    switch (s) {
      case OrderStatus.pending:   return const Color(0xFFFF9800);
      case OrderStatus.confirmed: return const Color(0xFF2196F3);
      case OrderStatus.preparing: return const Color(0xFF9C27B0);
      case OrderStatus.onTheWay:  return const Color(0xFF00ACC1);
      case OrderStatus.delivered: return const Color(0xFF4CAF50);
      case OrderStatus.cancelled: return const Color(0xFFF44336);
    }
  }
}