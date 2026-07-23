
// // lib/main.dart
// import 'package:firebase_core/firebase_core.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:get_storage/get_storage.dart';
// import 'package:grocery_app/core/routes/app_pages.dart';
// import 'package:grocery_app/core/routes/app_routes.dart';
// import 'package:grocery_app/core/services/appwrite_service.dart';
// import 'package:grocery_app/core/services/connectivity_service.dart';
// import 'package:grocery_app/core/services/guest_mode_service.dart';
// import 'package:grocery_app/core/services/local_db_service.dart';
// import 'package:grocery_app/core/services/notification_service.dart';
// import 'package:grocery_app/core/theme/app_theme.dart';
// import 'package:grocery_app/firebase_options.dart';

// // lib/main.dart
// import 'package:grocery_app/data/models/product_model_adapter.dart';
// import 'package:hive/hive.dart';
// import 'package:hive_flutter/hive_flutter.dart'; // ← change this

// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();

//   await Firebase.initializeApp(
//     options: DefaultFirebaseOptions.currentPlatform,
//   );
//    await NotificationService.init();

//   await Hive.initFlutter();
//   Hive.registerAdapter(ProductModelAdapter()); // ← same call, different import

//   final localDb = await LocalDbService().init();
//   // main.dart — add AFTER localDb init, REMOVE after first run
// // await localDb.clearProductCache();
// // print('🗑️ Cache cleared for fresh start');
//   await AppwriteService.init();

//   Get.put(localDb, permanent: true);
//   Get.put(ConnectivityService(), permanent: true);
//   Get.put(GuestService(), permanent: true);

//   runApp(const GroceryApp());
// }

// class GroceryApp extends StatelessWidget {
//   const GroceryApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return GetMaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: 'Grocery App',
//       theme:     AppTheme.lightTheme,
//       darkTheme: AppTheme.lightTheme,
//       themeMode: ThemeMode.system,
//       initialRoute: AppRoutes.splash,
//       getPages:    AppPages.routes,
//     );
//   }
// }



import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:grocery_app/core/bindings/initial_binding.dart';
import 'package:grocery_app/core/routes/app_pages.dart';
import 'package:grocery_app/core/routes/app_routes.dart';
import 'package:grocery_app/core/services/appwrite_service.dart';
import 'package:grocery_app/core/services/connectivity_service.dart';
import 'package:grocery_app/core/services/guest_mode_service.dart';
import 'package:grocery_app/core/services/local_db_service.dart';
import 'package:grocery_app/core/services/notification_service.dart';
import 'package:grocery_app/core/services/voice_agent_service.dart';
import 'package:grocery_app/core/theme/app_theme.dart';
import 'package:grocery_app/data/models/product_model_adapter.dart';
import 'package:grocery_app/firebase_options.dart';
import 'package:hive_flutter/hive_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ Lock orientation to portrait
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // ✅ 1. Firebase first — required for auth check
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // ✅ 2. Hive — fast, local, synchronous-ish
  await Hive.initFlutter();
  Hive.registerAdapter(ProductModelAdapter());
   await GetStorage.init('credentials');

  // ✅ 3. Run app immediately — don't block on network calls
  runApp(const GroceryApp());

  // ✅ 4. Init remaining services AFTER app renders
  //    These run in background without blocking the UI
  _initBackgroundServices();
}

Future<void> _initBackgroundServices() async {
  try {
    final localDb = await LocalDbService().init();
    Get.put(localDb, permanent: true);
    Get.put(ConnectivityService(), permanent: true);
    Get.put(GuestService(), permanent: true);
    Get.put(VoiceAgentService(), permanent: true);

    // These can fail silently — not critical for app launch
    await Future.wait([
      AppwriteService.init(),
      NotificationService.init(),
    ]).catchError((e) => print('⚠️ Background service init: $e'));
  } catch (e) {
    print('❌ Background init error: $e');
  }
}

class GroceryApp extends StatelessWidget {
  const GroceryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Grocery App',
      theme:          AppTheme.lightTheme,
      darkTheme:      AppTheme.lightTheme,
      themeMode:      ThemeMode.system,
      initialRoute:   AppRoutes.splash,
      initialBinding: InitialBinding(), // ✅ only AuthController permanent
      getPages:       AppPages.routes,
    );
  }
}