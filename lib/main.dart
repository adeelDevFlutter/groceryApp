



// import 'package:firebase_core/firebase_core.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:get/get.dart';
// import 'package:get_storage/get_storage.dart';
// import 'package:grocery_app/controllers/favourate_controller.dart';
// import 'package:grocery_app/controllers/language_controller.dart';
// import 'package:grocery_app/core/bindings/initial_binding.dart';
// import 'package:grocery_app/core/localization/app_translation.dart';
// import 'package:grocery_app/core/routes/app_pages.dart';
// import 'package:grocery_app/core/routes/app_routes.dart';
// import 'package:grocery_app/core/services/appwrite_service.dart';
// import 'package:grocery_app/core/services/connectivity_service.dart';
// import 'package:grocery_app/core/services/guest_mode_service.dart';
// import 'package:grocery_app/core/services/local_db_service.dart';
// import 'package:grocery_app/core/services/notification_service.dart';
// import 'package:grocery_app/core/services/permission_service.dart';
// import 'package:grocery_app/core/services/voice_agent_service.dart';
// import 'package:grocery_app/core/theme/app_theme.dart';
// import 'package:grocery_app/data/models/product_model_adapter.dart';
// import 'package:grocery_app/data/reposetories/product_repository.dart';
// import 'package:grocery_app/firebase_options.dart';
// import 'package:hive_flutter/hive_flutter.dart';

// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();

//   // ✅ Lock orientation to portrait
//   await SystemChrome.setPreferredOrientations([
//     DeviceOrientation.portraitUp,
//     DeviceOrientation.portraitDown,
//   ]);

//   // ✅ 1. Firebase first — required for auth check
//   await Firebase.initializeApp(
//     options: DefaultFirebaseOptions.currentPlatform,
//   );

//   // ✅ 2. Hive — fast, local, synchronous-ish
//   await Hive.initFlutter();
//   Hive.registerAdapter(ProductModelAdapter());
//    await GetStorage.init('credentials');
//    Get.put(LanguageController(), permanent: true);
//    final localDb = await LocalDbService().init();
//   Get.put(localDb, permanent: true);
  
//   final productRepo = ProductRepository(localDb);
//   Get.put(productRepo, permanent: true);// ← Add this
 

//   // ✅ 3. Run app immediately — don't block on network calls
//   runApp(const GroceryApp());

//   // ✅ 4. Init remaining services AFTER app renders
//   //    These run in background without blocking the UI
//   _initBackgroundServices();
// }

// Future<void> _initBackgroundServices() async {
//   try {
//     final localDb = await LocalDbService().init();
//     Get.put(localDb, permanent: true);
//     Get.put(ConnectivityService(), permanent: true);
//     Get.put(GuestService(), permanent: true);
//     Get.put(VoiceAgentService(), permanent: true);
//     // Get.put(LanguageController(), permanent: true);
//     await PermissionService.requestOnFirstLaunch();

//     // These can fail silently — not critical for app launch
//     await Future.wait([
//       AppwriteService.init(),
//       NotificationService.init(),
//     ]).catchError((e) => print('⚠️ Background service init: $e'));
//   } catch (e) {
//     print('❌ Background init error: $e');
//   }
// }

// // class GroceryApp extends StatelessWidget {
// //   const GroceryApp({super.key});

// //   @override
// //   Widget build(BuildContext context) {
// //     return GetMaterialApp(
// //       debugShowCheckedModeBanner: false,
// //       title: 'Grocery Ghar',
      
// //        translations:       AppTranslations(),
// //   locale:             Get.find<LanguageController>().isUrdu.value
// //                           ? const Locale('ur', 'PK')
// //                           : const Locale('en', 'US'),
// //   fallbackLocale:     const Locale('en', 'US'),
// //       theme:          AppTheme.lightTheme,
// //       darkTheme:      AppTheme.lightTheme,
// //       themeMode:      ThemeMode.system,
// //       initialRoute:   AppRoutes.splash,
// //       initialBinding: InitialBinding(), // ✅ only AuthController permanent
// //       getPages:       AppPages.routes,
// //     );
// //   }
// // }

// class GroceryApp extends StatelessWidget {
//   const GroceryApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return GetBuilder<LanguageController>(  // ← wrap with GetBuilder
//       builder: (langCtrl) => GetMaterialApp(
//         debugShowCheckedModeBanner: false,
//         title: 'Grocery App',
//         translations:   AppTranslations(),
//         locale:         langCtrl.isUrdu.value
//                             ? const Locale('ur', 'PK')
//                             : const Locale('en', 'US'),
//         fallbackLocale: const Locale('en', 'US'),
//         theme:          AppTheme().lightTheme,
//         darkTheme:      AppTheme().darkTheme,
//         themeMode:      ThemeMode.system,
        
//         initialRoute:   AppRoutes.splash,
//         getPages:       AppPages.routes,
//       ),
      
//     );
//   }
// }



import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:grocery_app/controllers/auth_controllers.dart';

import 'package:grocery_app/controllers/favourate_controller.dart';
import 'package:grocery_app/controllers/language_controller.dart';
import 'package:grocery_app/controllers/theme_controller.dart';

import 'package:grocery_app/core/localization/app_translation.dart';
import 'package:grocery_app/core/routes/app_pages.dart';
import 'package:grocery_app/core/routes/app_routes.dart';

import 'package:grocery_app/core/services/appwrite_service.dart';
import 'package:grocery_app/core/services/connectivity_service.dart';
import 'package:grocery_app/core/services/guest_mode_service.dart';
import 'package:grocery_app/core/services/local_db_service.dart';
import 'package:grocery_app/core/services/notification_service.dart';
import 'package:grocery_app/core/services/permission_service.dart';
import 'package:grocery_app/core/services/voice_agent_service.dart';

import 'package:grocery_app/core/theme/app_theme.dart';

import 'package:grocery_app/data/models/product_model_adapter.dart';
import 'package:grocery_app/data/reposetories/product_repository.dart';

import 'package:grocery_app/firebase_options.dart';
import 'package:hive_flutter/hive_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  // FIX (muse branch): the three independent inits below used to
  // run one after another before the first frame. They now run in
  // parallel — Firebase, Hive and GetStorage do not depend on
  // each other — so the app reaches runApp (and the splash
  // screen) sooner. LocalDbService / ProductRepository still
  // init before runApp on purpose: controllers need them the
  // moment the home route loads.
  await Future.wait([
    Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    ),
    Hive.initFlutter(),
    GetStorage.init(),
  ]);

  Hive.registerAdapter(ProductModelAdapter());
 
  

  // GetStorage was already initialised above (in the parallel
  // Future.wait), so the default box is ready here.
  // LanguageController uses GetStorage() and is created below.
Get.put(
  ThemeController(),
  permanent: true,
);

Get.put(AuthController(), permanent: true);

  // ─────────────────────────────────────────────
  // 5. Language Controller
  //
  // Create BEFORE runApp so the saved language
  // is available before the UI starts.
  // ─────────────────────────────────────────────
  final languageController = Get.put(
    LanguageController(),
    permanent: true,
  );
  final localDb = await LocalDbService().init();

  Get.put(
    localDb,
    permanent: true,
  );
  final productRepo = ProductRepository(localDb);

  Get.put(
    productRepo,
    permanent: true,
  );

  // ─────────────────────────────────────────────
  // 8. Get saved language
  //
  // LanguageController has already loaded the
  // saved value from GetStorage.
  // ─────────────────────────────────────────────
  final initialLocale = languageController.isUrdu.value
      ? const Locale('ur', 'PK')
      : const Locale('en', 'US');

  runApp(
    GroceryApp(
      initialLocale: initialLocale,
    ),
  );
  _initBackgroundServices();
}



Future<void> _initBackgroundServices() async {
  try {
    // NOTE:
    // LocalDbService is already initialized in main().
    // We don't need to initialize it again here.

    // Connectivity
    if (!Get.isRegistered<ConnectivityService>()) {
      Get.put(
        ConnectivityService(),
        permanent: true,
      );
    }

    // Guest service
    if (!Get.isRegistered<GuestService>()) {
      Get.put(
        GuestService(),
        permanent: true,
      );
    }

    // Voice agent
    if (!Get.isRegistered<VoiceAgentService>()) {
      Get.put(
        VoiceAgentService(),
        permanent: true,
      );
    }

    // Permission request
    await PermissionService.requestOnFirstLaunch();

    // Non-critical background services
    await Future.wait([
      AppwriteService.init(),
      NotificationService.init(),
    ]).catchError(
      (e) {
        debugPrint(
          '⚠️ Background service init error: $e',
        );
      },
    );
  } catch (e) {
    debugPrint(
      '❌ Background initialization error: $e',
    );
  }
}

class GroceryApp extends StatelessWidget {
  final Locale initialLocale;

  const GroceryApp({
    super.key,
    required this.initialLocale,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeController themeController =
        Get.find<ThemeController>();

    return GetBuilder<LanguageController>(
      builder: (langCtrl) {
        return Obx(
          () => GetMaterialApp(
            debugShowCheckedModeBanner: false,

            title: 'Grocery App',

            translations: AppTranslations(),

            locale: initialLocale,

            fallbackLocale: const Locale(
              'en',
              'US',
            ),

            theme: AppTheme().lightTheme,

            darkTheme: AppTheme().darkTheme,

            themeMode: themeController.flutterThemeMode,

            initialRoute: AppRoutes.splash,

            getPages: AppPages.routes,
          ),
        );
      },
    );
  }
}