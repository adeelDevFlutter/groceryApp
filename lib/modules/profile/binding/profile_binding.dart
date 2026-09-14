// lib/modules/profile/bindings/profile_binding.dart
import 'package:get/get.dart';

import 'package:grocery_app/controllers/profile_controllers.dart';

class ProfileBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ProfileController());

  }
}