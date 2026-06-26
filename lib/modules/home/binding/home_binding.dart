// // lib/modules/home/bindings/home_binding.dart
// import 'package:get/get.dart';
// import 'package:grocery_app/controllers/product_controller.dart';
// import 'package:grocery_app/core/services/connectivity_service.dart';
// import 'package:grocery_app/core/services/local_db_service.dart';
// import 'package:grocery_app/data/reposetories/product_repository.dart';


// class HomeBinding extends Bindings {
//   @override
//   void dependencies() {
//     Get.lazyPut<ProductController>(
//       () => ProductController(
//         ProductRepository(Get.find<LocalDbService>()),
//         Get.find<ConnectivityService>()
//       ),
//       fenix: true,
//     );
//   }
// }