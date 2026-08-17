import 'package:get/get.dart';
import 'package:grocery_app/controllers/auth_controllers.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    
    
    // ✅ Only auth is permanent — everything else is navigation-scoped
        Get.lazyPut<AuthController>(
      () => AuthController(),
      fenix: true,
    );
  }
}