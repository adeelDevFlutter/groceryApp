import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:grocery_app/controllers/auth_controllers.dart';
import 'package:grocery_app/controllers/banner_controller.dart';
import 'package:grocery_app/controllers/review_controller.dart';

import 'package:grocery_app/controllers/favourate_controller.dart';
import 'package:grocery_app/controllers/language_controller.dart';
import 'package:grocery_app/controllers/theme_controller.dart';

import 'package:grocery_app/core/localization/app_translation.dart';
import 'package:grocery_app/core/routes/app_pages.dart';
import 'package:grocery_app/core/routes/app_routes.dart';

import 'package:grocery_app/core/services/appwrite_auth_service.dart';
import 'package:grocery_app/core/services/appwrite_recovery_link_service.dart';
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

  // CRASH REPORT (Firebase Crashlytics, free): Flutter ki
  // ghaltiyan aur baqi uncaught errors khud report ho jayen,
  // taaki user ke phone par crash ho to humein pata chal jaye.
  FlutterError.onError =
      FirebaseCrashlytics.instance.recordFlutterFatalError;
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack,
        fatal: true);
    return true;
  };

  Hive.registerAdapter(ProductModelAdapter());
 
  
  // GetStorage was already initialised above (in the parallel
  // LanguageController uses GetStorage() and is created below.
Get.put(
  ThemeController(),
  permanent: true,
);

Get.put(AuthController(), permanent: true);

  // ─────────────────────────────────────────────
  // 5. Language Controller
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

  // REVIEWS (muse branch, Dec 2026): runApp se pehle — product
  // card/detail cached average ke liye controller maujood ho.
  Get.put(
    ReviewController(),
    permanent: true,
  );

  // PUBLICITY BANNER (muse branch, Dec 2026): home par
  // search ke neeche banner — cache se foran, phir
  // background refresh. Featured ka auto-slide banner
  // honay par band hota hai (screen par aik hi cheez hile).
  Get.put(
    BannerController(),
    permanent: true,
  );

  // ─────────────────────────────────────────────
  // 8. Get saved language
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

    // REVIEWS (muse branch, Dec 2026): permanent — product
    // card/detail dono cached average yahin se parhte hain
    // (card khud koi query nahi karta, sirf cache dekhta hai).
    if (!Get.isRegistered<ReviewController>()) {
      Get.put(
        ReviewController(),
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

    // FIX 15 (muse branch): purana Appwrite email session wapas
    // lao (agar user pehle login kar chuka hai to session SDK mein
    // save hai), taaki order history bina dobara login ke dikhe.
    // Anonymous session ho to restoreSession() null deta hai.
    await AppwriteAuthService.restoreSession();

    // FIX 21 (muse branch): password recovery deep link suno —
    // email wale link par click karne se app khul kar reset
    // password screen par le jati hai.
    await AppwriteRecoveryLinkService.init();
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

            // FIX 31 (muse branch): Fix 26 wala text scaler clamp
            // HATA diya gaya — `MediaQuery.withClampedTextScaling`
            // (min 1.0 / max 1.3) is Flutter version par app ko
            // crash karata hai: `TextScaler.clamp` mein assertion
            // `maxScale > minScale` fail hoti hai (Flutter issue
            // #174828 — theek values par bhi, root builder mein
            // clamp + BottomNavigationBar ke saath), phir
            // navigation bar 99245 pixels overflow karta hai.
            // Bari font setting se overflow ka masla baad mein
            // kisi safe tareeqe se dekha jayega (per-widget
            // Flexible/layout) — crash ke badle mein kabhi nahi.
            // Is liye builder yahan bilkul nahi hai: GetMaterialApp
            // ka default MediaQuery waisa hi chalta hai jaisa
            // Fix 26 se pehle tha.
            initialRoute: AppRoutes.splash,

            getPages: AppPages.routes,
          ),
        );
      },
    );
  }
}