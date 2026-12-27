import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:grocery_app/core/constants/app_colors.dart';
import 'package:grocery_app/core/theme/app_bar_extension.dart';
import 'package:grocery_app/core/theme/app_colors.dart';
import 'package:grocery_app/shared/widgets/app_text.dart';
import 'package:grocery_app/widgets/appBackButton.dart';

class PrivacyView extends StatelessWidget {
  const PrivacyView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        forceMaterialTransparency: true,
        elevation: 0,
        systemOverlayStyle: context.statusBarStyle,
        title: AppText(
          'privacy_policy_title'.tr,
          isTitle: true,
          color: theme.colorScheme.onSurface,
        ),
        leading: const AppBackButton(),
        centerTitle: true,
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _lastUpdated(context, 'last_updated_date'.tr),
            const SizedBox(height: 20),
            _section(
              context, 
              'privacy_section_1_title'.tr,
              'privacy_section_1_body'.tr,
            ),
            _section(
              context, 
              'privacy_section_2_title'.tr,
              'privacy_section_2_body'.tr,
            ),
            _section(
              context, 
              'privacy_section_3_title'.tr,
              'privacy_section_3_body'.tr,
            ),
            _section(
              context, 
              'privacy_section_4_title'.tr,
              'privacy_section_4_body'.tr,
            ),
            _section(
              context, 
              'privacy_section_5_title'.tr,
              'privacy_section_5_body'.tr,
            ),
            _section(
              context, 
              'privacy_section_6_title'.tr,
              'privacy_section_6_body'.tr,
            ),
            _section(
              context, 
              'privacy_section_7_title'.tr,
              'privacy_section_7_body'.tr,
            ),
            _section(
              context, 
              'privacy_section_8_title'.tr,
              'privacy_section_8_body'.tr,
            ),
            _section(
              context, 
              'privacy_section_9_title'.tr,
              'privacy_section_9_body'.tr,
            ),
            _section(
              context, 
              'privacy_section_10_title'.tr,
              'privacy_section_10_body'.tr,
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
      ),
    );
  }

  Widget _lastUpdated(BuildContext context, String date) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: AppText(
        'last_updated'.tr + date,
        isCaption: true,
        color: AppColors.success,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _section(BuildContext context, String title, String body) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            title,
            isBody: true,
            fontWeight: FontWeight.w800,
            color: theme.colorScheme.onSurface,
          ),
          const SizedBox(height: 8),
          AppText(
            body,
            isBody: true,
            color: Colors.grey.shade600,
            height: 1.6,
          ),
        ],
      ),
    );
  }
}