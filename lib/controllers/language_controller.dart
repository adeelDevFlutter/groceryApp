

//     Get.updateLocale(
//       isUrdu.value
//           ? const Locale('ur', 'PK')
//           : const Locale('en', 'US'),


//     Get.updateLocale(


//     Get.updateLocale(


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