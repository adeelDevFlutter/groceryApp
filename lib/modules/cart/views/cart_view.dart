// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/controllers/order_controller.dart';
// import 'package:grocery_app/modules/cart/widgets/cart_item_tile.dart';
// import 'package:grocery_app/modules/cart/widgets/cart_summary_section.dart';
// import 'package:grocery_app/modules/cart/widgets/empty_cart_widgets.dart';

// import '../../../controllers/cart_controller.dart';



// class CartView extends StatefulWidget {
//   const CartView({super.key});

//   @override
//   State<CartView> createState() => _CartViewState();
// }

// class _CartViewState extends State<CartView> {
//   final CartController controller =
//       Get.find<CartController>();
//   late final OrderController orderController;

//   @override
//   void initState() {
//     super.initState();

//     orderController = Get.put(OrderController());
//   }

//   @override
//   void dispose() {
//     Get.delete<OrderController>();

//     super.dispose();
//   }

      
      

//   @override
//   Widget build(BuildContext context) {

//     return SafeArea(
//       child: Scaffold(
      
//         backgroundColor:
//             const Color(0xFFF8F8F8),
      
//         appBar: AppBar(
      
//           title: const Text("My Cart"),
      
//           centerTitle: true,
//         ),
      
//         body: GetBuilder<CartController>(
      
//           builder: (_) {
      
//             if (controller.cartItems.isEmpty) {
      
//               return const EmptyCartWidget();
//             }
      
//             return Column(
      
//               children: [
      
//                 Expanded(
      
//                   child: ListView.builder(
      
//                     padding:
//                         const EdgeInsets.all(20),
      
//                     itemCount:
//                         controller.cartItems.length,
      
//                     itemBuilder:
//                         (context, index) {
      
//                       final item =
//                           controller.cartItems[index];
      
//                       return CartItemTile(
//                         item: item,
//                       );
//                     },
//                   ),
//                 ),
      
//                 CartSummarySection(),
      
//               ],
//             );
//           },
//         ),
//       ),
//     );
//   }
// }



// lib/modules/cart/views/cart_view.dart
// lib/modules/cart/views/cart_view.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/cart_controller.dart';
import 'package:grocery_app/controllers/order_controller.dart';
import 'package:grocery_app/core/constants/app_colors.dart';
import 'package:grocery_app/core/routes/app_routes.dart';
import 'package:grocery_app/core/services/guest_mode_service.dart';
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
    
    // ── GUEST GUARD — show locked state instead of real cart ──
    final isGuest = Get.find<GuestService>().isGuest;
    if (isGuest) {
      return _buildGuestLockedState(context, theme);
    }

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

  // ── GUEST LOCKED STATE ──
  Widget _buildGuestLockedState(BuildContext context, ThemeData theme) {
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
                    Icons.shopping_cart_outlined,
                    color: AppColors.primary,
                    size: 48,
                  ),
                ),
                const SizedBox(height: 20),
                AppText(
                  'login_to_view_cart'.tr,
                  isHeading: true,
                  color: theme.colorScheme.onSurface,
                ),
                const SizedBox(height: 8),
                AppText(
                  'login_to_view_cart_sub'.tr,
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
                      backgroundColor: AppColors.primary,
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
      ),
    );
  }
}