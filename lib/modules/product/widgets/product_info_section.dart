import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/language_controller.dart';
import 'package:grocery_app/controllers/review_controller.dart';
import 'package:grocery_app/core/constants/app_colors.dart';
import 'package:grocery_app/core/helpers/category_localization.dart';
import 'package:grocery_app/core/theme/app_colors.dart';
import 'package:grocery_app/data/models/product_model.dart';
import 'package:grocery_app/modules/home/widgets/local_categories.dart';
import 'package:grocery_app/shared/widgets/app_text.dart';
import 'package:grocery_app/widgets/discount_price.dart';
import 'package:grocery_app/widgets/star_rating.dart';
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
              // DISCOUNT (muse branch): discounted price +
              // purani price strikethrough + "% off" badge.
              // Discount 0 ho to sirf price (pehle jaisa).
              DiscountPrice(
                product: product,
                priceStyle: (theme.textTheme.headlineSmall ??
                        const TextStyle(fontSize: 24))
                    .copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // ── CACHED RATING (muse branch, reviews) ───────
          // Sirf wohi average jo pehle se cache mein ho
          // (ReviewSection load karta hai) — yahan koi extra
          // query nahi. Cache khaali ho to kuch nahi dikhta.
          GetBuilder<ReviewController>(
            builder: (reviewCtrl) {
              final summary =
                  reviewCtrl.cachedSummary(product.id);
              if (summary == null || summary.count <= 0) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    StarRating(
                      rating: summary.average,
                      size: 17,
                    ),
                    const SizedBox(width: 6),
                    AppText(
                      summary.averageLabel,
                      isBody: true,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurface,
                    ),
                    const SizedBox(width: 4),
                    AppText(
                      '(${summary.count} ${'reviews_count'.tr})',
                      isCaption: true,
                      color: Colors.grey,
                    ),
                  ],
                ),
              );
            },
          ),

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
                  product.stock > 0 ? '✅ ${'in_stock'.tr}' : 'out_of_stock'.tr,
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