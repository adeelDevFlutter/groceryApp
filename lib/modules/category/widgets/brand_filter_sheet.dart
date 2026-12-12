// lib/modules/category/widgets/brand_filter_sheet.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:grocery_app/controllers/language_controller.dart';
import 'package:grocery_app/controllers/product_controller.dart';
import 'package:grocery_app/core/constants/app_colors.dart';
import 'package:grocery_app/core/helpers/product_type.dart';
import 'package:grocery_app/core/theme/app_colors.dart';
import 'package:grocery_app/shared/widgets/app_text.dart';

class BrandFilterSheet extends StatelessWidget {
  final String categoryId;

  const BrandFilterSheet({super.key, required this.categoryId});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ctrl = Get.find<ProductController>();
    final langCtrl = Get.find<LanguageController>();

    return Container(
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          // Brands + types can get long — keep the sheet scrollable
          // so nothing overflows on small screens.
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.85,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40, height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      const Icon(Icons.tune_rounded,
                          size: 22, color: AppColors.primary),
                      const SizedBox(width: 10),
                      AppText('filter_by_brand'.tr,
                          isTitle: true,
                          color: theme.colorScheme.onSurface),
                      const Spacer(),
                      GestureDetector(
                        onTap: () => Get.back(),
                        child: Icon(Icons.close_rounded,
                            color: theme.colorScheme.onSurface.withOpacity(0.6)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // ✅ Obx watches BOTH isUrdu and availableBrands
                  Obx(() {
                    final isUrdu = langCtrl.isUrdu.value;

                    if (ctrl.isBrandsLoading.value) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 40),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                          ),
                        ),
                      );
                    }

                    if (ctrl.availableBrands.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40),
                        child: Center(
                          child: AppText('no_brands_available'.tr,
                              isBody: true, color: Colors.grey),
                        ),
                      );
                    }

                    return Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        _BrandChip(
                          label: 'all_brands'.tr,
                          selected: ctrl.selectedBrand.value.isEmpty,
                          onTap: () async {
                            await ctrl.applyBrandFilter(
                              categoryId: categoryId,
                              brand: '',
                            );
                            Get.back();
                          },
                        ),
                        // ✅ Iterate keys (English), display via helper
                        for (final englishKey in ctrl.availableBrands.keys)
                          _BrandChip(
                            label: ctrl.displayBrand(englishKey, isUrdu),
                            selected: ctrl.selectedBrand.value == englishKey,
                            onTap: () async {
                              // Tapping the already-selected brand
                              // clears it (same as the clear button).
                              if (ctrl.selectedBrand.value == englishKey) {
                                await ctrl.applyBrandFilter(
                                  categoryId: categoryId,
                                  brand: '',
                                );
                                Get.back();
                                return;
                              }
                              // Pick the brand — items update on the
                              // screen behind the sheet right away.
                              await ctrl.applyBrandFilter(
                                categoryId: categoryId,
                                brand: englishKey, // ✅ always English key
                              );
                              // No types to pick (0 or 1) — nothing
                              // left to do in the sheet, close it so
                              // the brand's items show immediately.
                              // With 2+ types the sheet stays open
                              // and the type row slides in below.
                              if (ctrl.availableTypes.length < 2 &&
                                  Get.isBottomSheetOpen == true) {
                                Get.back();
                              }
                            },
                          ),
                      ],
                    );
                  }),

                  // Type section — hidden until a brand is picked,
                  // then it slides open smoothly (AnimatedSize).
                  // A brand with only one type gets no type row:
                  // filtering by its only type would change nothing.
                  AnimatedSize(
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeInOut,
                    alignment: Alignment.topCenter,
                    child: Obx(() {
                    final isUrdu = langCtrl.isUrdu.value;

                    if (ctrl.selectedBrand.value.isEmpty) {
                      return const SizedBox.shrink();
                    }

                    if (ctrl.isTypesLoading.value) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Center(
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: AppColors.primary,
                              strokeWidth: 2.5,
                            ),
                          ),
                        ),
                      );
                    }

                    if (ctrl.availableTypes.length < 2) {
                      return const SizedBox.shrink();
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 20),
                        AppText('filter_by_type'.tr,
                            isTitle: true,
                            color: theme.colorScheme.onSurface),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            _BrandChip(
                              label: 'all_types'.tr,
                              selected: ctrl.selectedType.value.isEmpty,
                              onTap: () async {
                                await ctrl.applyBrandFilter(
                                  categoryId: categoryId,
                                  brand: ctrl.selectedBrand.value,
                                  type: '',
                                );
                                Get.back();
                              },
                            ),
                            for (final typeKey in ctrl.availableTypes)
                              _BrandChip(
                                label: ProductType.label(typeKey, isUrdu),
                                selected:
                                    ctrl.selectedType.value == typeKey,
                                onTap: () async {
                                  await ctrl.applyBrandFilter(
                                    categoryId: categoryId,
                                    brand: ctrl.selectedBrand.value,
                                    type: typeKey,
                                  );
                                  Get.back();
                                },
                              ),
                          ],
                        ),
                      ],
                    );
                    }),
                  ),

                  const SizedBox(height: 20),

                  Obx(() {
                    if (ctrl.selectedBrand.value.isEmpty) {
                      return const SizedBox.shrink();
                    }

                    return SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          await ctrl.applyBrandFilter(
                            categoryId: categoryId,
                            brand: '',
                          );
                          Get.back();
                        },
                        icon: const Icon(Icons.clear_rounded, size: 18),
                        label: AppText('clear_filter'.tr,
                            isButton: true, color: AppColors.error),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.error),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BrandChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _BrandChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : theme.cardColor,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: selected
                ? AppColors.primary
                : Colors.grey.withOpacity(0.25),
            width: 1.2,
          ),
          // Selected chip lifts off the sheet with a soft
          // accent shadow; unselected chips stay flat outline.
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.35),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : const [],
        ),
        child: AppText(
          label,
          isBody: true,
          fontWeight: FontWeight.w600,
          color: selected
              ? Colors.white
              : theme.colorScheme.onSurface,
        ),
      ),
    );
  }
}
