// lib/modules/auth/bindings/auth_binding.dart
import 'package:get/get.dart';
import 'package:grocery_app/controllers/auth_controllers.dart';

class AuthBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthController>(() => AuthController());
  }
}