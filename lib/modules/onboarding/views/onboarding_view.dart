import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:grocery_app/core/routes/app_routes.dart';



class OnboardingView extends StatelessWidget {
  const OnboardingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            final box = GetStorage();

box.write('onboardingSeen', true);

Get.offAllNamed(AppRoutes.login);
          },
          child: const Text('Continue'),
        ),
      ),
    );
  }
}