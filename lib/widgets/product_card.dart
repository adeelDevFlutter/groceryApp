// import 'package:flutter/material.dart';
// import 'package:get/get.dart';

// import '../modules/product/views/product_view.dart';

// class ProductCard extends StatelessWidget {

//   final String title;
//   final String image;
//   final String price;

//   const ProductCard({
//     super.key,
//     required this.title,
//     required this.image,
//     required this.price,
//   });

//   @override
//   Widget build(BuildContext context) {

//     return GestureDetector(

//       onTap: () {

//         Get.to(() => const ProductView());
//       },

//       child: Container(

//         width: 190,

//         margin: const EdgeInsets.only(right: 18),

//         decoration: BoxDecoration(

//           color: Colors.white,

//           borderRadius:
//               BorderRadius.circular(28),

//           boxShadow: [

//             BoxShadow(
//               color:
//                   Colors.black.withOpacity(0.04),

//               blurRadius: 10,

//               offset: const Offset(0, 4),
//             ),
//           ],
//         ),

//         child: Column(

//           crossAxisAlignment:
//               CrossAxisAlignment.start,

//           children: [

//             Expanded(

//               child: Hero(

//                 tag: image,

//                 child: ClipRRect(

//                   borderRadius:
//                       const BorderRadius.vertical(
//                     top: Radius.circular(28),
//                   ),

//                   child: Image.network(

//                     image,

//                     width: double.infinity,

//                     fit: BoxFit.cover,
//                   ),
//                 ),
//               ),
//             ),

//             Padding(

//               padding: const EdgeInsets.all(16),

//               child: Column(

//                 crossAxisAlignment:
//                     CrossAxisAlignment.start,

//                 children: [

//                   Text(

//                     title,

//                     style: const TextStyle(
//                       fontSize: 18,
//                       fontWeight:
//                           FontWeight.bold,
//                     ),
//                   ),

//                   const SizedBox(height: 8),

//                   Row(

//                     mainAxisAlignment:
//                         MainAxisAlignment
//                             .spaceBetween,

//                     children: [

//                       Text(

//                         price,

//                         style: const TextStyle(
//                           fontSize: 20,
//                           color: Colors.green,
//                           fontWeight:
//                               FontWeight.bold,
//                         ),
//                       ),

//                       Container(

//                         padding:
//                             const EdgeInsets.all(8),

//                         decoration: BoxDecoration(

//                           color: Colors.green,

//                           borderRadius:
//                               BorderRadius.circular(
//                             12,
//                           ),
//                         ),

//                         child: const Icon(
//                           Icons.add,
//                           color: Colors.white,
//                         ),
//                       ),

//                     ],
//                   ),

//                 ],
//               ),
//             ),

//           ],
//         ),
//       ),
//     );
//   }
// }



// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/controllers/favourate_controller.dart';
// import 'package:grocery_app/controllers/language_controller.dart';
// import 'package:grocery_app/core/helpers/appwrite_helper.dart';
// import 'package:grocery_app/core/helpers/navigation_helper.dart';
// import 'package:grocery_app/core/services/connectivity_service.dart';
// import 'package:grocery_app/data/models/product_model.dart';
// import 'package:grocery_app/modules/product/widgets/app_network_image.dart';
// import 'package:grocery_app/modules/product/widgets/facourite_button.dart';


// import '../../modules/product/views/product_view.dart';

// class ProductCard extends StatelessWidget {

//   final ProductModel product;

//   const ProductCard({
//     super.key,
//     required this.product,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final isUrdu = Get.find<LanguageController>().isUrdu.value;
//     final favController = Get.find<FavouritesController>();

//     return GestureDetector(

//      onTap: () => NavigationHelper.openProduct(product),

//       child: Container(

//         width: 190,

//         margin:
//             const EdgeInsets.only(right: 18),

//         decoration: BoxDecoration(

//           color: Colors.white,

//           borderRadius:
//               BorderRadius.circular(28),

//           boxShadow: [

//             BoxShadow(
//               color:
//                   Colors.black.withOpacity(0.04),

//               blurRadius: 10,
//             ),
//           ],
//         ),

//         child: Column(

//           crossAxisAlignment:
//               CrossAxisAlignment.start,

//           children: [

//             Expanded(

//               child: // In ProductCard — keep tag as 'detail_${product.id}' to match the slider
// AppNetworkImage(
//   imageUrl: AppwriteHelper.getImageUrl(product.imageId),
//   height: double.infinity,
//   width: double.infinity,
//   borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
// ),

//             ),

//             Padding(

//               padding: const EdgeInsets.all(16),

//               child: Column(

//                 crossAxisAlignment:
//                     CrossAxisAlignment.start,

//                 children: [

//                   Text(

//                     product.displayName(isUrdu),

//                     maxLines: 1,

//                     overflow:
//                         TextOverflow.ellipsis,

//                     style: const TextStyle(
//                       fontSize: 18,
//                       fontWeight:
//                           FontWeight.bold,
//                     ),
//                   ),

//                   const SizedBox(height: 8),

//                   Row(

//                     mainAxisAlignment:
//                         MainAxisAlignment
//                             .spaceBetween,

//                     children: [

//                       Text(

//                         "Rs ${product.price}",

//                         style: const TextStyle(
//                           color: Colors.green,
//                           fontSize: 20,
//                           fontWeight:
//                               FontWeight.bold,
//                         ),
//                       ),

//                       Container(

//                         padding:
//                             const EdgeInsets.all(8),

//                         decoration: BoxDecoration(

//                           color: Colors.green,

//                           borderRadius:
//                               BorderRadius.circular(
//                             12,
//                           ),
//                         ),

//                         child: const Icon(
//                           Icons.add,
//                           color: Colors.white,
//                         ),
//                       ),

//                     ],
//                   ),

//                 ],
//               ),
//             ),

//           ],
//         ),
//       ),
//     );
//   }
// }


// // ─────────────────────────────────────────────
// //  VERTICAL PRODUCT CARD (for All Products grid)
// // ─────────────────────────────────────────────


// class VerticalProductCard extends StatelessWidget {
//   late final ProductModel product;

//    VerticalProductCard({required this.product});

//   @override
//   Widget build(BuildContext context) {
//     final isUrdu = Get.find<LanguageController>().isUrdu.value;
//     return GestureDetector(
//      onTap: () => NavigationHelper.openProduct(product),
//       child: Container(
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(24),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.05),
//               blurRadius: 14,
//               offset: const Offset(0, 4),
//             )
//           ],
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Product Image
//             Expanded(
//               flex: 5,
//               child: Stack(
//                 children: [
//                   AppNetworkImage(
//                     imageUrl: AppwriteHelper.getImageUrl(product.imageId),
//                     width: double.infinity,
//                     borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
//                   ),
//                   // Favourite button
//                   Positioned(
//   top: 8,
//   right: 8,
//   child: FavouriteButton(
//     product: product,
//     size: 32,
//     iconSize: 16,
//     favColor: const Color(0xFFEF5350),
//     unfavColor: const Color(0xFFEF5350), // your original always used this red, even unfavourited
//   ),
// ),
//                   // Discount tag
//                   // Positioned(
//                   //   top: 8,
//                   //   left: 8,
//                   //   child: Container(
//                   //     padding: const EdgeInsets.symmetric(
//                   //         horizontal: 8, vertical: 3),
//                   //     decoration: BoxDecoration(
//                   //       color: const Color(0xFF4CAF50),
//                   //       borderRadius: BorderRadius.circular(8),
//                   //     ),
//                   //     child: const Text(
//                   //       '10% OFF',
//                   //       style: TextStyle(
//                   //         color: Colors.white,
//                   //         fontSize: 9,
//                   //         fontWeight: FontWeight.w800,
//                   //       ),
//                   //     ),
//                   //   ),
//                   // ),
//                 ],
//               ),
//             ),

//             // Info
//             Expanded(
//               flex: 4,
//               child: Padding(
//                 padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Text(
//                       product.displayName(isUrdu),
//                       maxLines: 2,
//                       overflow: TextOverflow.ellipsis,
//                       style: const TextStyle(
//                         fontSize: 13,
//                         fontWeight: FontWeight.w700,
//                         color: Color(0xFF1A1A2E),
//                         height: 1.3,
//                       ),
//                     ),
//                     const SizedBox(height: 4),
//                     // Stars row
//                     Row(
//                       children: List.generate(
//                         5,
//                         (i) => Icon(
//                           i < 4 ? Icons.star : Icons.star_border,
//                           color: const Color(0xFFFFC107),
//                           size: 11,
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 6),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Text(
//                           'Rs ${product.price}',
//                           style: const TextStyle(
//                             color: Color(0xFF2E7D32),
//                             fontSize: 16,
//                             fontWeight: FontWeight.w900,
//                           ),
//                         ),
//                         Container(
//                           width: 30,
//                           height: 30,
//                           decoration: BoxDecoration(
//                             color: const Color(0xFF4CAF50),
//                             borderRadius: BorderRadius.circular(10),
//                           ),
//                           child: const Icon(Icons.add,
//                               color: Colors.white, size: 18),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

// }







import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/favourate_controller.dart';
import 'package:grocery_app/controllers/language_controller.dart';
import 'package:grocery_app/core/constants/app_colors.dart';
import 'package:grocery_app/core/helpers/appwrite_helper.dart';
import 'package:grocery_app/core/helpers/navigation_helper.dart';
import 'package:grocery_app/core/services/connectivity_service.dart';
import 'package:grocery_app/core/services/cylinder_order_sheet.dart';
import 'package:grocery_app/core/services/photocopy_order_sheet.dart';
import 'package:grocery_app/core/theme/app_colors.dart';
import 'package:grocery_app/data/models/product_model.dart';
import 'package:grocery_app/modules/product/widgets/app_network_image.dart';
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
  // NavigationHelper.openProduct(product);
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
              child: AppNetworkImage(
                imageUrl: AppwriteHelper.getImageUrl(product.imageId),
                height: double.infinity,
                width: double.infinity,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    product.displayName(isUrdu),
                    isTitle: true,
                    color: theme.colorScheme.onSurface,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: AppText(
                          "Rs ${product.price.toStringAsFixed(0)}",
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.add,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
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
  // NavigationHelper.openProduct(product);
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
                  // Favourite button
                  Positioned(
                    top: 8,
                    right: 8,
                    child: FavouriteButton(
                      product: product,
                      size: 32,
                      iconSize: 16,
                      favColor: const Color(0xFFEF5350),
                      unfavColor: const Color(0xFFEF5350),
                    ),
                  ),
                ],
              ),
            ),

            // Info
            Expanded(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    AppText(
                      product.displayName(isUrdu),
                      isBody: true,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurface,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      height: 1.3,
                    ),
                    const SizedBox(height: 4),
                    // Stars row
                    Row(
                      children: List.generate(
                        5,
                        (i) => Icon(
                          i < 4 ? Icons.star : Icons.star_border,
                          color: const Color(0xFFFFC107),
                          size: 11,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    // Price and Add button row - Fixed overflow
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: AppText(
                            'Rs ${product.price.toStringAsFixed(0)}',
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.add,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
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