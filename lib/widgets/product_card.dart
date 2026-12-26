import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/cart_controller.dart';
import 'package:grocery_app/controllers/favourate_controller.dart';
import 'package:grocery_app/controllers/language_controller.dart';
import 'package:grocery_app/controllers/review_controller.dart';
import 'package:grocery_app/core/constants/app_colors.dart';
import 'package:grocery_app/core/helpers/appwrite_helper.dart';
import 'package:grocery_app/core/helpers/navigation_helper.dart';
import 'package:grocery_app/core/services/connectivity_service.dart';
import 'package:grocery_app/core/services/cylinder_order_sheet.dart';
import 'package:grocery_app/core/services/photocopy_order_sheet.dart';
import 'package:grocery_app/core/theme/app_colors.dart';
import 'package:grocery_app/data/models/product_model.dart';
import 'package:grocery_app/modules/product/widgets/app_network_image.dart';
import 'package:grocery_app/widgets/discount_price.dart';
import 'package:grocery_app/widgets/star_rating.dart';
import 'package:grocery_app/modules/product/widgets/facourite_button.dart';
import 'package:grocery_app/shared/widgets/app_text.dart';
import '../../modules/product/views/product_view.dart';

class ProductCard extends StatelessWidget {
  final ProductModel product;

  const ProductCard({
    super.key,
    required this.product,
  });

  @override
  Widget build(BuildContext context) {
    final isUrdu = Get.find<LanguageController>().isUrdu.value;
    final theme = Theme.of(context);

    return GestureDetector(
   onTap: () async {
  final ok = await Get.find<ConnectivityService>().checkAndAlert(
    message: 'Connect to internet to view product details',
  );

  if (!ok) return;

  // ─────────────────────────────────────────────
  // CYLINDER SERVICE
  // ─────────────────────────────────────────────
  if (product.isCylinderService) {
    Get.bottomSheet(
      CylinderOrderSheet(categoryId: product.categoryId),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
    return;
  }

  // ─────────────────────────────────────────────
  // PHOTOCOPY SERVICE
  // ─────────────────────────────────────────────
  if (product.isPhotocopyService) {
    Get.bottomSheet(
      PhotocopyOrderSheet(categoryId: product.categoryId),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
    return;
  }

  // ─────────────────────────────────────────────
  // NORMAL / OLD PRODUCT
  // ─────────────────────────────────────────────
  NavigationHelper.openProduct(product);


  // EXISTING BEHAVIOR — unchanged
},
      child: Container(
        width: 190,
        margin: const EdgeInsets.only(right: 18),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(28),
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
            Expanded(
              child: Stack(
                children: [
                  AppNetworkImage(
                    imageUrl: AppwriteHelper.getImageUrl(product.imageId),
                    height: double.infinity,
                    width: double.infinity,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                  ),
                  // FIX 35 (muse branch): stock 0 ho to image
                  // par "Out of Stock" badge dikhao.
                  if (product.isOutOfStock)
                    const Positioned(
                      top: 10,
                      left: 10,
                      child: _OutOfStockBadge(),
                    ),
                  // DISCOUNT (muse branch): "% off" badge image
                  // par — discount 0 ho to kuch nahi dikhta.
                  if (product.hasDiscount)
                    Positioned(
                      top: 10,
                      right: 10,
                      child: DiscountBadge(
                        discountPercent: product.discountPercent,
                      ),
                    ),
                ],
              ),
            ),
            Padding(
  padding: const EdgeInsets.all(16),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,     // ← add this
    children: [
      AppText(
        product.displayName(isUrdu),
        isTitle: true,
        color: theme.colorScheme.onSurface,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      // REVIEWS (muse branch): sirf cached average — card
      // khud koi query nahi karta (free tier). Cache khaali
      // ho to kuch nahi dikhta.
      GetBuilder<ReviewController>(
        builder: (reviewCtrl) {
          final summary =
              reviewCtrl.cachedSummary(product.id);
          if (summary == null || summary.count <= 0) {
            return const SizedBox.shrink();
          }
          return Padding(
            padding: const EdgeInsets.only(top: 4),
            child: RatingChip(
              average: summary.average,
              count: summary.count,
            ),
          );
        },
      ),
      const SizedBox(height: 8),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            // DISCOUNT (muse branch): discounted price + purani
            // price strikethrough (badge image par hai).
            child: DiscountPrice(
              product: product,
              showBadge: false,
              priceStyle: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ),
          _CardAddStepper(product: product),
        ],
      ),
    ],
  ),
)
          ],
        ),
      ),
    );
  }
  
}

// ─────────────────────────────────────────────
//  VERTICAL PRODUCT CARD (for All Products grid)
// ─────────────────────────────────────────────
class VerticalProductCard extends StatelessWidget {
  final ProductModel product;

  const VerticalProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final isUrdu = Get.find<LanguageController>().isUrdu.value;
    final theme = Theme.of(context);

    return GestureDetector(
     onTap: () async {
  final ok = await Get.find<ConnectivityService>().checkAndAlert(
    message: 'Connect to internet to view product details',
  );

  if (!ok) return;

  // ─────────────────────────────────────────────
  // CYLINDER SERVICE
  // ─────────────────────────────────────────────
  if (product.isCylinderService) {
    Get.bottomSheet(
      CylinderOrderSheet(categoryId: product.categoryId),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
    return;
  }

  // ─────────────────────────────────────────────
  // PHOTOCOPY SERVICE
  // ─────────────────────────────────────────────
  if (product.isPhotocopyService) {
    Get.bottomSheet(
      PhotocopyOrderSheet(categoryId: product.categoryId),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
    return;
  }

  // ─────────────────────────────────────────────
  // NORMAL / OLD PRODUCT
  // ─────────────────────────────────────────────
  NavigationHelper.openProduct(product);


  // EXISTING BEHAVIOR — unchanged
},
      child: Container(
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 14,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image
            Expanded(
              flex: 5,
              child: Stack(
                children: [
                  AppNetworkImage(
                    imageUrl: AppwriteHelper.getImageUrl(product.imageId),
                    width: double.infinity,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                  ),
                  // FIX 35 (muse branch): stock 0 ho to image
                  // par "Out of Stock" badge dikhao.
                  // DISCOUNT (muse branch): us ke neeche "% off"
                  // badge — dono aik Column mein, top-left.
                  if (product.isOutOfStock || product.hasDiscount)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (product.isOutOfStock)
                            const _OutOfStockBadge(),
                          if (product.isOutOfStock &&
                              product.hasDiscount)
                            const SizedBox(height: 4),
                          if (product.hasDiscount)
                            DiscountBadge(
                              discountPercent: product.discountPercent,
                            ),
                        ],
                      ),
                    ),
                  // Favourite button
                  Positioned(
                    top: 8,
                    right: 8,
                    // FIX 25: touch target 32 -> 40 (image par
                    // Positioned hai, layout par koi asar nahi).
                    child: FavouriteButton(
                      product: product,
                      size: 40,
                      iconSize: 20,
                      favColor: const Color(0xFFEF5350),
                      unfavColor: const Color(0xFFEF5350),
                    ),
                  ),
                ],
              ),
            ),

            // Info
            // In VerticalProductCard — the info Expanded section
Expanded(
  flex: 4,
  child: Padding(
    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      mainAxisSize: MainAxisSize.max,   // ← add this
      children: [
        // Name — flex to take available space, never overflow
        Flexible(                        // ← wrap in Flexible
          child: AppText(
            product.displayName(isUrdu),
            isBody: true,
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurface,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            height: 1.3,
          ),
        ),

        // REVIEWS (muse branch): sirf cached average — card
        // khud koi query nahi karta (free tier).
        GetBuilder<ReviewController>(
          builder: (reviewCtrl) {
            final summary =
                reviewCtrl.cachedSummary(product.id);
            if (summary == null || summary.count <= 0) {
              return const SizedBox.shrink();
            }
            return RatingChip(
              average: summary.average,
              count: summary.count,
            );
          },
        ),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              // DISCOUNT (muse branch): discounted price +
              // purani price strikethrough (badge image par hai).
              child: DiscountPrice(
                product: product,
                showBadge: false,
                priceStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ),
            // FIX 25: touch target 28 -> 36 (card ki info
            // section mein Flexible naam hai, is liye overflow
            // nahi hoga — naam zaroorat par 1 line ho jata hai).
            _CardAddStepper(product: product),
          ],
        ),
      ],
    ),
  ),
),
          ],
        ),
      ),
    );
  }
}
// ─────────────────────────────────────────────
//  FIX 35 (muse branch): OUT OF STOCK BADGE
// ─────────────────────────────────────────────
// Search view wali pill jaisi styling — AppColors.redSurface
// background, AppColors.error text (naya rang nahi ghada).
// Sirf tab dikhta hai jab product.isOutOfStock (stock <= 0) ho.
// Text localized hai: 'out_of_stock_msg' -> "Out of Stock" /
// "اسٹاک ختم ہو گیا". Add-to-cart button ko nahi chheda gaya.
class _OutOfStockBadge extends StatelessWidget {
  const _OutOfStockBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.redSurface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        'out_of_stock_msg'.tr,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: AppColors.error,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  CARD QUANTITY STEPPER (muse branch)
// ─────────────────────────────────────────────
// Add dabane ke baad card par hi "− qty +" aa jata hai
// (preview jaisa: halka green pas-e-manzar, safed gol
// minus/plus). Minus se 0 ho to wapas Add button.
// Stock se zyada nahi barhta (CartController rokta hai).
// Guest par bhi chalta hai — login checkout par manga
// jata hai. Service products (cylinder/photocopy) par
// purana "+" hi rehta hai, card tap se sheet khulti hai.
class _CardAddStepper extends StatelessWidget {
  final ProductModel product;

  const _CardAddStepper({required this.product});

  @override
  Widget build(BuildContext context) {
    if (!product.isRegularProduct) {
      return Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.primaryButton,
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(Icons.add, color: Colors.white, size: 20),
      );
    }
    return GetBuilder<CartController>(
      builder: (cart) {
        final qty = cart.quantityOf(product.id);
        if (qty <= 0) {
          return GestureDetector(
            onTap: () =>
                cart.addToCart(product: product, quantity: 1),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.primaryButton,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.add,
                  color: Colors.white, size: 20),
            ),
          );
        }
        return Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.12),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _stepButton(
                icon: Icons.remove,
                onTap: () => cart.decreaseQuantity(product.id),
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  '$qty',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
              _stepButton(
                icon: Icons.add,
                onTap: () => cart.increaseQuantity(product.id),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _stepButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: AppColors.primary, size: 16),
      ),
    );
  }
}
