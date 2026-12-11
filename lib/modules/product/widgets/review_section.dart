// lib/modules/product/widgets/review_section.dart
//
// REVIEWS / RATINGS (muse branch, Dec 2026).
//
// Product detail par reviews section:
//   - Average stars (bade) + kul reviews ki ginti
//   - Rating distribution bars (5★ kitne %, 4★ kitne %...)
//   - Reviews list — initials avatar, naam, stars, comment, tareekh
//   - "Review likhein" — star picker + comment bottom sheet
//
// LAZY + FREE TIER: query sirf tab hoti hai jab product detail
// khule (per-product aik query, limit 100); controller result
// 5 minute cache karta hai. Koi review na ho to khoobsurat khaali
// state — tooti hui UI nahi.

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/language_controller.dart';
import 'package:grocery_app/controllers/review_controller.dart';
import 'package:grocery_app/core/theme/app_colors.dart';
import 'package:grocery_app/data/models/product_model.dart';
import 'package:grocery_app/data/models/review_model.dart';
import 'package:grocery_app/modules/product/widgets/write_review_sheet.dart';
import 'package:grocery_app/shared/widgets/app_text.dart';
import 'package:grocery_app/widgets/star_rating.dart';

class ReviewSection extends StatefulWidget {
  final ProductModel product;

  const ReviewSection({super.key, required this.product});

  @override
  State<ReviewSection> createState() => _ReviewSectionState();
}

class _ReviewSectionState extends State<ReviewSection> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Get.find<ReviewController>().loadReviews(widget.product.id);
    });
  }

  void _openWriteSheet(ReviewModel? existing) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      Get.snackbar(
        'login_required'.tr,
        'review_login_required'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.primaryButton,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
      return;
    }
    final isUrdu = Get.find<LanguageController>().isUrdu.value;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => WriteReviewSheet(
        productId: widget.product.id,
        productName: widget.product.displayName(isUrdu),
        existingReview: existing,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isUrdu = Get.find<LanguageController>().isUrdu.value;

    return GetBuilder<ReviewController>(
      builder: (ctrl) {
        final summary = ctrl.cachedSummary(widget.product.id) ??
            ReviewSummary.empty(widget.product.id);
        final reviews = ctrl.cachedReviews(widget.product.id);
        final loading = ctrl.isLoading(widget.product.id);
        final myReview = ctrl.myReview(widget.product.id);

        return Container(
          width: double.infinity,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 10,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── HEADER ───────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AppText(
                    'reviews'.tr,
                    isTitle: true,
                    color: theme.colorScheme.onSurface,
                  ),
                  if (summary.count > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: AppText(
                        '${summary.count} ${'reviews_count'.tr}',
                        isCaption: true,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),

              if (loading && summary.count == 0)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: CircularProgressIndicator(
                      color: AppColors.primary,
                    ),
                  ),
                )
              else if (summary.count == 0)
                _EmptyReviews(
                  onWrite: () => _openWriteSheet(null),
                )
              else ...[
                // ── SUMMARY: average + distribution ────
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      children: [
                        AppText(
                          summary.averageLabel,
                          isHeading: true,
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onSurface,
                        ),
                        const SizedBox(height: 4),
                        StarRating(
                          rating: summary.average,
                          size: 18,
                        ),
                        const SizedBox(height: 4),
                        AppText(
                          '${summary.count} ${'reviews_count'.tr}',
                          isCaption: true,
                          color: Colors.grey,
                        ),
                      ],
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        children: [
                          for (var stars = 5; stars >= 1; stars--)
                            _DistributionRow(
                              stars: stars,
                              share: summary.shareOf(stars),
                              count: summary.counts[stars] ?? 0,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // ── WRITE / EDIT BUTTON ────────────────
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        _openWriteSheet(myReview),
                    icon: const Icon(
                      Icons.rate_review_outlined,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    label: AppText(
                      myReview == null
                          ? 'write_review'.tr
                          : 'edit_review'.tr,
                      isButton: true,
                      color: AppColors.primary,
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(
                        color: AppColors.primary,
                        width: 1.5,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // ── REVIEW LIST ────────────────────────
                ...reviews.map(
                  (r) => _ReviewCard(
                    review: r,
                    isMine: myReview?.id == r.id,
                    isUrdu: isUrdu,
                    onEdit: () => _openWriteSheet(r),
                  ),
                ),
              ],

              // Koi review nahi ho to bhi "likhein" button
              // khaali state ke andar hai (upar _EmptyReviews).
            ],
          ),
        );
      },
    );
  }
}

class _DistributionRow extends StatelessWidget {
  final int stars;
  final double share;
  final int count;

  const _DistributionRow({
    required this.stars,
    required this.share,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.5),
      child: Row(
        children: [
          SizedBox(
            width: 14,
            child: Text(
              '$stars',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
              textAlign: TextAlign.right,
            ),
          ),
          const SizedBox(width: 2),
          const Icon(
            Icons.star_rounded,
            size: 13,
            color: Color(0xFFFFB300),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: share,
                minHeight: 7,
                backgroundColor: Colors.grey.shade200,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  Color(0xFFFFB300),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 26,
            child: Text(
              '$count',
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyReviews extends StatelessWidget {
  final VoidCallback onWrite;

  const _EmptyReviews({required this.onWrite});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.star_border_rounded,
            color: AppColors.primary,
            size: 36,
          ),
        ),
        const SizedBox(height: 12),
        AppText(
          'no_reviews_yet'.tr,
          isBody: true,
          fontWeight: FontWeight.w700,
          color: Theme.of(context).colorScheme.onSurface,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        AppText(
          'no_reviews_sub'.tr,
          isCaption: true,
          color: Colors.grey,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: onWrite,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryButton,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              elevation: 0,
            ),
            child: AppText(
              'write_first_review'.tr,
              isButton: true,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final ReviewModel review;
  final bool isMine;
  final bool isUrdu;
  final VoidCallback onEdit;

  const _ReviewCard({
    required this.review,
    required this.isMine,
    required this.isUrdu,
    required this.onEdit,
  });

  String _formatDate(DateTime d) {
    const months = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${d.day} ${months[d.month]} ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: isMine
            ? Border.all(
                color: AppColors.primary.withOpacity(0.4),
              )
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor:
                    AppColors.primary.withOpacity(0.15),
                child: Text(
                  review.initials,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: AppText(
                            review.userName,
                            isBody: true,
                            fontWeight: FontWeight.w700,
                            color:
                                theme.colorScheme.onSurface,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (isMine) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding:
                                const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary
                                  .withOpacity(0.12),
                              borderRadius:
                                  BorderRadius.circular(8),
                            ),
                            child: AppText(
                              'your_review'.tr,
                              isCaption: true,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        StarRating(
                          rating: review.rating.toDouble(),
                          size: 13,
                        ),
                        const SizedBox(width: 8),
                        AppText(
                          _formatDate(review.createdAt),
                          isCaption: true,
                          color: Colors.grey,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (isMine)
                IconButton(
                  onPressed: onEdit,
                  icon: const Icon(
                    Icons.edit_outlined,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  tooltip: 'edit_review'.tr,
                  constraints: const BoxConstraints(
                    minWidth: 36,
                    minHeight: 36,
                  ),
                ),
            ],
          ),
          if (review.comment.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            AppText(
              review.comment,
              isBody: true,
              color: theme.colorScheme.onSurface.withOpacity(0.85),
              height: 1.5,
            ),
          ],
        ],
      ),
    );
  }
}
