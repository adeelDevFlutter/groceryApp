// lib/modules/product/widgets/write_review_sheet.dart
//
// REVIEWS (muse branch, Dec 2026).
//
// "Review likhein" — star picker (tap karke 1-5) + comment box,
// khoobsurat bottom sheet mein. Guest review nahi de sakta
// (controller null deta hai — sheet khulne se pehle hi login
// kaha jata hai). Aik user aik review — dobara likhe to purana
// update hota hai (repository productId + userId se dhoondta hai).

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/review_controller.dart';
import 'package:grocery_app/core/theme/app_colors.dart';
import 'package:grocery_app/data/models/review_model.dart';
import 'package:grocery_app/shared/widgets/app_text.dart';

class WriteReviewSheet extends StatefulWidget {
  final String productId;
  final String productName;
  final ReviewModel? existingReview;

  const WriteReviewSheet({
    super.key,
    required this.productId,
    required this.productName,
    this.existingReview,
  });

  @override
  State<WriteReviewSheet> createState() => _WriteReviewSheetState();
}

class _WriteReviewSheetState extends State<WriteReviewSheet> {
  late int _rating;
  late final TextEditingController _commentCtrl;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _rating = widget.existingReview?.rating ?? 5;
    _commentCtrl = TextEditingController(
      text: widget.existingReview?.comment ?? '',
    );
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  String get _ratingWord {
    switch (_rating) {
      case 1:
        return 'review_very_bad'.tr;
      case 2:
        return 'review_bad'.tr;
      case 3:
        return 'review_ok'.tr;
      case 4:
        return 'review_good'.tr;
      default:
        return 'review_excellent'.tr;
    }
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final saved = await Get.find<ReviewController>().submitReview(
      productId: widget.productId,
      rating: _rating,
      comment: _commentCtrl.text,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (saved == null) {
      // Collection abhi bani nahi ya session nahi — user ko
      // saaf wajah batao, sheet khuli rehne do.
      setState(() => _error = 'review_save_failed'.tr);
      return;
    }
    Get.back();
    Get.snackbar(
      'review_saved_title'.tr,
      widget.existingReview == null
          ? 'review_saved_msg'.tr
          : 'review_updated_msg'.tr,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.success,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottom = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      child: Container(
        padding: EdgeInsets.fromLTRB(24, 8, 24, 24 + bottom),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius:
              const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              AppText(
                widget.existingReview == null
                    ? 'write_review'.tr
                    : 'edit_review'.tr,
                isTitle: true,
                color: theme.colorScheme.onSurface,
              ),
              const SizedBox(height: 4),
              AppText(
                widget.productName,
                isBody: true,
                color: Colors.grey,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 20),

              // ── STAR PICKER ──────────────────────────
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(5, (i) {
                    final filled = i < _rating;
                    return GestureDetector(
                      onTap: () =>
                          setState(() => _rating = i + 1),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                        ),
                        child: Icon(
                          filled
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          size: 44,
                          color: filled
                              ? const Color(0xFFFFB300)
                              : Colors.grey.shade300,
                        ),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: AppText(
                  _ratingWord,
                  isBody: true,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 20),

              // ── COMMENT ──────────────────────────────
              AppText(
                'review_comment_label'.tr,
                isBody: true,
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _commentCtrl,
                maxLines: 4,
                minLines: 3,
                // Appwrite `comment` column sirf 200 chars ka hai —
                // zyada likhne par save fail hota hai, is liye
                // input yahin 200 par cap hai (counter neeche
                // dikhta hai).
                maxLength: 200,
                textCapitalization: TextCapitalization.sentences,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(200),
                ],
                style: TextStyle(
                  fontSize: 14,
                  color: theme.colorScheme.onSurface,
                  height: 1.5,
                ),
                decoration: InputDecoration(
                  hintText: 'review_comment_hint'.tr,
                  hintStyle: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: 13,
                  ),
                  filled: true,
                  fillColor: theme.scaffoldBackgroundColor,
                  contentPadding: const EdgeInsets.all(14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: Colors.grey.shade200,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                      width: 1.5,
                    ),
                  ),
                  counterStyle: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: 11,
                  ),
                ),
              ),

              if (_error != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      size: 15,
                      color: AppColors.error,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: AppText(
                        _error!,
                        isCaption: true,
                        color: AppColors.error,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 20),

              // ── SAVE ─────────────────────────────────
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _saving ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryButton,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                      : AppText(
                          'review_submit'.tr,
                          isButton: true,
                          color: Colors.white,
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
