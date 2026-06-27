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
import 'package:flutter/widgets.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:get/get_state_manager/src/simple/get_state.dart';
import 'package:grocery_app/controllers/cart_controller.dart';
import 'package:grocery_app/controllers/order_controller.dart';
import 'package:grocery_app/modules/cart/widgets/cart_item_tile.dart';
import 'package:grocery_app/modules/cart/widgets/cart_summary_section.dart';
import 'package:grocery_app/modules/cart/widgets/empty_cart_widgets.dart';

class CartView extends StatelessWidget {   // ← StatelessWidget now
  const CartView({super.key});

  @override
  Widget build(BuildContext context) {
    final cartController  = Get.find<CartController>();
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
        statusBarIconBrightness: Brightness.dark,),
          title: const Text('My Cart', style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: Color(0xFF1A1A2E),
          ),),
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
}