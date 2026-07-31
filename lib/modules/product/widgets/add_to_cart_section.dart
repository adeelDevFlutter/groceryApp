
// // lib/shared/widgets/add_to_cart_section.dart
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
//                   _qtyBtn(
//                     icon: Icons.remove,
//                     onTap: ctrl.decreaseQuantity,
//                   ),
//                   Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 16),
//                     child: Text(
//                       '${ctrl.quantity}',
//                       style: const TextStyle(
//                           fontSize: 18, fontWeight: FontWeight.bold),
//                     ),
//                   ),
//                   _qtyBtn(
//                     icon: Icons.add,
//                     onTap: ctrl.increaseQuantity,
//                   ),
//                 ],
//               ),
//             ),

//             const SizedBox(width: 16),

//             // ── ADD TO CART BUTTON ─────────────────────
//             Expanded(
//               child: GestureDetector(
//                 onTap: () {

//                    if (Get.find<GuestService>().isGuest) {
//     GuestService.showLoginPrompt(action: 'add items to cart');
//     return;
//   }
                  
//                   cartController.addToCart(
//                     product:  product,
//                     quantity: productController.quantity,
//                   );
//                   productController.resetQuantity();
//                   if (product.stock <= 0 || !product.isAvailable) {
//                     // Get.snackbar(
//                     //   '❌ Out of Stock',
//                     //   '${product.name} cannot be added — out of stock',
//                     //   snackPosition: SnackPosition.TOP,
//                     //   backgroundColor: const Color(0xFFE53935),
//                     //   colorText: Colors.white,
//                     //   margin: const EdgeInsets.all(16),
//                     //   borderRadius: 12,
//                     //   duration: const Duration(seconds: 3),
//                     // );
//                     return;
//                   }
//                   Get.snackbar(
//                     '🛒 Added!',
//                     '${product.name} added to cart',
//                     snackPosition: SnackPosition.TOP,
//                     backgroundColor: const Color(0xFF4CAF50),
//                     colorText: Colors.white,
//                     borderRadius: 16,
//                     margin: const EdgeInsets.all(16),
//                   );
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
import 'package:grocery_app/controllers/product_controller.dart';
import 'package:grocery_app/core/services/guest_mode_service.dart';
import 'package:grocery_app/data/models/product_model.dart';

class AddToCartSection extends StatelessWidget {
  final ProductModel product;

  const AddToCartSection({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final cartController    = Get.find<CartController>();
    final productController = Get.find<ProductController>();

    return Positioned(
      left: 20,
      right: 20,
      bottom: 20,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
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
                  _qtyBtn(icon: Icons.remove, onTap: ctrl.decreaseQuantity),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      '${ctrl.quantity}',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  _qtyBtn(icon: Icons.add, onTap: ctrl.increaseQuantity),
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
                      '❌ Out of Stock',
                      '${product.name} is currently unavailable',
                      snackPosition: SnackPosition.TOP,
                      backgroundColor: const Color(0xFFE53935),
                      colorText: Colors.white,
                      margin: const EdgeInsets.all(16),
                      borderRadius: 12,
                      duration: const Duration(seconds: 2),
                    );
                    return;
                  }

                  // ── Already in cart check ────────────
                  final alreadyInCart = cartController.cartItems
                      .any((i) => i.product.id == product.id);

                  if (alreadyInCart) {
                    Get.snackbar(
                      '🛒 Already in Cart',
                      '${product.name} is already in your cart',
                      snackPosition: SnackPosition.TOP,
                      backgroundColor: const Color(0xFFFF9800),
                      colorText: Colors.white,
                      margin: const EdgeInsets.all(16),
                      borderRadius: 16,
                      duration: const Duration(seconds: 2),
                    );
                    return;
                  }

                  // ── Add to cart ──────────────────────
                  // cartController.addToCart(
                  //   product:  product,
                  //   quantity: productController.quantity,
                  // );
                  // productController.resetQuantity();

                  // Get.snackbar(
                  //   '✅ Added!',
                  //   '${product.name} added to cart',
                  //   snackPosition: SnackPosition.TOP,
                  //   backgroundColor: const Color(0xFF4CAF50),
                  //   colorText: Colors.white,
                  //   borderRadius: 16,
                  //   margin: const EdgeInsets.all(16),
                  //   duration: const Duration(seconds: 2),
                  // );

                  cartController.addToCart(
  product: product,
  quantity: productController.quantity,
);

productController.resetQuantity();

Get.back(result: true);
                  

                 
                },
                child: Container(
                  height: 60,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF43A047), Color(0xFF66BB6A)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Center(
                    child: Text(
                      'Add To Cart',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                
              ),
              
            ),
          ],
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
          color: const Color(0xFFE8F5E9),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: const Color(0xFF4CAF50), size: 20),
      ),
    );
  }
}