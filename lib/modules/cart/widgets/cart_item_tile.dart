

// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/controllers/language_controller.dart';
// import 'package:grocery_app/core/helpers/appwrite_helper.dart';
// import 'package:grocery_app/data/models/cart_model.dart';
// import 'package:grocery_app/modules/product/widgets/app_network_image.dart';
// import '../../../controllers/cart_controller.dart';

// class CartItemTile extends StatelessWidget {
//   final CartModel item;

//   CartItemTile({super.key, required this.item});

//   final CartController controller = Get.find<CartController>();

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 18),
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(24),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.03),
//             blurRadius: 10,
//           ),
//         ],
//       ),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.center,
//         children: [

//           // ── IMAGE  ──────────────────────────────────────
//           // ✅ Fixed: wrap in SizedBox so the image never
//           //    grows beyond 80×80 inside the Row
//           // CartItemTile — replace the SizedBox child:
// SizedBox(
//   width: 80,
//   height: 80,
//   child: AppNetworkImage(
//     imageUrl: AppwriteHelper.getImageUrl(item.product.imageId),
//     width: 80,
//     height: 80,
//     borderRadius: BorderRadius.circular(16),
//   ),
// ),

//           const SizedBox(width: 16),

//           // ── INFO  ───────────────────────────────────────
//           // ✅ Expanded absorbs all remaining width
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   item.product.displayName(Get.find<LanguageController>().isUrdu.value),
//                   maxLines: 2,
//                   overflow: TextOverflow.ellipsis,
//                   style: const TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 const SizedBox(height: 6),
//                 Text(
//                   "Rs ${item.product.price}",
//                   style: const TextStyle(
//                     color: Colors.green,
//                     fontSize: 16,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 const SizedBox(height: 10),
//                 Row(
//                   mainAxisSize: MainAxisSize.min, // ✅ don't stretch the inner row
//                   children: [
//                     quantityButton(
//                       icon: Icons.remove,
//                       onTap: () =>
//                           controller.decreaseQuantity(item.product.id),
//                     ),
//                     Padding(
//                       padding: const EdgeInsets.symmetric(horizontal: 14),
//                       child: Text(
//                         item.quantity.toString(),
//                         style: const TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ),
//                     quantityButton(
//                       icon: Icons.add,
//                       onTap: () =>
//                           controller.increaseQuantity(item.product.id),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),

//           const SizedBox(width: 12),

//           // ── DELETE  ─────────────────────────────────────
//           GestureDetector(
//             onTap: () => controller.removeItem(item.product.id),
//             child: Container(
//               padding: const EdgeInsets.all(10),
//               decoration: BoxDecoration(
//                 color: Colors.red.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(14),
//               ),
//               child: const Icon(Icons.delete_outline, color: Colors.red),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget quantityButton({
//     required IconData icon,
//     required VoidCallback onTap,
//   }) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         padding: const EdgeInsets.all(8),
//         decoration: BoxDecoration(
//           color: Colors.green,
//           borderRadius: BorderRadius.circular(12),
//         ),
//         child: Icon(icon, color: Colors.white, size: 18),
//       ),
//     );
//   }
// }



import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/language_controller.dart';
import 'package:grocery_app/core/constants/app_colors.dart';
import 'package:grocery_app/core/helpers/appwrite_helper.dart';
import 'package:grocery_app/core/theme/app_colors.dart';
import 'package:grocery_app/data/models/cart_model.dart';
import 'package:grocery_app/modules/product/widgets/app_network_image.dart';
import 'package:grocery_app/shared/widgets/app_text.dart';
import '../../../controllers/cart_controller.dart';

class CartItemTile extends StatelessWidget {
  final CartModel item;

  CartItemTile({super.key, required this.item});

  final CartController controller = Get.find<CartController>();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isUrdu = Get.find<LanguageController>().isUrdu.value;

    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // ── IMAGE ──────────────────────────────────────
          SizedBox(
            width: 80,
            height: 80,
            child:  AppNetworkImage(
              imageUrl: AppwriteHelper.getImageUrl(item.product.imageId),
              width: 80,
              height: 80,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          const SizedBox(width: 16),

          // ── INFO ───────────────────────────────────────
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  item.product.displayName(isUrdu),
                  isTitle: true,
                  color: theme.colorScheme.onSurface,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                AppText(
                  "Rs ${item.product.price}",
                  isTitle: true,
                  color: AppColors.primary,
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    quantityButton(
                      icon: Icons.remove,
                      onTap: () => controller.decreaseQuantity(item.product.id),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: AppText(
                        item.quantity.toString(),
                        isTitle: true,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    quantityButton(
                      icon: Icons.add,
                      onTap: () => controller.increaseQuantity(item.product.id),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),

          // ── DELETE ─────────────────────────────────────
          GestureDetector(
            onTap: () => controller.removeItem(item.product.id),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.error.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.delete_outline, color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }

  Widget quantityButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: Colors.white, size: 18),
      ),
    );
  }
}