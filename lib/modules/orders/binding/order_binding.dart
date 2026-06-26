// lib/modules/orders/bindings/order_binding.dart
import 'package:get/get.dart';
import 'package:grocery_app/controllers/order_controller.dart';
import 'package:grocery_app/data/reposetories/order_repository.dart';

class OrderBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<OrderController>(
      () => OrderController(OrderRepository()),
    );
  }
}