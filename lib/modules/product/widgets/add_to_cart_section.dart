


// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/controllers/cart_controller.dart';
// import 'package:grocery_app/controllers/product_controller.dart';
// import 'package:grocery_app/core/services/guest_mode_service.dart';
// import 'package:grocery_app/data/models/product_model.dart';

// class AddToCartSection extends StatelessWidget {
//   final ProductModel product;

//   const AddToCartSection({super.key, required this.product});

//   @override
//   Widget build(BuildContext context) {
//     final cartController    = Get.find<CartController>();
//     final productController = Get.find<ProductController>();

//     return Positioned(
//       left: 20,
//       right: 20,
//       bottom: 20,
//       child: Container(
//         padding: const EdgeInsets.all(18),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(30),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.08),
//               blurRadius: 20,
//             ),
//           ],
//         ),
//         child: Row(
//           children: [
//             // ── QUANTITY SELECTOR ──────────────────────
//             GetBuilder<ProductController>(
//               builder: (ctrl) => Row(
//                 children: [
//                   _qtyBtn(icon: Icons.remove, onTap: ctrl.decreaseQuantity),
//                   Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 16),
//                     child: Text(
//                       '${ctrl.quantity}',
//                       style: const TextStyle(
//                           fontSize: 18, fontWeight: FontWeight.bold),
//                     ),
//                   ),
//                   _qtyBtn(icon: Icons.add, onTap: ctrl.increaseQuantity),
//                 ],
//               ),
//             ),

//             const SizedBox(width: 16),

//             // ── ADD TO CART BUTTON ─────────────────────
//             Expanded(
//               child: GestureDetector(
//                 onTap: () {
//                   // ── Guest check ──────────────────────
//                   if (Get.find<GuestService>().isGuest) {
//                     GuestService.showLoginPrompt(action: 'add items to cart');
//                     return;
//                   }

//                   // ── Out of stock check ───────────────
//                   if (product.stock <= 0 || !product.isAvailable) {
//                     Get.snackbar(
//                       '❌ Out of Stock',
//                       '${product.name} is currently unavailable',
//                       snackPosition: SnackPosition.TOP,
//                       backgroundColor: const Color(0xFFE53935),
//                       colorText: Colors.white,
//                       margin: const EdgeInsets.all(16),
//                       borderRadius: 12,
//                       duration: const Duration(seconds: 2),
//                     );
//                     return;
//                   }

//                   // ── Already in cart check ────────────
//                   final alreadyInCart = cartController.cartItems
//                       .any((i) => i.product.id == product.id);

//                   if (alreadyInCart) {
//                     Get.snackbar(
//                       '🛒 Already in Cart',
//                       '${product.name} is already in your cart',
//                       snackPosition: SnackPosition.TOP,
//                       backgroundColor: const Color(0xFFFF9800),
//                       colorText: Colors.white,
//                       margin: const EdgeInsets.all(16),
//                       borderRadius: 16,
//                       duration: const Duration(seconds: 2),
//                     );
//                     return;
//                   }

//                   // ── Add to cart ──────────────────────
//                   // cartController.addToCart(
//                   //   product:  product,
//                   //   quantity: productController.quantity,
//                   // );
//                   // productController.resetQuantity();

//                   // Get.snackbar(
//                   //   '✅ Added!',
//                   //   '${product.name} added to cart',
//                   //   snackPosition: SnackPosition.TOP,
//                   //   backgroundColor: const Color(0xFF4CAF50),
//                   //   colorText: Colors.white,
//                   //   borderRadius: 16,
//                   //   margin: const EdgeInsets.all(16),
//                   //   duration: const Duration(seconds: 2),
//                   // );

//                   cartController.addToCart(
//   product: product,
//   quantity: productController.quantity,
// );

// productController.resetQuantity();

// Get.back(result: true);
                  

                 
//                 },
//                 child: Container(
//                   height: 60,
//                   decoration: BoxDecoration(
//                     gradient: const LinearGradient(
//                       colors: [Color(0xFF43A047), Color(0xFF66BB6A)],
//                     ),
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                   child: const Center(
//                     child: Text(
//                       'Add To Cart',
//                       style: TextStyle(
//                         color: Colors.white,
//                         fontSize: 18,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ),
//                 ),
                
//               ),
              
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _qtyBtn({required IconData icon, required VoidCallback onTap}) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         width: 38,
//         height: 38,
//         decoration: BoxDecoration(
//           color: const Color(0xFFE8F5E9),
//           borderRadius: BorderRadius.circular(12),
//         ),
//         child: Icon(icon, color: const Color(0xFF4CAF50), size: 20),
//       ),
//     );
//   }
// }





import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/cart_controller.dart';
import 'package:grocery_app/controllers/language_controller.dart';
import 'package:grocery_app/controllers/product_controller.dart';
import 'package:grocery_app/core/constants/app_colors.dart';
import 'package:grocery_app/core/constants/widgetHelpers.dart';
import 'package:grocery_app/core/services/guest_mode_service.dart';
import 'package:grocery_app/core/theme/app_colors.dart';
import 'package:grocery_app/data/models/product_model.dart';
import 'package:grocery_app/shared/widgets/app_text.dart';

class AddToCartSection extends StatelessWidget {
  final ProductModel product;

  const AddToCartSection({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cartController = Get.find<CartController>();
    final productController = Get.find<ProductController>();

    return Positioned(
      left: 20,
      right: 20,
      bottom: 10,
      child: SafeArea(
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 20,
              ),
            ],
          ),
          child: Row(
            children: [
              // ── QUANTITY SELECTOR ──────────────────────
              GetBuilder<ProductController>(
                builder: (ctrl) => Row(
                  children: [
                    _qtyBtn(
                      icon: Icons.remove,
                      onTap: ctrl.decreaseQuantity,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: AppText(
                        '${ctrl.quantity}',
                        isTitle: true,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    _qtyBtn(
                      icon: Icons.add,
                      onTap: ctrl.increaseQuantity,
                    ),
                  ],
                ),
              ),
        
              const SizedBox(width: 16),
        
              // ── ADD TO CART BUTTON ─────────────────────
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    // ── Guest check ──────────────────────
                    if (Get.find<GuestService>().isGuest) {
                      GuestService.showLoginPrompt(action: 'add items to cart');
                      return;
                    }
        
                    // ── Out of stock check ───────────────
                    if (product.stock <= 0 || !product.isAvailable) {
                     Get.snackbar(
          '',
          '',
          snackPosition: SnackPosition.TOP,
          backgroundColor: AppColors.error,
          colorText: Colors.white,
          margin: const EdgeInsets.all(16),
          borderRadius: 12,
          duration: const Duration(seconds: 2),
        
          titleText: Text(
            'out_of_stock'.tr,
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
            text: product.displayName(
              Get.find<LanguageController>().isUrdu.value,
            ),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
          TextSpan(
            text: ' ${'currently_unavailable'.tr}',
          ),
        ],
            ),
          ),
        );
                      return;
                    }
        
                    // ── Already in cart check ────────────
                    final alreadyInCart = cartController.cartItems
                        .any((i) => i.product.id == product.id);
        
                        
                       
        
                    if (alreadyInCart) {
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
            text: product.displayName(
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
        
                    cartController.addToCart(
                      product: product,
                      quantity: productController.quantity,
                    );
                    productController.resetQuantity();
                 
                    Get.back(result: true);
                    Future.delayed(                        // ← then show snackbar on the screen below
          const Duration(milliseconds: 100),
          () => WidgetHelpers.successSnackbar('added'.tr, '${product.name} ${'added_to_cart'.tr}')
          //  Get.snackbar(
          //   '✅ added'.tr,
          //   '${product.name} added_to_cart'.tr,
          //   snackPosition: SnackPosition.TOP,
          //   backgroundColor: const Color(0xFF4CAF50),
          //   colorText: Colors.white,
          //   borderRadius: 16,
          //   margin: const EdgeInsets.all(16),
          //   duration: const Duration(seconds: 2),
          // ),
        );
                  },
                  child: Container(
                    height: 60,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.primary, AppColors.success],
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Center(
                      child: AppText(
                        'add_to_cart'.tr,
                        isButton: true,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _qtyBtn({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: AppColors.primary, size: 20),
      ),
    );
  }
}