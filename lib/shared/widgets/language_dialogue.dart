import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/language_controller.dart';

class LanguageDialog {
  static Future<void> show() async {
    final controller = Get.find<LanguageController>();

    await Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        title: const Text(
          "Choose Language",
          textAlign: TextAlign.center,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  controller.setEnglish();
                  controller.markLanguageSelected();
                  Get.back();
                },
                child: const Text("English"),
              ),
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  controller.setUrdu();
                  controller.markLanguageSelected();
                  Get.back();
                },
                child: const Text("اردو"),
              ),
            ),

          ],
        ),
      ),
      barrierDismissible: false,
    );
  }
}