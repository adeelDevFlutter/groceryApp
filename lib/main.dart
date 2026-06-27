// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:get_storage/get_storage.dart';
// import 'package:grocery_app/controllers/cart_controller.dart';
// import 'package:grocery_app/controllers/favourate_controller.dart';
// import 'package:grocery_app/controllers/order_controller.dart';
// import 'package:grocery_app/core/routes/app_pages.dart';
// import 'package:grocery_app/core/routes/app_routes.dart';
// import 'package:grocery_app/core/services/app_entry_service.dart';
// import 'package:grocery_app/core/services/appwrite_service.dart';
// import 'package:grocery_app/core/theme/app_theme.dart';
// import 'package:grocery_app/firebase_options.dart';



// void main() async {

//   WidgetsFlutterBinding.ensureInitialized();
    
//   await Firebase.initializeApp(
//     options: DefaultFirebaseOptions.currentPlatform,
//   );
  
//   AppwriteService.init();
//   await GetStorage.init();
//    Get.put(CartController());
//    Get.lazyPut<FavouritesController>(() => FavouritesController(), fenix: true);
   

//   // Get.put(OrderController());

//   runApp(const GroceryApp());
// }

// class GroceryApp extends StatelessWidget {
//   const GroceryApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return GetMaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: 'Grocery App',
//       theme: AppTheme.lightTheme,
//       initialRoute: AppRoutes.splash,
//       getPages: AppPages.routes,
//     );
//   }
// }



// lib/main.dart
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:grocery_app/core/routes/app_pages.dart';
import 'package:grocery_app/core/routes/app_routes.dart';
import 'package:grocery_app/core/services/appwrite_service.dart';
import 'package:grocery_app/core/services/connectivity_service.dart';
import 'package:grocery_app/core/services/local_db_service.dart';
import 'package:grocery_app/core/services/notification_service.dart';
import 'package:grocery_app/core/theme/app_theme.dart';
import 'package:grocery_app/firebase_options.dart';

// lib/main.dart
import 'package:grocery_app/data/models/product_model_adapter.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart'; // ← change this

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
   await NotificationService.init();

  await Hive.initFlutter();
  Hive.registerAdapter(ProductModelAdapter()); // ← same call, different import

  final localDb = await LocalDbService().init();
  // main.dart — add AFTER localDb init, REMOVE after first run
// await localDb.clearProductCache();
// print('🗑️ Cache cleared for fresh start');
  await AppwriteService.init();

  Get.put(localDb, permanent: true);
  Get.put(ConnectivityService(), permanent: true);

  runApp(const GroceryApp());
}

class GroceryApp extends StatelessWidget {
  const GroceryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Grocery App',
      theme:     AppTheme.lightTheme,
      darkTheme: AppTheme.lightTheme,
      themeMode: ThemeMode.system,
      initialRoute: AppRoutes.splash,
      getPages:    AppPages.routes,
    );
  }
}