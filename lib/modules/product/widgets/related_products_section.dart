// // lib/modules/product/widgets/related_products_section.dart
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/controllers/cart_controller.dart';
// import 'package:grocery_app/controllers/product_controller.dart';
// import 'package:grocery_app/core/helpers/appwrite_helper.dart';
// import 'package:grocery_app/core/routes/app_routes.dart';
// import 'package:grocery_app/data/models/product_model.dart';
// import 'package:grocery_app/modules/product/views/product_view.dart';
// import 'package:grocery_app/modules/product/widgets/app_network_image.dart';

// class RelatedProductsSection extends StatelessWidget {
//   final ProductModel currentProduct;

//   const RelatedProductsSection({
//     super.key,
//     required this.currentProduct,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final ctrl = Get.find<ProductController>();

//     final related = ctrl.allProducts
//         .where((p) =>
//             p.id != currentProduct.id &&
//             p.categoryId == currentProduct.categoryId)
//         .toList()
//       ..sort((a, b) {
//         if (a.isFeatured && !b.isFeatured) return -1;
//         if (!a.isFeatured && b.isFeatured) return 1;
//         return 0;
//       });

//     final toShow = related.take(6).toList();
//     if (toShow.isEmpty) return const SizedBox.shrink();

//     return Padding(
//       padding: const EdgeInsets.fromLTRB(20, 0, 0, 8),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Padding(
//             padding: const EdgeInsets.only(right: 20),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 const Text('Related Products',
//                     style: TextStyle(
//                         fontSize: 18,
//                         fontWeight: FontWeight.w800,
//                         color: Color(0xFF1A1A2E))),
//                 Text('${toShow.length} items',
//                     style: TextStyle(
//                         fontSize: 13,
//                         color: Colors.grey[500],
//                         fontWeight: FontWeight.w500)),
//               ],
//             ),
//           ),
//           const SizedBox(height: 14),
//           SizedBox(
//             height: 200,
//             child: ListView.builder(
//               scrollDirection: Axis.horizontal,
//               physics: const BouncingScrollPhysics(),
//               itemCount: toShow.length,
//               itemBuilder: (_, i) => _RelatedCard(
//                 product: toShow[i],
//                 isLast:  i == toShow.length - 1,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _RelatedCard extends StatelessWidget {
//   final ProductModel product;
//   final bool         isLast;

//   const _RelatedCard({required this.product, required this.isLast});

//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//      onTap: () => Get.offAndToNamed(
//   AppRoutes.productView,        // use your exact route name
//   arguments: {'product': product},
// ),
        
      
//       child: Container(
//         width: 140,
//         margin: EdgeInsets.only(right: isLast ? 20 : 14),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(18),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.06),
//               blurRadius: 10,
//               offset: const Offset(0, 4),
//             ),
//           ],
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Stack(
//               children: [
//                 ClipRRect(
//                   borderRadius: const BorderRadius.vertical(
//                       top: Radius.circular(18)),
//                   child: SizedBox(
//                     height: 110,
//                     width: double.infinity,
//                     child: product.imageId.isNotEmpty
//                         ? AppNetworkImage(
//                             imageUrl: AppwriteHelper
//                                 .getImageUrl(product.imageId),
//                             width:  double.infinity,
//                             height: 110,
//                           )
//                         : Container(
//                             color: const Color(0xFFE8F5E9),
//                             child: const Center(
//                               child: Text('🛒',
//                                   style: TextStyle(fontSize: 36)),
//                             ),
//                           ),
//                   ),
//                 ),
//                 if (product.stock <= 0)
//                   ClipRRect(
//                     borderRadius: const BorderRadius.vertical(
//                         top: Radius.circular(18)),
//                     child: Container(
//                       height: 110,
//                       width: double.infinity,
//                       color: Colors.black.withOpacity(0.45),
//                       child: const Center(
//                         child: Text('Out of\nStock',
//                             textAlign: TextAlign.center,
//                             style: TextStyle(
//                                 color: Colors.white,
//                                 fontSize: 11,
//                                 fontWeight: FontWeight.w700)),
//                       ),
//                     ),
//                   ),
//                 if (product.isFeatured)
//                   Positioned(
//                     top: 7, left: 7,
//                     child: Container(
//                       padding: const EdgeInsets.symmetric(
//                           horizontal: 7, vertical: 3),
//                       decoration: BoxDecoration(
//                         color: const Color(0xFFFF7043),
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                       child: const Text('⚡ Deal',
//                           style: TextStyle(
//                               color: Colors.white,
//                               fontSize: 9,
//                               fontWeight: FontWeight.w800)),
//                     ),
//                   ),
//               ],
//             ),
//             Expanded(
//               child: Padding(
//                 padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Text(product.name,
//                         maxLines: 2,
//                         overflow: TextOverflow.ellipsis,
//                         style: const TextStyle(
//                             fontSize: 12,
//                             fontWeight: FontWeight.w700,
//                             color: Color(0xFF1A1A2E),
//                             height: 1.3)),
//                     Row(
//                       mainAxisAlignment:
//                           MainAxisAlignment.spaceBetween,
//                       children: [
//                         Text(
//                           'Rs ${product.price.toStringAsFixed(0)}',
//                           style: const TextStyle(
//                               fontSize: 13,
//                               fontWeight: FontWeight.w800,
//                               color: Color(0xFF4CAF50)),
//                         ),
//                         GestureDetector(
//                           onTap: () =>
//                               Get.find<CartController>().addToCart(
//                                 product:  product,
//                                 quantity: 1,
//                               ),
//                           child: Container(
//                             width: 26,
//                             height: 26,
//                             decoration: BoxDecoration(
//                               color: product.stock <= 0
//                                   ? Colors.grey[300]
//                                   : const Color(0xFF4CAF50),
//                               borderRadius:
//                                   BorderRadius.circular(8),
//                             ),
//                             child: Icon(
//                               product.stock <= 0
//                                   ? Icons.block_rounded
//                                   : Icons.add,
//                               color: Colors.white,
//                               size: 16,
//                             ),
//                           ),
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
import 'package:grocery_app/controllers/cart_controller.dart';
import 'package:grocery_app/controllers/language_controller.dart';
import 'package:grocery_app/controllers/product_controller.dart';
import 'package:grocery_app/core/constants/app_colors.dart';
import 'package:grocery_app/core/helpers/appwrite_helper.dart';
import 'package:grocery_app/core/routes/app_routes.dart';
import 'package:grocery_app/core/theme/app_colors.dart';
import 'package:grocery_app/data/models/product_model.dart';
import 'package:grocery_app/modules/product/widgets/app_network_image.dart';
import 'package:grocery_app/shared/widgets/app_text.dart';

class RelatedProductsSection extends StatelessWidget {
  final ProductModel currentProduct;

  const RelatedProductsSection({
    super.key,
    required this.currentProduct,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ctrl = Get.find<ProductController>();

    final related = ctrl.allProducts
        .where((p) =>
            p.id != currentProduct.id &&
            p.categoryId == currentProduct.categoryId)
        .toList()
      ..sort((a, b) {
        if (a.isFeatured && !b.isFeatured) return -1;
        if (!a.isFeatured && b.isFeatured) return 1;
        return 0;
      });

    final toShow = related.take(6).toList();
    if (toShow.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 0, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                AppText(
                  'related_products'.tr,
                  isTitle: true,
                  color: theme.colorScheme.onSurface,
                ),
                AppText(
                  '${toShow.length} ${'items'.tr}',
                  isCaption: true,
                  color: Colors.grey.shade500,
                  fontWeight: FontWeight.w500,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 200,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: toShow.length,
              padding: EdgeInsets.only(right: toShow.length > 0 ? 0 : 0),
              itemBuilder: (_, i) => _RelatedCard(
                product: toShow[i],
                isLast: i == toShow.length - 1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RelatedCard extends StatelessWidget {
  final ProductModel product;
  final bool isLast;

  const _RelatedCard({required this.product, required this.isLast});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isUrdu = Get.find<LanguageController>().isUrdu.value;

    return GestureDetector(
      onTap: () => Get.offAndToNamed(
        AppRoutes.productView,
        arguments: {'product': product},
      ),
      child: Container(
        width: 140,
        margin: EdgeInsets.only(right: isLast ? 20 : 14),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(18)),
                  child: SizedBox(
                    height: 110,
                    width: double.infinity,
                    child: product.imageId.isNotEmpty
                        ? AppNetworkImage(
                            imageUrl: AppwriteHelper
                                .getImageUrl(product.imageId),
                            width: double.infinity,
                            height: 110,
                          )
                        : Container(
                            color: AppColors.primary.withOpacity(0.1),
                            child: const Center(
                              child: Text('🛒',
                                  style: TextStyle(fontSize: 36)),
                            ),
                          ),
                  ),
                ),
                if (product.stock <= 0)
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(18)),
                    child: Container(
                      height: 110,
                      width: double.infinity,
                      color: Colors.black.withOpacity(0.45),
                      child: Center(
                        child: AppText(
                          'out_of_stock'.tr,
                          textAlign: TextAlign.center,
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                if (product.isFeatured)
                  Positioned(
                    top: 7,
                    left: 7,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.warning,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: AppText(
                        'deal'.tr,
                        isCaption: true,
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
              ],
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    AppText(
                      product.displayName(isUrdu),
                      isCaption: true,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurface,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      height: 1.3,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        AppText(
                          'Rs ${product.price.toStringAsFixed(0)}',
                          isBody: true,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                        GestureDetector(
                          onTap: () {
                            if (product.stock <= 0) {
                              Get.snackbar(
                                'out_of_stock'.tr,
                                '${product.displayName(isUrdu)} ${'not_available'.tr}',
                                snackPosition: SnackPosition.TOP,
                                backgroundColor: AppColors.error,
                                colorText: Colors.white,
                                margin: const EdgeInsets.all(16),
                                borderRadius: 12,
                                duration: const Duration(seconds: 2),
                              );
                              return;
                            }
                            Get.find<CartController>().addToCart(
                              product: product,
                              quantity: 1,
                            );
                            Get.snackbar(
                              '✅ ${'added'.tr}!',
                              '${product.displayName(isUrdu)} ${'added_to_cart'.tr}',
                              snackPosition: SnackPosition.TOP,
                              backgroundColor: AppColors.primary,
                              colorText: Colors.white,
                              margin: const EdgeInsets.all(16),
                              borderRadius: 12,
                              duration: const Duration(seconds: 2),
                            );
                          },
                          child: Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              color: product.stock <= 0
                                  ? Colors.grey.shade300
                                  : AppColors.primary,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              product.stock <= 0
                                  ? Icons.block_rounded
                                  : Icons.add,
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
            ),
          ],
        ),
      ),
    );
  }
}