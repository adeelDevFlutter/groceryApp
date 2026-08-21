// // lib/controllers/language_controller.dart
// import 'dart:ui';
// import 'package:get/get.dart';
// import 'package:get_storage/get_storage.dart';

// class LanguageController extends GetxController {
//   final _box = GetStorage();
//   static const _key = 'app_language';
//   static const _languageAskedKey = 'language_selected';

//   final RxBool isUrdu = false.obs;

//   @override
//   void onInit() {
//     super.onInit();
//     // Load saved language
//     final saved = _box.read<String>(_key) ?? 'en_US';
//     isUrdu.value = saved == 'ur_PK';
//     _applyLanguage(saved);
//   }

//   bool get isRtl => isUrdu.value;

//   String get currentLocale => isUrdu.value ? 'ur_PK' : 'en_US';

//   String get currentLanguageName =>
//       isUrdu.value ? 'اردو' : 'English';

//   void toggleLanguage() {
//     isUrdu.value = !isUrdu.value;
//     final locale = isUrdu.value ? 'ur_PK' : 'en_US';
//     _box.write(_key, locale);
//     _applyLanguage(locale);
//     update();
//   }

//   void setUrdu() {
//     if (isUrdu.value) return;
//     isUrdu.value = true;
//     _box.write(_key, 'ur_PK');
//     _applyLanguage('ur_PK');
//     update();
//   }

//   void setEnglish() {
//     if (!isUrdu.value) return;
//     isUrdu.value = false;
//     _box.write(_key, 'en_US');
//     _applyLanguage('en_US');
//     update();
//   }

//   void _applyLanguage(String locale) {
//     final parts = locale.split('_');
//     Get.updateLocale(Locale(parts[0], parts[1]));
//   }

//   bool get hasSelectedLanguage =>
//     _box.read(_languageAskedKey) ?? false;

// void markLanguageSelected() {
//   _box.write(_languageAskedKey, true);
// }
// }


// import 'dart:ui';

// import 'package:get/get_core/src/get_main.dart';
// import 'package:get/get_navigation/src/extension_navigation.dart';
// import 'package:get/get_rx/src/rx_types/rx_types.dart';
// import 'package:get/get_state_manager/src/simple/get_controllers.dart';
// import 'package:get_storage/get_storage.dart';

// class LanguageController extends GetxController {
//   final _box = GetStorage();

//   static const _languageKey = 'app_language';
//   static const _selectedKey = 'language_selected';

//   final RxBool isUrdu = false.obs;

//   @override
//   void onInit() {
//     super.onInit();

//     final saved = _box.read<String>(_languageKey) ?? 'en_US';

//     isUrdu.value = saved == 'ur_PK';

//     Get.updateLocale(
//       isUrdu.value
//           ? const Locale('ur', 'PK')
//           : const Locale('en', 'US'),
//     );
//   }

//   bool get hasSelectedLanguage =>
//       _box.read(_selectedKey) ?? false;

//   void markLanguageSelected() {
//     _box.write(_selectedKey, true);
//   }

//   void toggleLanguage() {
//     if (isUrdu.value) {
//       setEnglish();
//     } else {
//       setUrdu();
//     }
//   }

//   void setEnglish() {
//     isUrdu.value = false;

//     _box.write(_languageKey, 'en_US');

//     Get.updateLocale(
//       const Locale('en', 'US'),
//     );

//     update();
//   }

//   void setUrdu() {
//     isUrdu.value = true;

//     _box.write(_languageKey, 'ur_PK');

//     Get.updateLocale(
//       const Locale('ur', 'PK'),
//     );

//     update();
//   }
// }



import 'dart:ui';

import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:get_storage/get_storage.dart';

class LanguageController extends GetxController {
  final _box = GetStorage();

  static const _languageKey = 'app_language';
  static const _selectedKey = 'language_selected';

  final RxBool isUrdu = false.obs;

  @override
  void onInit() {
    super.onInit();

    final saved = _box.read<String>(_languageKey) ?? 'en_US';

    isUrdu.value = saved == 'ur_PK';

    Get.updateLocale(
      isUrdu.value
          ? const Locale('ur', 'PK')
          : const Locale('en', 'US'),
    );
  }

  bool get hasSelectedLanguage =>
      _box.read(_selectedKey) ?? false;

  void markLanguageSelected() {
    _box.write(_selectedKey, true);
  }

  void toggleLanguage() {
    if (isUrdu.value) {
      setEnglish();
      
    } else {
      setUrdu();
    }
  }

  void setEnglish() {
    isUrdu.value = false;

    _box.write(_languageKey, 'en_US');

    Get.updateLocale(
      const Locale('en', 'US'),
    );

    update();
  }

  void setUrdu() {
    isUrdu.value = true;

    _box.write(_languageKey, 'ur_PK');

    Get.updateLocale(
      const Locale('ur', 'PK'),
    );

    update();
  }
}