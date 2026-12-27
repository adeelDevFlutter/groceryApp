//       child: Scaffold(
      
//         backgroundColor:
      
//         appBar: AppBar(
      
//           title: const Text("My Cart"),
      
//           centerTitle: true,
      
//         body: GetBuilder<CartController>(
      
      
//               children: [
      
//                 Expanded(
      
//                   child: ListView.builder(
      
//                     padding:
      
//                     itemCount:
//                         controller.cartItems.length,
      
//                     itemBuilder:
      
      
//                         item: item,
      
//                 CartSummarySection(),
      

// lib/modules/cart/views/cart_view.dart
// lib/modules/cart/views/cart_view.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/cart_controller.dart';
import 'package:grocery_app/controllers/order_controller.dart';
import 'package:grocery_app/core/theme/app_bar_extension.dart';
import 'package:grocery_app/core/theme/app_colors.dart';
import 'package:grocery_app/modules/cart/widgets/cart_item_tile.dart';
import 'package:grocery_app/modules/cart/widgets/cart_summary_section.dart';
import 'package:grocery_app/modules/cart/widgets/empty_cart_widgets.dart';
import 'package:grocery_app/shared/widgets/app_text.dart';

class CartView extends StatelessWidget {
  const CartView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    // GUEST CART: guest ko bhi asal tokri dikhti hai — login
    // sirf checkout dabane par manga jata hai.
    final cartController = Get.find<CartController>();
    final orderController = Get.find<OrderController>();

    return SafeArea(
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          forceMaterialTransparency: true,
          elevation: 0,
           systemOverlayStyle: context.statusBarStyle,
          title: AppText(
            'my_cart'.tr,
            isTitle: true,
            color: theme.colorScheme.onSurface,
          ),
          centerTitle: true,
          // CLEAR CART: AppBar ke aakhir mein, sirf tokri
          // bhari ho tab. Laal rang is liye ke ye mitane
          // wala kaam hai, aam button jaisa hara nahi.
          actions: [
            GetBuilder<CartController>(
              builder: (_) => cartController.cartItems.isEmpty
                  ? const SizedBox.shrink()
                  : TextButton(
                      onPressed: () =>
                          _showClearCartDialog(context, cartController),
                      child: AppText(
                        'clear_cart'.tr,
                        isButton: true,
                        color: AppColors.error,
                      ),
                    ),
            ),
          ],
        ),
        body: GetBuilder<CartController>(
          builder: (_) {
            if (cartController.cartItems.isEmpty) {
              return const EmptyCartWidget();
            }
            return Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: cartController.cartItems.length,
                    itemBuilder: (_, i) =>
                        CartItemTile(item: cartController.cartItems[i]),
                  ),
                ),
                 CartSummarySection(),
              ],
            );
          },
        ),
      ),
    );
  }

  void _showClearCartDialog(
      BuildContext context, CartController cartController) {
    final theme = Theme.of(context);
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        backgroundColor: theme.cardColor,
        title: AppText(
          'clear_cart_title'.tr,
          isTitle: true,
          color: theme.colorScheme.onSurface,
        ),
        content: AppText(
          'clear_cart_msg'.tr,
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
              cartController.clearCart();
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
