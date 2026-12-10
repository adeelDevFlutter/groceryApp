// lib/modules/cart/widgets/delivery_slot_picker.dart
//
// DELIVERY SLOT (muse branch, Dec 2026).
//
// Checkout (address sheet) mein slot picker — pehle ASAP card
// ("Jald az jald", default selected), phir aaj/kal ke time
// windows chips ki soorat mein. Guzre hue slots list mein hote
// hi nahi (DeliverySlot.generate filter karta hai). Selected
// slot green border + tick se saaf nazar aata hai.

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/language_controller.dart';
import 'package:grocery_app/core/theme/app_colors.dart';
import 'package:grocery_app/data/models/delivery_slot.dart';
import 'package:grocery_app/shared/widgets/app_text.dart';

class DeliverySlotPicker extends StatelessWidget {
  final DeliverySlot selected;
  final ValueChanged<DeliverySlot> onSelected;

  const DeliverySlotPicker({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isUrdu = Get.find<LanguageController>().isUrdu.value;
    final theme = Theme.of(context);
    final slots = DeliverySlot.generate();

    final asap = slots.firstWhere((s) => s.isAsap);
    final todaySlots = slots
        .where((s) => !s.isAsap && s.isToday)
        .toList();
    final tomorrowSlots = slots
        .where((s) => !s.isAsap && s.isTomorrow)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.schedule_rounded,
              size: 16,
              color: AppColors.primary,
            ),
            const SizedBox(width: 6),
            AppText(
              'delivery_slot'.tr,
              isBody: true,
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurface,
            ),
          ],
        ),
        const SizedBox(height: 10),

        // ── ASAP CARD (default) ────────────────────────
        _SlotCard(
          slot: asap,
          isUrdu: isUrdu,
          selected: selected == asap,
          onTap: () => onSelected(asap),
          icon: Icons.bolt_rounded,
        ),

        // ── AAJ ────────────────────────────────────────
        if (todaySlots.isNotEmpty) ...[
          const SizedBox(height: 14),
          AppText(
            'today'.tr,
            isCaption: true,
            fontWeight: FontWeight.w700,
            color: Colors.grey,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: todaySlots
                .map(
                  (s) => _SlotChip(
                    slot: s,
                    isUrdu: isUrdu,
                    selected: selected == s,
                    onTap: () => onSelected(s),
                  ),
                )
                .toList(),
          ),
        ],

        // ── KAL ────────────────────────────────────────
        if (tomorrowSlots.isNotEmpty) ...[
          const SizedBox(height: 14),
          AppText(
            'tomorrow'.tr,
            isCaption: true,
            fontWeight: FontWeight.w700,
            color: Colors.grey,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: tomorrowSlots
                .map(
                  (s) => _SlotChip(
                    slot: s,
                    isUrdu: isUrdu,
                    selected: selected == s,
                    onTap: () => onSelected(s),
                  ),
                )
                .toList(),
          ),
        ],
      ],
    );
  }
}

class _SlotCard extends StatelessWidget {
  final DeliverySlot slot;
  final bool isUrdu;
  final bool selected;
  final VoidCallback onTap;
  final IconData icon;

  const _SlotCard({
    required this.slot,
    required this.isUrdu,
    required this.selected,
    required this.onTap,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary.withOpacity(0.1)
              : Theme.of(context).scaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected
                ? AppColors.primary
                : Colors.grey.shade300,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.primary
                    : AppColors.primary.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                size: 19,
                color: selected
                    ? Colors.white
                    : AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    slot.label(isUrdu),
                    isBody: true,
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                  AppText(
                    'delivery_slot_asap_sub'.tr,
                    isCaption: true,
                    color: Colors.grey,
                  ),
                ],
              ),
            ),
            if (selected)
              const Icon(
                Icons.check_circle_rounded,
                color: AppColors.primary,
                size: 22,
              ),
          ],
        ),
      ),
    );
  }
}

class _SlotChip extends StatelessWidget {
  final DeliverySlot slot;
  final bool isUrdu;
  final bool selected;
  final VoidCallback onTap;

  const _SlotChip({
    required this.slot,
    required this.isUrdu,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary
              : Theme.of(context).scaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? AppColors.primary
                : Colors.grey.shade300,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.access_time_rounded,
              size: 15,
              color: selected ? Colors.white : AppColors.primary,
            ),
            const SizedBox(width: 6),
            AppText(
              slot.timeLabel,
              isBody: true,
              fontWeight: FontWeight.w700,
              color: selected
                  ? Colors.white
                  : Theme.of(context).colorScheme.onSurface,
            ),
          ],
        ),
      ),
    );
  }
}
