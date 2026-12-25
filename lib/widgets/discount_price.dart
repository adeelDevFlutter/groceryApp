// ============================================================
// PRODUCT DISCOUNT % — SHARED PRICE UI (muse branch)
// ============================================================
// Har jagah jahan product ki price dikhti hai (card, detail,
// search, favourites, related, cart) wahan YEHI widget
// istemal hota hai, taaki discount ki display aik jaisi rahe:
//   • discount 0  -> sirf "Rs <price>" (pehle jaisa, kuch
//     nahi badla — feature inert hai).
//   • discount >0 -> discounted price (bari, wazeh) +
//     purani price strikethrough + "% off" badge.
// AppText ki jagah seedha Text istemal hota hai kyunke
// AppText ke isTitle/isBody presets har jagah ke font size
// se match nahi karte — caller apni style deta hai.

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/core/theme/app_colors.dart';
import 'package:grocery_app/data/models/product_model.dart';

/// "% off" badge — masalan "10% off" / "10% چھوٹ".
/// Sirf tab dikhao jab `discountPercent > 0` ho.
class DiscountBadge extends StatelessWidget {
  final int discountPercent;
  final double fontSize;

  const DiscountBadge({
    super.key,
    required this.discountPercent,
    this.fontSize = 10,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.primaryButton,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '$discountPercent${'discount_off'.tr}',
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }
}

/// Product ki price — discount ho to discounted price +
/// strikethrough purani price + badge, warna sirf price.
///
/// `Wrap` istemal hota hai taaki tang jagah (card) mein
/// overflow ki bajaye badge agle line mein chala jaye.
class DiscountPrice extends StatelessWidget {
  final ProductModel product;

  /// Discounted (effective) price ki style — caller deta hai.
  final TextStyle priceStyle;

  /// Purani (strikethrough) price ki style. Na di ho to
  /// priceStyle se chhoti + grey + strikethrough banti hai.
  final TextStyle? oldPriceStyle;

  /// Badge dikhana hai ya nahi (card image par alag badge
  /// lagta hai to yahan false rakho).
  final bool showBadge;

  const DiscountPrice({
    super.key,
    required this.product,
    required this.priceStyle,
    this.oldPriceStyle,
    this.showBadge = true,
  });

  @override
  Widget build(BuildContext context) {
    if (!product.hasDiscount) {
      return Text(
        'Rs ${product.price.toStringAsFixed(0)}',
        style: priceStyle,
      );
    }

    final baseSize = priceStyle.fontSize ?? 16;
    final oldStyle = oldPriceStyle ??
        priceStyle.copyWith(
          fontSize: baseSize * 0.75,
          fontWeight: FontWeight.w500,
          color: Colors.grey,
          decoration: TextDecoration.lineThrough,
        );

    return Wrap(
      spacing: 6,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          'Rs ${product.discountedPrice.toStringAsFixed(0)}',
          style: priceStyle,
        ),
        Text(
          'Rs ${product.price.toStringAsFixed(0)}',
          style: oldStyle.copyWith(
            decoration: TextDecoration.lineThrough,
          ),
        ),
        if (showBadge)
          DiscountBadge(
            discountPercent: product.discountPercent,
          ),
      ],
    );
  }
}
