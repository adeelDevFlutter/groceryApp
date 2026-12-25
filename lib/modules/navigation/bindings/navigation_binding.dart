import 'package:get/get.dart';
import 'package:grocery_app/controllers/auth_controllers.dart';
import 'package:grocery_app/controllers/cart_controller.dart';
import 'package:grocery_app/controllers/contact_controller.dart';
import 'package:grocery_app/controllers/favourate_controller.dart';
import 'package:grocery_app/controllers/navigation_controller.dart';
import 'package:grocery_app/controllers/order_controller.dart';
import 'package:grocery_app/controllers/product_controller.dart';
import 'package:grocery_app/controllers/profile_controllers.dart';
import 'package:grocery_app/data/reposetories/order_repository.dart';
import 'package:grocery_app/data/reposetories/product_repository.dart';

class NavigationBinding extends Bindings {
  @override
  void dependencies() {
    // ✅ All scoped to navigation — dies on logout, recreated on login
    Get.lazyPut(() => CartController());
    Get.lazyPut(() => FavouritesController(Get.find()), fenix: true);
    Get.lazyPut(() => ProfileController());
    Get.lazyPut(() => ProductController(
  ProductRepository(Get.find()),
  Get.find(),
), fenix: true);
Get.lazyPut(  () => ContactController(), fenix: true);
Get.lazyPut(() => OrderRepository());
    Get.lazyPut(() => OrderController());
    Get.lazyPut(() => NavigationController());
    // AuthController stays permanent (already put in main)
  }
}