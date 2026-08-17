


// // lib/modules/product/widgets/product_info_section.dart
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/controllers/language_controller.dart';

// import 'package:grocery_app/data/models/product_model.dart';
// import 'package:grocery_app/modules/home/widgets/local_categories.dart';
// import 'package:readmore/readmore.dart';

// class ProductInfoSection extends StatelessWidget {
//   final ProductModel product;

//   const ProductInfoSection({super.key, required this.product});

//   @override
//   Widget build(BuildContext context) {
//     final category = LocalCategories.getById(product.categoryId);
//     final isUrdu = Get.find<LanguageController>().isUrdu.value;

//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
//       decoration: const BoxDecoration(
//         color: Color(0xFFF8F8F8),
//         borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // ── NAME + PRICE ROW ─────────────────────────
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Expanded(
//                 child: Text(
//                   product.displayName(isUrdu),
//                   style: const TextStyle(
//                       fontSize: 28, fontWeight: FontWeight.bold),
//                 ),
//               ),
//               Text(
//                 'Rs ${product.price.toStringAsFixed(0)}',
//                 style: const TextStyle(
//                   fontSize: 28,
//                   color: Color(0xFF4CAF50),
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//             ],
//           ),

//           const SizedBox(height: 12),

//           // ── CATEGORY + UNIT BADGES ───────────────────
//           Row(
//             children: [
//               if (category != null)
//                 Container(
//                   padding: const EdgeInsets.symmetric(
//                       horizontal: 12, vertical: 6),
//                   decoration: BoxDecoration(
//                     color: category.bgColor,
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                   child: Row(
//                     children: [
//                       Text(category.emoji,
//                           style: const TextStyle(fontSize: 14)),
//                       const SizedBox(width: 4),
//                       Text(
//                         category.name,
//                         style: TextStyle(
//                           color: category.textColor,
//                           fontWeight: FontWeight.w600,
//                           fontSize: 12,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               const SizedBox(width: 8),
//               if (product.unit.isNotEmpty)
//                 Container(
//                   padding: const EdgeInsets.symmetric(
//                       horizontal: 12, vertical: 6),
//                   decoration: BoxDecoration(
//                     color: const Color(0xFFE3F2FD),
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                   child: Text(
//                     'per ${product.unit}',
//                     style: const TextStyle(
//                       color: Color(0xFF1565C0),
//                       fontWeight: FontWeight.w600,
//                       fontSize: 12,
//                     ),
//                   ),
//                 ),
//               const Spacer(),
//               // Stock indicator
//               Container(
//                 padding: const EdgeInsets.symmetric(
//                     horizontal: 12, vertical: 6),
//                 decoration: BoxDecoration(
//                   color: product.stock > 0
//                       ? const Color(0xFFE8F5E9)
//                       : const Color(0xFFFFEBEE),
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//                 child: Text(
//                   product.stock > 0
//                       ? '✅ In Stock'
//                       : '❌ Out of Stock',
//                   style: TextStyle(
//                     color: product.stock > 0
//                         ? const Color(0xFF2E7D32)
//                         : const Color(0xFFC62828),
//                     fontWeight: FontWeight.w600,
//                     fontSize: 12,
//                   ),
//                 ),
//               ),
//             ],
//           ),

//           const SizedBox(height: 20),

//           // ── DESCRIPTION ──────────────────────────────
//           const Text(
//             'Description',
//             style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//           ),
//           const SizedBox(height: 8),
//           ReadMoreText(
//   product.description.isNotEmpty
//       ? product.displayDescription(isUrdu)
//       : 'No description available.',
//   trimLines: 10,
//   trimMode: TrimMode.Line,
//   trimCollapsedText: ' Show more',
//   trimExpandedText: ' Show less',
//   style: TextStyle(
//     color: Colors.grey.shade700,
//     height: 1.7,
//     fontSize: 15,
//   ),
//   moreStyle: const TextStyle(
//     color: Color(0xFF4CAF50),
//     fontWeight: FontWeight.bold,
//   ),
//   lessStyle: const TextStyle(
//     color: Color(0xFF4CAF50),
//     fontWeight: FontWeight.bold,
//   ),
// ),

//           // const SizedBox(height: 24),

//           // // ── NUTRITION CARDS ───────────────────────────
//           // const Text(
//           //   'Nutrition',
//           //   style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//           // ),
//           // const SizedBox(height: 16),
//           // Row(
//           //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           //   children: [
//           //     _nutritionCard('100', 'Calories'),
//           //     _nutritionCard('35g', 'Protein'),
//           //     _nutritionCard('15%', 'Vitamin'),
//           //   ],
//           // ),
//         ],
//       ),
//     );
//   }

//   Widget _nutritionCard(String value, String title) {
//     return Container(
//       width: 100,
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(24),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.04),
//             blurRadius: 10,
//           ),
//         ],
//       ),
//       child: Column(
//         children: [
//           Text(
//             value,
//             style: const TextStyle(
//               color: Color(0xFF4CAF50),
//               fontSize: 22,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//           const SizedBox(height: 8),
//           Text(title,
//               style: const TextStyle(
//                   fontSize: 12, color: Colors.grey)),
//         ],
//       ),
//     );
//   }
// }



import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/language_controller.dart';
import 'package:grocery_app/core/constants/app_colors.dart';
import 'package:grocery_app/core/helpers/category_localization.dart';
import 'package:grocery_app/core/theme/app_colors.dart';
import 'package:grocery_app/data/models/product_model.dart';
import 'package:grocery_app/modules/home/widgets/local_categories.dart';
import 'package:grocery_app/shared/widgets/app_text.dart';
import 'package:readmore/readmore.dart';

class ProductInfoSection extends StatelessWidget {
  final ProductModel product;

  const ProductInfoSection({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final category = LocalCategories.getById(product.categoryId);
    final isUrdu = Get.find<LanguageController>().isUrdu.value;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(36)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── NAME + PRICE ROW ─────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AppText(
                  product.displayName(isUrdu),
                  isHeading: true,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              AppText(
                'Rs ${product.price.toStringAsFixed(0)}',
                isHeading: true,
                color: AppColors.primary,
              ),
            ],
          ),

          const SizedBox(height: 12),

          // ── CATEGORY + UNIT BADGES ───────────────────
          Row(
            children: [
              if (category != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: category.bgColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Text(category.emoji,
                          style: const TextStyle(fontSize: 14)),
                      const SizedBox(width: 4),
                      AppText(
                         CategoryLocalization.getName(category.id),
                        isCaption: true,
                        color: category.textColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ],
                  ),
                ),
              const SizedBox(width: 8),
              if (product.unit.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: AppText(
                    'per ${product.unit}',
                    isCaption: true,
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              const Spacer(),
              // Stock indicator
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: product.stock > 0
                      ? AppColors.success.withOpacity(0.1)
                      : AppColors.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: AppText(
                  product.stock > 0 ? '✅ ${'in_stock'.tr}' : '❌ ${'out_of_stock'.tr}',
                  isCaption: true,
                  color: product.stock > 0
                      ? AppColors.success
                      : AppColors.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // ── DESCRIPTION ──────────────────────────────
          AppText(
            'description'.tr,
            isTitle: true,
            color: theme.colorScheme.onSurface,
          ),
          const SizedBox(height: 8),
          ReadMoreText(
            product.description.isNotEmpty
                ? product.displayDescription(isUrdu)
                : 'No description available.',
            trimLines: 10,
            trimMode: TrimMode.Line,
            trimCollapsedText: ' Show more',
            trimExpandedText: ' Show less',
            style: TextStyle(
              color: theme.colorScheme.onSurface.withOpacity(0.7),
              height: 1.7,
              fontSize: 15,
            ),
            moreStyle: TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
            lessStyle: TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}