// lib/modules/cart/bindings/cart_binding.dart
import 'package:get/get.dart';
import 'package:grocery_app/controllers/order_controller.dart';
import 'package:grocery_app/data/reposetories/order_repository.dart';

class CartBinding extends Bindings {
  @override
  void dependencies() {
    // Register if not already registered by OrderBinding
    if (!Get.isRegistered<OrderController>()) {
      Get.lazyPut<OrderController>(
        () => OrderController(OrderRepository()),
      );
    }
  }
}