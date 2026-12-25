import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/cart_controller.dart';
import 'package:grocery_app/controllers/favourate_controller.dart';
import 'package:grocery_app/controllers/language_controller.dart';
import 'package:grocery_app/controllers/navigation_controller.dart';
import 'package:grocery_app/core/constants/app_colors.dart';
import 'package:grocery_app/core/helpers/appwrite_helper.dart';
import 'package:grocery_app/core/routes/app_routes.dart';
import 'package:grocery_app/core/services/guest_mode_service.dart';
import 'package:grocery_app/core/theme/app_bar_extension.dart';
import 'package:grocery_app/core/theme/app_colors.dart';
import 'package:grocery_app/data/models/product_model.dart';
import 'package:grocery_app/modules/product/widgets/app_network_image.dart';
import 'package:grocery_app/shared/widgets/app_text.dart';
import 'package:grocery_app/widgets/discount_price.dart';

class FavouritesView extends StatefulWidget {
  const FavouritesView({super.key});

  @override
  State<FavouritesView> createState() => _FavouritesViewState();
}

class _FavouritesViewState extends State<FavouritesView>
    with TickerProviderStateMixin {
  late final AnimationController _fadeCtrl;
  late final Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _fadeCtrl.forward();
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    // ── GUEST GUARD — show locked state instead of real favourites ──
    final isGuest = Get.find<GuestService>().isGuest;
    if (isGuest) {
      return _buildGuestLockedState(context, theme);
    }

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        forceMaterialTransparency: true,
        elevation: 0,
         systemOverlayStyle: context.statusBarStyle,
        title: AppText(
          'favourites'.tr,
          isTitle: true,
          color: theme.colorScheme.onSurface,
        ),
        centerTitle: true,
        actions: [
          GetBuilder<FavouritesController>(
            builder: (ctrl) {
              if (ctrl.favourites.isEmpty) return const SizedBox();
              return GestureDetector(
                onTap: () => _showClearDialog(context, ctrl),
                child: Container(
                  margin: const EdgeInsets.all(8),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.error.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: AppText(
                    'clear_all'.tr,
                    isCaption: true,
                    color: AppColors.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnim,
        child: GetBuilder<FavouritesController>(
          builder: (ctrl) {
            if (ctrl.favourites.isEmpty) return _buildEmptyState(context, theme);

            return SafeArea(
              bottom: true,
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                physics: const BouncingScrollPhysics(),
                itemCount: ctrl.favourites.length,
                itemBuilder: (context, index) {
                  return _FavouriteItemCard(
                    product: ctrl.favourites[index],
                    onRemove: () =>
                        ctrl.removeFromFavourites(ctrl.favourites[index].id),
                    onAddToCart: () {
                      if (Get.find<CartController>().isInCart(ctrl.favourites[index].id)) {
                        Get.snackbar(
  '',
  '',
  snackPosition: SnackPosition.TOP,
  backgroundColor: AppColors.warning,
  colorText: Colors.white,
  margin: const EdgeInsets.all(16),
  borderRadius: 16,
  duration: const Duration(seconds: 2),

  titleText: Text(
    'already_in_cart'.tr,
    style: const TextStyle(
      color: Colors.white,
      fontSize: 16,
      fontWeight: FontWeight.bold,
    ),
  ),

  messageText: RichText(
    text: TextSpan(
      style: const TextStyle(
        color: Colors.white,
        fontSize: 14,
      ),
      children: [
        TextSpan(
          text: ctrl.favourites[index].displayName(
            Get.find<LanguageController>().isUrdu.value,
          ),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        TextSpan(
          text: ' ${'already_in_cart_msg'.tr}',
        ),
      ],
    ),
  ),
);
                        return;
                      }
                      
                      Get.find<CartController>().addToCart(
                        product: ctrl.favourites[index],
                        quantity: 1,
                      );
                      Get.snackbar(
  '',
  '',
  snackPosition: SnackPosition.TOP,
  backgroundColor: const Color(0xFF4CAF50),
  colorText: Colors.white,
  duration: const Duration(seconds: 2),
  margin: const EdgeInsets.all(16),
  borderRadius: 16,

  titleText: Text(
    'added'.tr,
    style: const TextStyle(
      color: Colors.white,
      fontSize: 16,
      fontWeight: FontWeight.bold,
    ),
  ),

  messageText: RichText(
    text: TextSpan(
      style: const TextStyle(
        color: Colors.white,
        fontSize: 14,
      ),
      children: [
        TextSpan(
          text: ctrl.favourites[index].displayName(
            Get.find<LanguageController>().isUrdu.value,
          ),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        TextSpan(
          text: ' ${'added_to_cart_msg'.tr}',
        ),
      ],
    ),
  ),
);
                    },
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }

  // ── GUEST LOCKED STATE ──
  Widget _buildGuestLockedState(BuildContext context, ThemeData theme) {
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        forceMaterialTransparency: true,
        elevation: 0,
        systemOverlayStyle: context.statusBarStyle,
        title: AppText(
          'favourites'.tr,
          isTitle: true,
          color: theme.colorScheme.onSurface,
        ),
        centerTitle: true,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.favorite_border_rounded,
                  color: AppColors.primary,
                  size: 48,
                ),
              ),
              const SizedBox(height: 20),
              AppText(
                'login_to_view_fav'.tr,
                isHeading: true,
                color: theme.colorScheme.onSurface,
              ),
              const SizedBox(height: 8),
              AppText(
                'login_to_view_fav_sub'.tr,
                isBody: true,
                color: Colors.grey.shade500,
                textAlign: TextAlign.center,
                height: 1.5,
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    Get.find<GuestService>().exitGuestMode();
                    Get.offAllNamed(AppRoutes.login);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryButton,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: AppText(
                    'login_signup'.tr,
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

  Widget _buildEmptyState(BuildContext context, ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: AppColors.error.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.favorite_border_rounded,
              color: AppColors.error,
              size: 48,
            ),
          ),
          const SizedBox(height: 20),
          AppText(
            'no_favourites'.tr,
            isHeading: true,
            color: theme.colorScheme.onSurface,
          ),
          const SizedBox(height: 8),
          AppText(
            'no_fav_sub'.tr,
            isBody: true,
            color: Colors.grey.shade500,
            textAlign: TextAlign.center,
            height: 1.5,
          ),
          const SizedBox(height: 28),
          GestureDetector(
            onTap: () => Get.find<NavigationController>().changeIndex(0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(30),
              ),
              child: AppText(
                'browse_products'.tr,
                isButton: true,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showClearDialog(BuildContext context, FavouritesController ctrl) {
    final theme = Theme.of(context);
    
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        backgroundColor: theme.cardColor,
        title: AppText(
          'clear_favourites_title'.tr,
          isTitle: true,
          color: theme.colorScheme.onSurface,
        ),
        content: AppText(
          'clear_favourites_msg'.tr,
          isBody: true,
          color: Colors.grey,
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: AppText(
              'cancel'.tr,
              isButton: true,
              color: Colors.grey,
            ),
          ),
          TextButton(
            onPressed: () {
              ctrl.clearFavourites();
              Get.back();
            },
            child: AppText(
              'clear'.tr,
              isButton: true,
              color: AppColors.error,
            ),
          ),
        ],
      ),
    );
  }
}

// ── FAVOURITE ITEM CARD ───────────────────────────────────────
class _FavouriteItemCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback onRemove;
  final VoidCallback onAddToCart;

  const _FavouriteItemCard({
    required this.product,
    required this.onRemove,
    required this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // ✅ Get the current language state
    final isUrdu = Get.find<LanguageController>().isUrdu.value;

    return Dismissible(
      key: Key(product.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: AppColors.error.withOpacity(0.1),
          borderRadius: BorderRadius.circular(18),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(
          Icons.delete_outline_rounded,
          color: AppColors.error,
          size: 26,
        ),
      ),
      onDismissed: (_) => onRemove(),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Product Image
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 76,
                height: 76,
                color: theme.scaffoldBackgroundColor,
                child: product.imageId.isNotEmpty
                    ? AppNetworkImage(
                        imageUrl: AppwriteHelper.getImageUrl(product.imageId),
                        width: 76,
                        height: 76,
                        borderRadius: BorderRadius.circular(12),
                      )
                    : const Icon(
                        Icons.image_outlined,
                        color: Colors.grey,
                      ),
              ),
            ),
            const SizedBox(width: 14),

            // Product Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ✅ Use displayName with isUrdu parameter
                  Obx(() {
  final isUrdu = Get.find<LanguageController>().isUrdu.value;
  return AppText(
    product.displayName(isUrdu),
    isBody: true,
    fontWeight: FontWeight.w700,
    color: theme.colorScheme.onSurface,
    maxLines: 2,
    overflow: TextOverflow.ellipsis,
  );
}),
                  const SizedBox(height: 4),
                  AppText(
                    product.unit,
                    isCaption: true,
                    color: Colors.grey.shade500,
                    fontWeight: FontWeight.w500,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      // DISCOUNT (muse branch): discounted price +
                      // purani price strikethrough + "% off" badge.
                      // Style pehle jaisi (titleLarge + primary).
                      DiscountPrice(
                        product: product,
                        priceStyle: (theme.textTheme.titleLarge ??
                                const TextStyle(fontSize: 22))
                            .copyWith(color: AppColors.primary),
                      ),
                      if (product.isFeatured) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.warning.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: AppText(
                            'deal'.tr,
                            isCaption: true,
                            fontWeight: FontWeight.w700,
                            color: AppColors.warning,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),

            // Actions
            Column(
              children: [
                // Remove
                GestureDetector(
                  onTap: onRemove,
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: AppColors.error.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.favorite_rounded,
                      color: AppColors.error,
                      size: 16,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                // Add to cart
                GestureDetector(
                  onTap: onAddToCart,
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.add_shopping_cart_rounded,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}