// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/controllers/product_controller.dart';
// import 'package:grocery_app/widgets/product_card.dart';

// class FeaturedProductsView extends StatelessWidget {
//   const FeaturedProductsView({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final ctrl     = Get.find<ProductController>();
//     final featured = ctrl.allProducts.where((p) => p.isFeatured).toList();

//     return Scaffold(
//       backgroundColor: const Color(0xFFF2F5F0),
//       appBar: AppBar(
//           backgroundColor: Colors.transparent,
//         forceMaterialTransparency: true,
//         elevation: 0,
//         systemOverlayStyle: const SystemUiOverlayStyle(
//           statusBarColor: Colors.transparent,
//           statusBarIconBrightness: Brightness.dark,),
//         leading: GestureDetector(
//           onTap: () => Get.back(),
//           child: Container(
//             margin: const EdgeInsets.all(8),
//             decoration: const BoxDecoration(
//               color: Colors.white,
//               shape: BoxShape.circle,
//             ),
//             child: const Icon(Icons.arrow_back_ios_new,
//                 size: 18, color: Color(0xFF1A1A2E)),
//           ),
//         ),
//         title: const Row(
//           children: [
//             Text('⭐', style: TextStyle(fontSize: 20)),
//             SizedBox(width: 8),
//             Text(
//               'Popular Products',
//               style: TextStyle(
//                 color: Color(0xFF1A1A2E),
//                 fontWeight: FontWeight.w800,
//                 fontSize: 18,
//               ),
//             ),
//           ],
//         ),
//         bottom: PreferredSize(
//           preferredSize: const Size.fromHeight(1),
//           child: Container(height: 1, color: Colors.grey[100]),
//         ),
//       ),
//       body: featured.isEmpty
//           ? _buildEmpty()
//           : Column(
//               children: [
//                 // Count bar
//                 // Container(
//                 //   color: Colors.white,
//                 //   padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
//                 //   child: Row(
//                 //     children: [
//                 //       Container(
//                 //         padding: const EdgeInsets.symmetric(
//                 //             horizontal: 10, vertical: 4),
//                 //         decoration: BoxDecoration(
//                 //           color: const Color(0xFFFFF3E0),
//                 //           borderRadius: BorderRadius.circular(20),
//                 //         ),
//                 //         child: const Text('⚡ Best Deals',
//                 //             style: TextStyle(
//                 //                 fontSize: 11,
//                 //                 fontWeight: FontWeight.w700,
//                 //                 color: Color(0xFFE65100))),
//                 //       ),
//                 //       const SizedBox(width: 10),
//                 //       Text(
//                 //         '${featured.length} featured item${featured.length != 1 ? 's' : ''}',
//                 //         style: TextStyle(
//                 //             fontSize: 13,
//                 //             color: Colors.grey[600],
//                 //             fontWeight: FontWeight.w500),
//                 //       ),
//                 //     ],
//                 //   ),
//                 // ),
//                 // Grid
//                 Expanded(
//                   child: GridView.builder(
//                     padding: const EdgeInsets.all(16),
//                     physics: const BouncingScrollPhysics(),
//                     gridDelegate:
//                         const SliverGridDelegateWithFixedCrossAxisCount(
//                       crossAxisCount: 2,
//                       childAspectRatio: 0.75,
//                       crossAxisSpacing: 14,
//                       mainAxisSpacing: 14,
//                     ),
//                     itemCount: featured.length,
//                     itemBuilder: (_, i) =>
//                         VerticalProductCard(product: featured[i]),
//                   ),
//                 ),
//               ],
//             ),
//     );
//   }

//   Widget _buildEmpty() {
//     return const Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Text('⭐', style: TextStyle(fontSize: 64)),
//           SizedBox(height: 16),
//           Text('No featured products yet',
//               style: TextStyle(fontSize: 16, color: Colors.grey)),
//           SizedBox(height: 8),
//           Text('Check back soon for deals!',
//               style: TextStyle(fontSize: 13, color: Colors.grey)),
//         ],
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/product_controller.dart';
import 'package:grocery_app/core/constants/app_colors.dart';
import 'package:grocery_app/core/theme/app_bar_extension.dart';
import 'package:grocery_app/core/theme/app_colors.dart';
import 'package:grocery_app/shared/widgets/app_text.dart';
import 'package:grocery_app/widgets/product_card.dart';

class FeaturedProductsView extends StatelessWidget {
  const FeaturedProductsView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ctrl = Get.find<ProductController>();
    
    // 🔥 FIX: Use allFeaturedProducts instead of filtering allProducts
    final featured = ctrl.allFeaturedProducts.isNotEmpty 
        ? ctrl.allFeaturedProducts 
        : ctrl.allProducts.where((p) => p.isFeatured).toList();

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        forceMaterialTransparency: true,
        elevation: 0,
        systemOverlayStyle: context.statusBarStyle,
        leading: GestureDetector(
          onTap: () => Get.back(),
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: theme.cardColor,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.arrow_back_ios_new,
              size: 18,
              color: theme.colorScheme.onSurface,
            ),
          ),
        ),
        title: Row(
          children: [
            const Text('⭐', style: TextStyle(fontSize: 20)),
            const SizedBox(width: 8),
            AppText(
              'popular_products'.tr,
              isTitle: true,
              color: theme.colorScheme.onSurface,
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: Colors.grey.withValues(alpha: 0.2),
          ),
        ),
      ),
      body: featured.isEmpty
          ? _buildEmpty(context)
          : Column(
              children: [
                // Count bar with badge
                Container(
                  color: theme.cardColor,
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.warning.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: AppText(
                          'featured_badge'.tr,
                          isCaption: true,
                          fontWeight: FontWeight.w700,
                          color: AppColors.warning,
                        ),
                      ),
                      const SizedBox(width: 10),
                      AppText(
                        featured.length == 1 
                            ? '${featured.length} ${'featured_item'.tr}'
                            : '${featured.length} ${'featured_items'.tr}',
                        isCaption: true,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                    ],
                  ),
                ),
                // Grid
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.all(16),
                    physics: const BouncingScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.75,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                    ),
                    itemCount: featured.length,
                    itemBuilder: (_, i) =>
                        VerticalProductCard(product: featured[i]),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('⭐', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          AppText(
            'no_featured_products'.tr,
            isBody: true,
            color: Colors.grey,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          AppText(
            'no_featured_sub'.tr,
            isCaption: true,
            color: Colors.grey,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}