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
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/cart_controller.dart';
import 'package:grocery_app/controllers/order_controller.dart';
import 'package:grocery_app/core/routes/app_routes.dart';
import 'package:grocery_app/core/services/guest_mode_service.dart';
import 'package:grocery_app/modules/cart/widgets/cart_item_tile.dart';
import 'package:grocery_app/modules/cart/widgets/cart_summary_section.dart';
import 'package:grocery_app/modules/cart/widgets/empty_cart_widgets.dart';

class CartView extends StatelessWidget {
  const CartView({super.key});

  @override
  Widget build(BuildContext context) {
    // ── GUEST GUARD — show locked state instead of real cart ──
    final isGuest = Get.find<GuestService>().isGuest;
    if (isGuest) {
      return _buildGuestLockedState();
    }

    final cartController = Get.find<CartController>();
    final orderController = Get.find<OrderController>();

    return SafeArea(
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F8F8),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          forceMaterialTransparency: true,
          elevation: 0,
          systemOverlayStyle: const SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.dark,
          ),
          title: const Text(
            'My Cart',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1A1A2E),
            ),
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
  Widget _buildGuestLockedState() {
    return SafeArea(
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F8F8),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          forceMaterialTransparency: true,
          elevation: 0,
          systemOverlayStyle: const SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.dark,
          ),
          title: const Text(
            'My Cart',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1A1A2E),
            ),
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
                    color: const Color(0xFFE8F5E9),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.shopping_cart_outlined,
                      color: Color(0xFF4CAF50), size: 48),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Login to View Your Cart',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1A1A2E),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Add items and checkout faster\nonce you\'re logged in',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[500],
                    height: 1.5,
                  ),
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
                      backgroundColor: const Color(0xFF4CAF50),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      elevation: 0,
                    ),
                    child: const Text('Login / Sign Up',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700)),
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