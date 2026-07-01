// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/core/helpers/appwrite_helper.dart';
// import 'package:grocery_app/data/models/cart_model.dart';

// import '../../../controllers/cart_controller.dart';


// class CartItemTile extends StatelessWidget {

//   final CartModel item;

//   CartItemTile({
//     super.key,
//     required this.item,
//   });

//   final CartController controller =
//       Get.find<CartController>();

//   @override
//   Widget build(BuildContext context) {

//     return Container(

//       margin: const EdgeInsets.only(
//         bottom: 18,
//       ),

//       padding: const EdgeInsets.all(16),

//       decoration: BoxDecoration(

//         color: Colors.white,

//         borderRadius:
//             BorderRadius.circular(24),

//         boxShadow: [

//           BoxShadow(
//             color:
//                 Colors.black.withOpacity(
//               0.03,
//             ),

//             blurRadius: 10,
//           ),
//         ],
//       ),

//       child: Row(

//         children: [

//           /// IMAGE
//           ClipRRect(
//   borderRadius: BorderRadius.circular(20),
//   child: Image.network(
//   AppwriteHelper.getImageUrl(item.product.imageId),
//   fit: BoxFit.cover,
//   errorBuilder: (_, __, ___) {
//     return Container(
//       color: Colors.grey.shade200,
//       child: const Icon(Icons.broken_image),
//     );
//   },
// ),
// ),

//           const SizedBox(width: 16),

//           /// INFO
//           Expanded(

//             child: Column(

//               crossAxisAlignment:
//                   CrossAxisAlignment.start,

//               children: [

//                 Text(

//                   item.product.name,

//                   maxLines: 1,

//                   overflow:
//                       TextOverflow.ellipsis,

//                   style: const TextStyle(
//                     fontSize: 18,
//                     fontWeight:
//                         FontWeight.bold,
//                   ),
//                 ),

//                 const SizedBox(height: 8),

//                 Text(

//                   "\$${item.product.price}",

//                   style: const TextStyle(
//                     color: Colors.green,
//                     fontSize: 18,
//                     fontWeight:
//                         FontWeight.bold,
//                   ),
//                 ),

//                 const SizedBox(height: 12),

//                 Row(

//                   children: [

//                     quantityButton(

//                       icon: Icons.remove,

//                       onTap: () {

//                         controller
//                             .decreaseQuantity(
//                           item.product.id,
//                         );
//                       },
//                     ),

//                     Padding(

//                       padding:
//                           const EdgeInsets.symmetric(
//                         horizontal: 14,
//                       ),

//                       child: Text(

//                         item.quantity.toString(),

//                         style: const TextStyle(
//                           fontSize: 18,
//                           fontWeight:
//                               FontWeight.bold,
//                         ),
//                       ),
//                     ),

//                     quantityButton(

//                       icon: Icons.add,

//                       onTap: () {

//                         controller
//                             .increaseQuantity(
//                           item.product.id,
//                         );
//                       },
//                     ),

//                   ],
//                 ),

//               ],
//             ),
//           ),

//           /// DELETE
//           GestureDetector(

//             onTap: () {

//               controller.removeItem(
//                 item.product.id,
//               );
//             },

//             child: Container(

//               padding:
//                   const EdgeInsets.all(10),

//               decoration: BoxDecoration(

//                 color:
//                     Colors.red.withOpacity(
//                   0.1,
//                 ),

//                 borderRadius:
//                     BorderRadius.circular(
//                   14,
//                 ),
//               ),

//               child: const Icon(
//                 Icons.delete_outline,
//                 color: Colors.red,
//               ),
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

//           borderRadius:
//               BorderRadius.circular(12),
//         ),

//         child: Icon(
//           icon,
//           color: Colors.white,
//           size: 18,
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/core/helpers/appwrite_helper.dart';
import 'package:grocery_app/data/models/cart_model.dart';
import 'package:grocery_app/modules/product/widgets/app_network_image.dart';
import '../../../controllers/cart_controller.dart';

class CartItemTile extends StatelessWidget {
  final CartModel item;

  CartItemTile({super.key, required this.item});

  final CartController controller = Get.find<CartController>();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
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

          // ── IMAGE  ──────────────────────────────────────
          // ✅ Fixed: wrap in SizedBox so the image never
          //    grows beyond 80×80 inside the Row
          // CartItemTile — replace the SizedBox child:
SizedBox(
  width: 80,
  height: 80,
  child: AppNetworkImage(
    imageUrl: AppwriteHelper.getImageUrl(item.product.imageId),
    width: 80,
    height: 80,
    borderRadius: BorderRadius.circular(16),
  ),
),

          const SizedBox(width: 16),

          // ── INFO  ───────────────────────────────────────
          // ✅ Expanded absorbs all remaining width
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "Rs ${item.product.price}",
                  style: const TextStyle(
                    color: Colors.green,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisSize: MainAxisSize.min, // ✅ don't stretch the inner row
                  children: [
                    quantityButton(
                      icon: Icons.remove,
                      onTap: () =>
                          controller.decreaseQuantity(item.product.id),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Text(
                        item.quantity.toString(),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    quantityButton(
                      icon: Icons.add,
                      onTap: () =>
                          controller.increaseQuantity(item.product.id),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(width: 12),

          // ── DELETE  ─────────────────────────────────────
          GestureDetector(
            onTap: () => controller.removeItem(item.product.id),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.delete_outline, color: Colors.red),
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
          color: Colors.green,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: Colors.white, size: 18),
      ),
    );
  }
}