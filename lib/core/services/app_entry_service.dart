import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_storage/get_storage.dart';

import '../routes/app_routes.dart';

class AppEntryService {

  static String getInitialRoute() {

    final box = GetStorage();

    final bool onboardingSeen =
        box.read('onboardingSeen') ?? false;

    final user = FirebaseAuth.instance.currentUser;

    /// USER LOGGED IN
    if (user != null) {
      return AppRoutes.navigation;
    }

    /// FIRST TIME USER
    if (!onboardingSeen) {
      return AppRoutes.onboarding;
    }

    /// RETURNING USER
    return AppRoutes.login;
  }
}