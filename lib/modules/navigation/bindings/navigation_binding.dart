// // lib/modules/navigation/bindings/navigation_binding.dart
// import 'package:get/get.dart';
// import 'package:grocery_app/controllers/auth_controllers.dart';
// import 'package:grocery_app/controllers/cart_controller.dart';
// import 'package:grocery_app/controllers/favourate_controller.dart';
// import 'package:grocery_app/controllers/navigation_controller.dart';
// import 'package:grocery_app/controllers/order_controller.dart';        // ← add
// import 'package:grocery_app/controllers/product_controller.dart';
// import 'package:grocery_app/controllers/profile_controllers.dart';
// import 'package:grocery_app/core/services/connectivity_service.dart';
// import 'package:grocery_app/core/services/guest_mode_service.dart';
// import 'package:grocery_app/core/services/local_db_service.dart';
// import 'package:grocery_app/data/reposetories/order_repository.dart'; // ← add
// import 'package:grocery_app/data/reposetories/product_repository.dart';

// class NavigationBinding extends Bindings {
//   @override
//   void dependencies() {
//     Get.put(CartController(), permanent: true);
//     Get.put(
//       FavouritesController(Get.find<LocalDbService>()),
//       permanent: true,
//     );
//     Get.put(ProfileController(), permanent: true);
//     Get.put(AuthController(), permanent: true);

//     Get.lazyPut(() => NavigationController());

//     // Get.lazyPut<ProductController>(
//     //   () => ProductController(
//     //     ProductRepository(Get.find<LocalDbService>()),
//     //     Get.find<ConnectivityService>()
//     //   ),
//     //   fenix: true,
//     // );
//     // ✅ Change lazyPut to put so onInit runs immediately
//     Get.put<ProductController>(
//       ProductController(
//         ProductRepository(Get.find<LocalDbService>()),
//         Get.find<ConnectivityService>(),
//       ),
//       permanent: true,
//     );


//     // ── Add this ──────────────────────────────────────────
//     Get.lazyPut<OrderController>(
//       () => OrderController(OrderRepository()),
//       fenix: true,
//     );

//     // Add at the very end of dependencies()
// print('🔍 ProductController registered: ${Get.isRegistered<ProductController>()}');
// print('🔍 ProductController instance: ${Get.find<ProductController>()}');
//   }
// }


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