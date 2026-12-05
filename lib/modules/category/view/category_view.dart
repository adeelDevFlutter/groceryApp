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

// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/controllers/product_controller.dart';
// import 'package:grocery_app/core/constants/app_colors.dart';
// import 'package:grocery_app/core/helpers/category_localization.dart';
// import 'package:grocery_app/core/theme/app_bar_extension.dart';
// import 'package:grocery_app/core/theme/app_colors.dart';
// import 'package:grocery_app/data/models/category_model.dart';
// import 'package:grocery_app/shared/widgets/app_text.dart';
// import 'package:grocery_app/widgets/product_card.dart';

// class CategoryItemsView extends StatelessWidget {
//   const CategoryItemsView({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
    
//     // Receive the category passed via Get.toNamed arguments
//     final CategoryModel category = Get.arguments as CategoryModel;
//     final ctrl = Get.find<ProductController>();

//     // Filter once — read from allProducts so home is never affected
//     final products = ctrl.allProducts
//         .where((p) => p.categoryId == category.id)
//         .toList();

//     return Scaffold(
//       backgroundColor: theme.scaffoldBackgroundColor,
//       appBar: AppBar(
//         backgroundColor: theme.cardColor,
//         elevation: 0,
//         systemOverlayStyle: context.statusBarStyle,
//         leading: GestureDetector(
//           onTap: () => Get.back(),
//           child: Container(
//             margin: const EdgeInsets.all(8),
//             decoration: BoxDecoration(
//               color: theme.scaffoldBackgroundColor,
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
//             Text(category.emoji, style: const TextStyle(fontSize: 22)),
//             const SizedBox(width: 8),
//             AppText(
//               CategoryLocalization.getName(category.id),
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
//       body: products.isEmpty
//           ? _buildEmptyState(context, category)
//           : Column(
//               children: [
//                 // Item count header
//                 Padding(
//                   padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
//                   child: Row(
//                     children: [
//                       AppText(
//                         '${products.length} items',
//                         isCaption: true,
//                         color: Colors.grey.shade600,
//                         fontWeight: FontWeight.w500,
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

//   Widget _buildEmptyState(BuildContext context, CategoryModel category) {
//     final theme = Theme.of(context);
    
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Text(
//             category.emoji,
//             style: const TextStyle(fontSize: 64),
//           ),
//           const SizedBox(height: 16),
//           AppText(
//             'No products in ${CategoryLocalization.getName(category.id)} yet',
//             isBody: true,
//             color: Colors.grey,
//           ),
//           const SizedBox(height: 20),
//           GestureDetector(
//             onTap: () => Get.back(),
//             child: Container(
//               padding: const EdgeInsets.symmetric(
//                   horizontal: 24, vertical: 12),
//               decoration: BoxDecoration(
//                 color: AppColors.primary,
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: AppText(
//                 'Go Back',
//                 isButton: true,
//                 color: Colors.white,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }





// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/controllers/product_controller.dart';
// import 'package:grocery_app/core/constants/app_colors.dart';
// import 'package:grocery_app/core/helpers/category_localization.dart';
// import 'package:grocery_app/core/theme/app_bar_extension.dart';
// import 'package:grocery_app/core/theme/app_colors.dart';
// import 'package:grocery_app/data/models/category_model.dart';
// import 'package:grocery_app/data/models/product_model.dart';
// import 'package:grocery_app/data/reposetories/product_repository.dart';
// import 'package:grocery_app/shared/widgets/app_text.dart';
// import 'package:grocery_app/widgets/product_card.dart';

// class CategoryItemsView extends StatefulWidget {
//   const CategoryItemsView({super.key});

//   @override
//   State<CategoryItemsView> createState() => _CategoryItemsViewState();
// }

// class _CategoryItemsViewState extends State<CategoryItemsView> {
//   final ProductController ctrl = Get.find<ProductController>();
  
//   CategoryModel? category;
//   List<ProductModel> _products = [];
//   bool _isLoading = true;
//   bool _isLoadingMore = false;
//   bool _hasMore = true;
//   bool _isOffline = false;
//   int _offset = 0;
//   static const int _pageSize = 10;

//   @override
//   void initState() {
//     super.initState();
//     category = Get.arguments as CategoryModel;
//     _loadProducts();
//   }

//   Future<void> _loadProducts() async {
//     if (category == null) return;
    
//     setState(() {
//       _isLoading = true;
//       _isOffline = false;
//       _products = [];
//       _offset = 0;
//       _hasMore = true;
//     });

//     try {
//       // Use the new controller method
//       final products = await ctrl.fetchCategoryProducts(category!.id, offset: 0);
      
//       setState(() {
//         _products = products;
//         _isLoading = false;
//         _hasMore = products.length >= _pageSize;
//         _offset = products.length;
//         _isOffline = products.isEmpty && !ctrl.isOnline;
//       });
      
//       print('✅ Category view: ${_products.length} products loaded for ${category!.id}');
//     } catch (e) {
//       print('❌ Error loading category products: $e');
//       setState(() {
//         _isLoading = false;
//         _isOffline = true;
//       });
//     }
//   }

//   Future<void> _loadMore() async {
//     if (_isLoadingMore || !_hasMore || !ctrl.isOnline) return;
    
//     setState(() => _isLoadingMore = true);
    
//     try {
//       // Use the new controller method with offset
//       final newProducts = await ctrl.fetchCategoryProducts(category!.id, offset: _offset);
      
//       if (newProducts.isEmpty) {
//         setState(() => _hasMore = false);
//       } else {
//         setState(() {
//           _products.addAll(newProducts);
//           _offset += newProducts.length;
//           _hasMore = newProducts.length >= _pageSize;
//         });
//       }
//     } catch (e) {
//       print('❌ Load more error: $e');
//     } finally {
//       setState(() => _isLoadingMore = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
    
//     return Scaffold(
//       backgroundColor: theme.scaffoldBackgroundColor,
//       appBar: AppBar(
//         backgroundColor: theme.cardColor,
//         elevation: 0,
//         systemOverlayStyle: context.statusBarStyle,
//         leading: GestureDetector(
//           onTap: () => Get.back(),
//           child: Container(
//             margin: const EdgeInsets.all(8),
//             decoration: BoxDecoration(
//               color: theme.scaffoldBackgroundColor,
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
//             Text(category?.emoji ?? '📦', style: const TextStyle(fontSize: 22)),
//             const SizedBox(width: 8),
//             AppText(
//               category != null ? CategoryLocalization.getName(category!.id) : 'Category',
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
//       body: _buildBody(),
//     );
//   }

//   Widget _buildBody() {
//     if (_isLoading) {
//       return const Center(child: CircularProgressIndicator());
//     }

//     if (_isOffline && _products.isEmpty) {
//       return _buildEmptyState(
//         context,
//         'No internet connection',
//         'Please connect to the internet to see products',
//       );
//     }

//     if (_products.isEmpty) {
//       return _buildEmptyState(
//         context,
//         'No products available',
//         'Products will appear here when added',
//       );
//     }

//     return RefreshIndicator(
//       onRefresh: _loadProducts,
//       child: Column(
//         children: [
//           Padding(
//             padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
//             child: Row(
//               children: [
//                 AppText(
//                   '${_products.length} items',
//                   isCaption: true,
//                   color: Colors.grey.shade600,
//                   fontWeight: FontWeight.w500,
//                 ),
//                 if (_isOffline) ...[
//                   const Spacer(),
//                   Container(
//                     padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                     decoration: BoxDecoration(
//                       color: Colors.orange.shade100,
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: AppText(
//                       'Offline',
//                       isCaption: true,
//                       color: Colors.orange.shade800,
//                       fontSize: 10,
//                     ),
//                   ),
//                 ],
//               ],
//             ),
//           ),
//           Expanded(
//             child: NotificationListener<ScrollNotification>(
//               onNotification: (ScrollNotification scrollInfo) {
//                 // Load more when user scrolls near bottom
//                 if (!_isLoadingMore && _hasMore && ctrl.isOnline) {
//                   final threshold = scrollInfo.metrics.extentTotal * 0.8;
//                   final position = scrollInfo.metrics.pixels;
                  
//                   if (position >= threshold) {
//                     _loadMore();
//                   }
//                 }
//                 return false;
//               },
//               child: GridView.builder(
//                 padding: const EdgeInsets.symmetric(horizontal: 20),
//                 physics: const BouncingScrollPhysics(),
//                 gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                   crossAxisCount: 2,
//                   childAspectRatio: 0.75,
//                   crossAxisSpacing: 14,
//                   mainAxisSpacing: 14,
//                 ),
//                 itemCount: _products.length + (_hasMore && ctrl.isOnline ? 1 : 0),
//                 itemBuilder: (_, i) {
//                   if (i == _products.length && _hasMore && ctrl.isOnline) {
//                     return _buildLoader();
//                   }
//                   return VerticalProductCard(product: _products[i]);
//                 },
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildLoader() {
//     return Container(
//       padding: const EdgeInsets.symmetric(vertical: 20),
//       child: const Center(
//         child: SizedBox(
//           height: 40,
//           width: 40,
//           child: CircularProgressIndicator(strokeWidth: 2),
//         ),
//       ),
//     );
//   }

//   Widget _buildEmptyState(BuildContext context, String title, String subtitle) {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Text(
//             category?.emoji ?? '📦',
//             style: const TextStyle(fontSize: 64),
//           ),
//           const SizedBox(height: 16),
//           AppText(
//             title,
//             isBody: true,
//             color: Colors.grey.shade700,
//             fontWeight: FontWeight.w600,
//           ),
//           const SizedBox(height: 8),
//           AppText(
//             subtitle,
//             isCaption: true,
//             color: Colors.grey.shade500,
//           ),
//           const SizedBox(height: 24),
//           if (_isOffline)
//             GestureDetector(
//               onTap: _loadProducts,
//               child: Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//                 decoration: BoxDecoration(
//                   color: AppColors.primary,
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//                 child: AppText(
//                   'Retry',
//                   isButton: true,
//                   color: Colors.white,
//                 ),
//               ),
//             ),
//           const SizedBox(height: 12),
//           GestureDetector(
//             onTap: () => Get.back(),
//             child: Container(
//               padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//               decoration: BoxDecoration(
//                 color: Colors.grey.shade200,
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: AppText(
//                 'Go Back',
//                 isButton: true,
//                 color: Colors.grey.shade700,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }




// lib/modules/category/views/category_items_view.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:grocery_app/controllers/language_controller.dart';
import 'package:grocery_app/controllers/product_controller.dart';
import 'package:grocery_app/core/constants/app_colors.dart';
import 'package:grocery_app/core/helpers/category_localization.dart';
import 'package:grocery_app/core/theme/app_bar_extension.dart';
import 'package:grocery_app/core/theme/app_colors.dart';
import 'package:grocery_app/data/models/category_model.dart';
import 'package:grocery_app/data/models/product_model.dart';
import 'package:grocery_app/data/reposetories/product_repository.dart';
import 'package:grocery_app/modules/category/widgets/brand_filter_sheet.dart';
import 'package:grocery_app/shared/widgets/app_text.dart';
import 'package:grocery_app/widgets/product_card.dart';

class CategoryItemsView extends StatefulWidget {
  const CategoryItemsView({super.key});

  @override
  State<CategoryItemsView> createState() => _CategoryItemsViewState();
}

class _CategoryItemsViewState extends State<CategoryItemsView> {
  final ProductController ctrl = Get.find<ProductController>();

  CategoryModel? category;

  // Default (unfiltered) list
  final List<ProductModel> _products = [];
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  bool _isOffline = false;
  int _offset = 0;
  static const int _pageSize = ProductRepository.pageSize;

  // Scroll controller for the product grid. Needed so we can
  // tell whether the list can scroll at all: a 10-item list is
  // shorter than the screen on many phones, so no scroll
  // notification ever fires and the next page would never load
  // (the old bug).
  final ScrollController _scrollCtrl = ScrollController();

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    category = Get.arguments as CategoryModel;
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    // Reset brand filter + fetch available brands
    await ctrl.initCategoryFilters(category!.id);
    await _loadProducts();
  }

  Future<void> _loadProducts() async {
    if (category == null) return;

    setState(() {
      _isLoading = true;
      _isOffline = false;
      _products.clear();
      _offset = 0;
      _hasMore = true;
    });

    // If a brand filter is active, load that instead
    if (ctrl.selectedBrand.value.isNotEmpty) {
      await ctrl.applyBrandFilter(
        categoryId: category!.id,
        brand: ctrl.selectedBrand.value,
      );
      setState(() => _isLoading = false);
      return;
    }

    try {
      final products =
          await ctrl.fetchCategoryProducts(category!.id, offset: 0);

      setState(() {
        _products.addAll(products);
        _isLoading = false;
        _hasMore = products.length >= _pageSize;
        _offset = products.length;
        _isOffline = products.isEmpty && !ctrl.isOnline;
      });
      _maybeLoadMoreIfNoScroll();
    } catch (e) {
      debugPrint('❌ Category load error: $e');
      setState(() {
        _isLoading = false;
        _isOffline = true;
      });
    }
  }

  Future<void> _loadMore() async {
    if (_isLoadingMore || !ctrl.isOnline) return;

    if (ctrl.selectedBrand.value.isNotEmpty) {
      if (!ctrl.hasFilteredMore) return;
      setState(() => _isLoadingMore = true);
      await ctrl.loadMoreFiltered(category!.id);
      setState(() => _isLoadingMore = false);
      return;
    }

    if (!_hasMore) return;

    setState(() => _isLoadingMore = true);

    try {
      final next = await ctrl.fetchCategoryProducts(
        category!.id,
        offset: _offset,
      );

      setState(() {
        if (next.isEmpty) {
          _hasMore = false;
        } else {
          _products.addAll(next);
          _offset += next.length;
          _hasMore = next.length >= _pageSize;
        }
      });
    } finally {
      setState(() => _isLoadingMore = false);
      _maybeLoadMoreIfNoScroll();
    }
  }

  // If the loaded list is shorter than the screen, there is no
  // scroll at all, so the scroll listener can never fire. In
  // that case load the next page right away. This stops by
  // itself: _loadMore sets _hasMore = false when a page comes
  // back short or empty.
  void _maybeLoadMoreIfNoScroll() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _isLoadingMore || !_hasMore || !ctrl.isOnline) {
        return;
      }
      if (!_scrollCtrl.hasClients) return;
      if (_scrollCtrl.position.maxScrollExtent <= 0) {
        _loadMore();
      }
    });
  }

  void _openBrandFilter() {
    Get.bottomSheet(
      BrandFilterSheet(categoryId: category!.id),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    ).then((_) {
      // Reload after user picks a filter
      if (!mounted) return;
      if (ctrl.selectedBrand.value.isEmpty) {
        _loadProducts();
      }
      // If brand was selected, the controller already loaded the list;
      // we just need to rebuild.
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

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
            Text(category?.emoji ?? '📦',
                style: const TextStyle(fontSize: 22)),
            const SizedBox(width: 8),
            AppText(
              category != null
                  ? CategoryLocalization.getName(category!.id)
                  : 'category'.tr,
              isTitle: true,
              color: theme.colorScheme.onSurface,
            ),
          ],
        ),
        actions: [
          // ✅ Filter icon
          Obx(() {
            final hasFilter = ctrl.selectedBrand.value.isNotEmpty;
            return GestureDetector(
              onTap: _openBrandFilter,
              child: Container(
                margin: const EdgeInsets.all(8),
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: hasFilter
                      ? AppColors.primary.withOpacity(0.12)
                      : theme.scaffoldBackgroundColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: hasFilter
                        ? AppColors.primary
                        : Colors.grey.withOpacity(0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.tune_rounded,
                      size: 16,
                      color: hasFilter
                          ? AppColors.primary
                          : theme.colorScheme.onSurface,
                    ),
                    if (hasFilter) ...[
                      const SizedBox(width: 6),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 80),
                        child: AppText(
                          ctrl.selectedBrand.value,
                          isCaption: true,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          }),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: Colors.grey.withOpacity(0.2),
          ),
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    // Watch brand selection to switch display source
    return Obx(() {
      final brandActive = ctrl.selectedBrand.value.isNotEmpty;
      final list = brandActive ? ctrl.filteredProducts : _products;
      final loading = brandActive
          ? ctrl.isFilteredLoading.value
          : _isLoading;

      if (loading) {
        return const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        );
      }

      if (_isOffline && list.isEmpty) {
        return _buildEmptyState(
          'no_internet_title'.tr,
          'no_internet_sub'.tr,
        );
      }

      if (list.isEmpty) {
        return _buildEmptyState(
          'no_products_title'.tr,
          'no_products_sub'.tr,
        );
      }

      return RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _loadProducts,
        child: Column(
          children: [
            // Count + active brand chip
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
              child: Row(
                children: [
                  AppText(
                    '${list.length} ${'items'.tr}',
                    isCaption: true,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                  if (brandActive) ...[
                    const SizedBox(width: 10),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: AppText(
                                ctrl.selectedBrand.value,
                                isCaption: true,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 6),
                            GestureDetector(
                              onTap: () async {
                                await ctrl.applyBrandFilter(
                                  categoryId: category!.id,
                                  brand: '',
                                );
                                if (mounted) _loadProducts();
                              },
                              child: const Icon(
                                Icons.close_rounded,
                                size: 14,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const Spacer(),
                  if (_isOffline)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: AppText(
                        'offline'.tr,
                        isCaption: true,
                        color: Colors.orange.shade800,
                      ),
                    ),
                ],
              ),
            ),

            Expanded(
              child: NotificationListener<ScrollNotification>(
                onNotification: (scrollInfo) {
                  if (!_isLoadingMore && ctrl.isOnline) {
                    // FIX (muse branch): the old threshold used
                    // extentTotal * 0.8. extentTotal is the
                    // whole content height, so for a short
                    // 10-item list the scroll position can never
                    // reach it and the next page never loads.
                    // maxScrollExtent is the furthest the list
                    // can actually scroll to — load 200 px
                    // before reaching it.
                    final maxScroll =
                        scrollInfo.metrics.maxScrollExtent;
                    if (maxScroll > 0 &&
                        scrollInfo.metrics.pixels >= maxScroll - 200) {
                      _loadMore();
                    }
                  }
                  return false;
                },
                child: GridView.builder(
                  controller: _scrollCtrl,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                  physics: const BouncingScrollPhysics(),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.75,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                  ),
                  itemCount: list.length + (_isLoadingMore ? 1 : 0),
                  itemBuilder: (_, i) {
                    if (i == list.length) return _buildLoader();
                    return VerticalProductCard(product: list[i]);
                  },
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildLoader() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: const Center(
        child: SizedBox(
          height: 40,
          width: 40,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );
  }

  Widget _buildEmptyState(String title, String subtitle) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(category?.emoji ?? '📦',
                style: const TextStyle(fontSize: 64)),
            const SizedBox(height: 16),
            AppText(
              title,
              isBody: true,
              color: Colors.grey.shade700,
              fontWeight: FontWeight.w600,
            ),
            const SizedBox(height: 8),
            AppText(
              subtitle,
              isCaption: true,
              color: Colors.grey.shade500,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            if (_isOffline)
              GestureDetector(
                onTap: _loadProducts,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 24, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: AppText(
                    'retry'.tr,
                    isButton: true,
                    color: Colors.white,
                  ),
                ),
              ),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () => Get.back(),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: AppText(
                  'go_back'.tr,
                  isButton: true,
                  color: Colors.grey.shade700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}