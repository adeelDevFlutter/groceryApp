// lib/shared/widgets/language_toggle.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/language_controller.dart';

class LanguageToggle extends StatelessWidget {
  final bool showLabel;
  const LanguageToggle({super.key, this.showLabel = true});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<LanguageController>();

    return Obx(() => GestureDetector(
      onTap: ctrl.toggleLanguage,
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: const Color(0xFF4CAF50), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              ctrl.isUrdu.value ? '🇵🇰' : '🇬🇧',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(width: 6),
            Text(
              ctrl.isUrdu.value ? 'اردو' : 'EN',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFF4CAF50),
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.swap_horiz_rounded,
                color: Color(0xFF4CAF50), size: 16),
          ],
        ),
      ),
    ));
  }
}

// ── LANGUAGE PICKER BOTTOM SHEET ─────────────────────
// Call this from profile settings
void showLanguagePicker(BuildContext context) {
  final ctrl = Get.find<LanguageController>();

  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (_) => Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Center(
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),

          Text('language'.tr,
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1A1A2E))),
          const SizedBox(height: 20),

          // English option
          Obx(() => _LangOption(
            flag:     '🇬🇧',
            name:     'English',
            subname:  'English',
            selected: !ctrl.isUrdu.value,
            onTap:    ctrl.setEnglish,
          )),
          const SizedBox(height: 12),

          // Urdu option
          Obx(() => _LangOption(
            flag:     '🇵🇰',
            name:     'اردو',
            subname:  'Urdu',
            selected: ctrl.isUrdu.value,
            onTap:    ctrl.setUrdu,
          )),
          const SizedBox(height: 20),
        ],
      ),
    ),
  );
}

class _LangOption extends StatelessWidget {
  final String   flag;
  final String   name;
  final String   subname;
  final bool     selected;
  final VoidCallback onTap;

  const _LangOption({
    required this.flag,
    required this.name,
    required this.subname,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFFE8F5E9)
              : const Color(0xFFF8F8F8),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? const Color(0xFF4CAF50)
                : const Color(0xFFE0E0E0),
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Text(flag,
                style: const TextStyle(fontSize: 28)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: selected
                              ? const Color(0xFF2E7D32)
                              : const Color(0xFF1A1A2E))),
                  Text(subname,
                      style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[500])),
                ],
              ),
            ),
            if (selected)
              const Icon(Icons.check_circle_rounded,
                  color: Color(0xFF4CAF50), size: 24),
          ],
        ),
      ),
    );
  }
}