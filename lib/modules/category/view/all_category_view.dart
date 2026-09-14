




// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/controllers/product_controller.dart';
// import 'package:grocery_app/core/constants/app_colors.dart';
// import 'package:grocery_app/core/helpers/category_localization.dart';
// import 'package:grocery_app/core/theme/app_bar_extension.dart';
// import 'package:grocery_app/data/models/category_model.dart';
// import 'package:grocery_app/modules/home/widgets/local_categories.dart';
// import 'package:grocery_app/shared/widgets/app_text.dart';

// class AllCategoriesView extends StatelessWidget {
//   const AllCategoriesView({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final ctrl = Get.find<ProductController>();

//     return Scaffold(
//       backgroundColor: theme.scaffoldBackgroundColor,
//       appBar: AppBar(
//         backgroundColor: Colors.transparent,
//         forceMaterialTransparency: true,
//         elevation: 0,
//         systemOverlayStyle: context.statusBarStyle,
//         leading: GestureDetector(
//           onTap: () => Get.back(),
//           child: Container(
//             margin: const EdgeInsets.all(8),
//             decoration: BoxDecoration(
//               color: theme.cardColor,
//               shape: BoxShape.circle,
//             ),
//             child: Icon(
//               Icons.arrow_back_ios_new,
//               size: 18,
//               color: theme.colorScheme.onSurface,
//             ),
//           ),
//         ),
//         title: Row(
//           children: [
//             const Text('🗂️', style: TextStyle(fontSize: 20)),
//             const SizedBox(width: 8),
//             AppText(
//               'All Categories',
//               isTitle: true,
//               color: theme.colorScheme.onSurface,
//             ),
//           ],
//         ),
//         bottom: PreferredSize(
//           preferredSize: const Size.fromHeight(1),
//           child: Container(
//             height: 1,
//             color: Colors.grey.withOpacity(0.2),
//           ),
//         ),
//       ),
//       body: SingleChildScrollView(
//         physics: const BouncingScrollPhysics(),
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Categories grid
//             GridView.builder(
//               shrinkWrap: true,
//               physics: const NeverScrollableScrollPhysics(),
//               gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                 crossAxisCount: 2,
//                 childAspectRatio: 1.1,
//                 crossAxisSpacing: 14,
//                 mainAxisSpacing: 14,
//               ),
//               itemCount: LocalCategories.all.length,
//               itemBuilder: (_, i) {
//                 final cat = LocalCategories.all[i];
//                 // Count products in this category
//                 final count = ctrl.allProducts
//                     .where((p) => p.categoryId == cat.id)
//                     .length;
//                 return _CategoryGridCard(
//                   category: cat,
//                   productCount: count,
//                   onTap: () => Get.toNamed(
//                     '/category-items',
//                     arguments: cat,
//                   ),
//                 );
//               },
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class _CategoryGridCard extends StatelessWidget {
//   final CategoryModel category;
//   final int productCount;
//   final VoidCallback onTap;

//   const _CategoryGridCard({
//     required this.category,
//     required this.productCount,
//     required this.onTap,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);

//     return GestureDetector(
//       onTap: onTap,
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 200),
//         decoration: BoxDecoration(
//           color: theme.cardColor,
//           borderRadius: BorderRadius.circular(20),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.05),
//               blurRadius: 10,
//               offset: const Offset(0, 4),
//             ),
//           ],
//         ),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             // Emoji circle
//             Container(
//               width: 64,
//               height: 64,
//               decoration: BoxDecoration(
//                 color: category.bgColor,
//                 shape: BoxShape.circle,
//               ),
//               child: Center(
//                 child: Text(
//                   category.emoji,
//                   style: const TextStyle(fontSize: 30),
//                 ),
//               ),
//             ),
//             const SizedBox(height: 12),

//             // Name
//             AppText(
//               CategoryLocalization.getName(category.id),
//               isBody: true,
//               fontWeight: FontWeight.w800,
//               color: theme.colorScheme.onSurface,
//             ),
//             const SizedBox(height: 4),

//             // Product count badge
//             Container(
//               padding: const EdgeInsets.symmetric(
//                   horizontal: 10, vertical: 3),
//               decoration: BoxDecoration(
//                 color: category.bgColor,
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: AppText(
//                 '$productCount item${productCount != 1 ? 's' : ''}',
//                 isCaption: true,
//                 fontWeight: FontWeight.w600,
//                 color: category.textColor,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/language_controller.dart';
import 'package:grocery_app/controllers/product_controller.dart';
import 'package:grocery_app/core/constants/app_colors.dart';
import 'package:grocery_app/core/helpers/category_localization.dart';
import 'package:grocery_app/core/helpers/navigation_helper.dart';
import 'package:grocery_app/core/theme/app_bar_extension.dart';
import 'package:grocery_app/data/models/category_model.dart';
import 'package:grocery_app/modules/home/widgets/local_categories.dart';
import 'package:grocery_app/shared/widgets/app_text.dart';

class AllCategoriesView extends StatelessWidget {
  const AllCategoriesView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ctrl = Get.find<ProductController>();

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
            const Text('🗂️', style: TextStyle(fontSize: 20)),
            const SizedBox(width: 8),
            AppText(
              'all_categories'.tr,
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
      body: _buildBody(context, ctrl),
    );
  }

  Widget _buildBody(BuildContext context, ProductController ctrl) {
    final theme = Theme.of(context);
    final categories = LocalCategories.all;

    // If no categories, show empty state
    if (categories.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('📂', style: TextStyle(fontSize: 64)),
            const SizedBox(height: 16),
            AppText(
              'no_categories_title'.tr,
              isHeading: true,
              color: theme.colorScheme.onSurface,
            ),
            const SizedBox(height: 8),
            AppText(
              'no_categories_sub'.tr,
              isBody: true,
              color: Colors.grey,
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Category count
          Padding(
            padding: const EdgeInsets.only(bottom: 16, left: 4),
            child: AppText(
              'categories_available'.tr.replaceAll('{count}', '${categories.length}'),
              isCaption: true,
              color: Colors.grey.shade500,
              fontWeight: FontWeight.w500,
            ),
          ),
          // Categories grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.1,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
            ),
            itemCount: categories.length,
            itemBuilder: (_, i) {
              final cat = categories[i];
              // Count products in this category
              final count = ctrl.allProducts
                  .where((p) => p.categoryId == cat.id)
                  .length;
             return _CategoryGridCard(
  category: cat,
  productCount: count,
  onTap: () {
    final handled = NavigationHelper.handleCategoryTap(
      context: context,
      categoryId: cat.id,
    );

    if (handled) return;

    Get.toNamed(
      '/category-items',
      arguments: cat,
    );
  },
);
            },
          ),
        ],
      ),
    );
  }
}

class _CategoryGridCard extends StatelessWidget {
  final CategoryModel category;
  final int productCount;
  final VoidCallback onTap;

  const _CategoryGridCard({
    required this.category,
    required this.productCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isUrdu = Get.find<LanguageController>().isUrdu.value;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Emoji circle
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: category.bgColor,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  category.emoji,
                  style: const TextStyle(fontSize: 30),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Name - using CategoryLocalization which handles language
            AppText(
              CategoryLocalization.getName(category.id),
              isBody: true,
              fontWeight: FontWeight.w800,
              color: theme.colorScheme.onSurface,
            ),
            const SizedBox(height: 4),

            // Product count badge
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: category.bgColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: AppText(
                productCount == 1 ? 'item'.tr : 'items'.tr,
                isCaption: true,
                fontWeight: FontWeight.w600,
                color: category.textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}