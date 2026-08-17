// // lib/modules/category/views/category_items_view.dart

// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/controllers/product_controller.dart';
// import 'package:grocery_app/data/models/category_model.dart';
// import 'package:grocery_app/widgets/product_card.dart';

// class CategoryItemsView extends StatelessWidget {
//   const CategoryItemsView({super.key});

//   @override
//   Widget build(BuildContext context) {
//     // Receive the category passed via Get.toNamed arguments
//     final CategoryModel category = Get.arguments as CategoryModel;
//     final ctrl = Get.find<ProductController>();

//     // Filter once — read from allProducts so home is never affected
//     final products = ctrl.allProducts
//         .where((p) => p.categoryId == category.id)
//         .toList();

//     return Scaffold(
//       backgroundColor: const Color(0xFFF2F5F0),
//       appBar: AppBar(
//         backgroundColor: Colors.white,
//         elevation: 0,
//         leading: GestureDetector(
//           onTap: () => Get.back(),
//           child: Container(
//             margin: const EdgeInsets.all(8),
//             decoration: BoxDecoration(
//               color: const Color(0xFFF2F5F0),
//               shape: BoxShape.circle,
//             ),
//             child: const Icon(Icons.arrow_back_ios_new,
//                 size: 18, color: Color(0xFF1A1A2E)),
//           ),
//         ),
//         title: Row(
//           children: [
//             Text(category.emoji, style: const TextStyle(fontSize: 22)),
//             const SizedBox(width: 8),
//             Text(
//               category.name,
//               style: const TextStyle(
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
//       body: products.isEmpty
//           ? Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Text(category.emoji,
//                       style: const TextStyle(fontSize: 64)),
//                   const SizedBox(height: 16),
//                   Text(
//                     'No products in ${category.name} yet',
//                     style: const TextStyle(
//                         fontSize: 16, color: Colors.grey),
//                   ),
//                   const SizedBox(height: 20),
//                   GestureDetector(
//                     onTap: () => Get.back(),
//                     child: Container(
//                       padding: const EdgeInsets.symmetric(
//                           horizontal: 24, vertical: 12),
//                       decoration: BoxDecoration(
//                         color: const Color(0xFF4CAF50),
//                         borderRadius: BorderRadius.circular(20),
//                       ),
//                       child: const Text(
//                         'Go Back',
//                         style: TextStyle(
//                             color: Colors.white,
//                             fontWeight: FontWeight.w700),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             )
//           : Column(
//               children: [
//                 // Item count header
//                 Padding(
//                   padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
//                   child: Row(
//                     children: [
//                       Text(
//                         '${products.length} items',
//                         style: TextStyle(
//                           fontSize: 13,
//                           color: Colors.grey[600],
//                           fontWeight: FontWeight.w500,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 // Products grid
//                 Expanded(
//                   child: GridView.builder(
//                     padding: const EdgeInsets.symmetric(horizontal: 20),
//                     physics: const BouncingScrollPhysics(),
//                     gridDelegate:
//                         const SliverGridDelegateWithFixedCrossAxisCount(
//                       crossAxisCount: 2,
//                       childAspectRatio: 0.75,
//                       crossAxisSpacing: 14,
//                       mainAxisSpacing: 14,
//                     ),
//                     itemCount: products.length,
//                     itemBuilder: (_, i) =>
//                         VerticalProductCard(product: products[i]),
//                   ),
//                 ),
//               ],
//             ),
//     );
//   }
// }




// lib/modules/category/views/category_items_view.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/product_controller.dart';
import 'package:grocery_app/core/constants/app_colors.dart';
import 'package:grocery_app/core/helpers/category_localization.dart';
import 'package:grocery_app/core/theme/app_bar_extension.dart';
import 'package:grocery_app/core/theme/app_colors.dart';
import 'package:grocery_app/data/models/category_model.dart';
import 'package:grocery_app/shared/widgets/app_text.dart';
import 'package:grocery_app/widgets/product_card.dart';

class CategoryItemsView extends StatelessWidget {
  const CategoryItemsView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    // Receive the category passed via Get.toNamed arguments
    final CategoryModel category = Get.arguments as CategoryModel;
    final ctrl = Get.find<ProductController>();

    // Filter once — read from allProducts so home is never affected
    final products = ctrl.allProducts
        .where((p) => p.categoryId == category.id)
        .toList();

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.cardColor,
        elevation: 0,
        systemOverlayStyle: context.statusBarStyle,
        leading: GestureDetector(
          onTap: () => Get.back(),
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: theme.scaffoldBackgroundColor,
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
            Text(category.emoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(width: 8),
            AppText(
              CategoryLocalization.getName(category.id),
              isTitle: true,
              color: theme.colorScheme.onSurface,
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: Colors.grey.withOpacity(0.2),
          ),
        ),
      ),
      body: products.isEmpty
          ? _buildEmptyState(context, category)
          : Column(
              children: [
                // Item count header
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                  child: Row(
                    children: [
                      AppText(
                        '${products.length} items',
                        isCaption: true,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                    ],
                  ),
                ),
                // Products grid
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    physics: const BouncingScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.75,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                    ),
                    itemCount: products.length,
                    itemBuilder: (_, i) =>
                        VerticalProductCard(product: products[i]),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildEmptyState(BuildContext context, CategoryModel category) {
    final theme = Theme.of(context);
    
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            category.emoji,
            style: const TextStyle(fontSize: 64),
          ),
          const SizedBox(height: 16),
          AppText(
            'No products in ${CategoryLocalization.getName(category.id)} yet',
            isBody: true,
            color: Colors.grey,
          ),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: () => Get.back(),
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: AppText(
                'Go Back',
                isButton: true,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}