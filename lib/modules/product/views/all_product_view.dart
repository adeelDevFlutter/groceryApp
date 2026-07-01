// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/controllers/product_controller.dart';
// import 'package:grocery_app/widgets/product_card.dart';

// class AllProductsView extends StatefulWidget {
//   const AllProductsView({super.key});

//   @override
//   State<AllProductsView> createState() => _AllProductsViewState();
// }

// class _AllProductsViewState extends State<AllProductsView> {
//   final _ctrl       = Get.find<ProductController>();
//   final _scrollCtrl = ScrollController();
//   String _sort      = 'default';

//   @override
//   void initState() {
//     super.initState();
//     _scrollCtrl.addListener(_onScroll);
//   }

//   void _onScroll() {
//     if (_scrollCtrl.position.pixels >=
//         _scrollCtrl.position.maxScrollExtent * 0.85) {
//       _ctrl.loadMore();
//     }
//   }

//   @override
//   void dispose() {
//     _scrollCtrl.dispose();
//     super.dispose();
//   }

//   List get _sortedProducts {
//     final list = List.from(_ctrl.allProducts);
//     switch (_sort) {
//       case 'price_asc':
//         list.sort((a, b) => a.price.compareTo(b.price));
//         break;
//       case 'price_desc':
//         list.sort((a, b) => b.price.compareTo(a.price));
//         break;
//       case 'name':
//         list.sort((a, b) => a.name.compareTo(b.name));
//         break;
//       default:
//         break;
//     }
//     return list;
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF2F5F0),
//       appBar: AppBar(
//        backgroundColor: Colors.transparent,
//         forceMaterialTransparency: true,
//         elevation: 0,
//         systemOverlayStyle: const SystemUiOverlayStyle(
//           statusBarColor: Colors.transparent,
//           statusBarIconBrightness: Brightness.dark),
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
//             Text('🛒', style: TextStyle(fontSize: 20)),
//             SizedBox(width: 8),
//             Text(
//               'All Products',
//               style: TextStyle(
//                 color: Color(0xFF1A1A2E),
//                 fontWeight: FontWeight.w800,
//                 fontSize: 18,
//               ),
//             ),
//           ],
//         ),
//         actions: [
//           // Sort button
//           Padding(
//             padding: const EdgeInsets.only(right: 8),
//             child: PopupMenuButton<String>(
//               icon: Container(
//                 padding: const EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: const Icon(Icons.sort_rounded,
//                     color: Color(0xFF1A1A2E), size: 20),
//               ),
//               shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(12)),
//               onSelected: (v) => setState(() => _sort = v),
//               itemBuilder: (_) => [
//                 _sortItem('default',    'Default',        Icons.grid_view_rounded),
//                 _sortItem('name',       'Name A-Z',       Icons.sort_by_alpha_rounded),
//                 _sortItem('price_asc',  'Price: Low-High',Icons.arrow_upward_rounded),
//                 _sortItem('price_desc', 'Price: High-Low',Icons.arrow_downward_rounded),
//               ],
//             ),
//           ),
//         ],
//         bottom: PreferredSize(
//           preferredSize: const Size.fromHeight(1),
//           child: Container(height: 1, color: Colors.grey[100]),
//         ),
//       ),
//       body: GetBuilder<ProductController>(
//         builder: (ctrl) {
//           if (ctrl.isLoading && ctrl.allProducts.isEmpty) {
//             return const Center(
//               child: CircularProgressIndicator(color: Color(0xFF4CAF50)),
//             );
//           }

//           final products = _sortedProducts;

//           return Column(
//             children: [
//               // Count + sort label bar
//               Container(
//                 color: Colors.white,
//                 padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Text(
//                       '${products.length} product${products.length != 1 ? 's' : ''}',
//                       style: TextStyle(
//                           fontSize: 13,
//                           color: Colors.grey[600],
//                           fontWeight: FontWeight.w500),
//                     ),
//                     if (_sort != 'default')
//                       GestureDetector(
//                         onTap: () => setState(() => _sort = 'default'),
//                         child: Container(
//                           padding: const EdgeInsets.symmetric(
//                               horizontal: 10, vertical: 4),
//                           decoration: BoxDecoration(
//                             color: const Color(0xFFE8F5E9),
//                             borderRadius: BorderRadius.circular(20),
//                           ),
//                           child: Row(
//                             children: [
//                               const Icon(Icons.close_rounded,
//                                   size: 12,
//                                   color: Color(0xFF4CAF50)),
//                               const SizedBox(width: 4),
//                               Text(_sortLabel(_sort),
//                                   style: const TextStyle(
//                                       fontSize: 11,
//                                       fontWeight: FontWeight.w600,
//                                       color: Color(0xFF4CAF50))),
//                             ],
//                           ),
//                         ),
//                       ),
//                   ],
//                 ),
//               ),

//               // Grid
//               Expanded(
//                 child: products.isEmpty
//                     ? const Center(
//                         child: Column(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             Text('😔',
//                                 style: TextStyle(fontSize: 48)),
//                             SizedBox(height: 12),
//                             Text('No products found',
//                                 style: TextStyle(
//                                     color: Colors.grey, fontSize: 16)),
//                           ],
//                         ),
//                       )
//                     : GridView.builder(
//                         controller: _scrollCtrl,
//                         padding: const EdgeInsets.all(16),
//                         physics: const BouncingScrollPhysics(),
//                         gridDelegate:
//                             const SliverGridDelegateWithFixedCrossAxisCount(
//                           crossAxisCount: 2,
//                           childAspectRatio: 0.75,
//                           crossAxisSpacing: 14,
//                           mainAxisSpacing: 14,
//                         ),
//                         itemCount:
//                             products.length + (ctrl.isLoadingMore ? 1 : 0),
//                         itemBuilder: (_, i) {
//                           if (i == products.length) {
//                             return const Center(
//                               child: Padding(
//                                 padding: EdgeInsets.all(16),
//                                 child: CircularProgressIndicator(
//                                     color: Color(0xFF4CAF50),
//                                     strokeWidth: 2.5),
//                               ),
//                             );
//                           }
//                           return VerticalProductCard(
//                               product: products[i]);
//                         },
//                       ),
//               ),

//               // All loaded indicator
//               if (!ctrl.hasMore && ctrl.allProducts.isNotEmpty)
//                 Container(
//                   padding: const EdgeInsets.symmetric(vertical: 14),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Container(width: 40, height: 1,
//                           color: Colors.grey.shade300),
//                       const SizedBox(width: 10),
//                       Text(
//                         'All ${ctrl.allProducts.length} products loaded',
//                         style: TextStyle(
//                             color: Colors.grey.shade400,
//                             fontSize: 12,
//                             fontWeight: FontWeight.w500),
//                       ),
//                       const SizedBox(width: 10),
//                       Container(width: 40, height: 1,
//                           color: Colors.grey.shade300),
//                     ],
//                   ),
//                 ),
//             ],
//           );
//         },
//       ),
//     );
//   }

//   PopupMenuItem<String> _sortItem(
//       String value, String label, IconData icon) {
//     return PopupMenuItem(
//       value: value,
//       child: Row(
//         children: [
//           Icon(icon,
//               size: 18,
//               color: _sort == value
//                   ? const Color(0xFF4CAF50)
//                   : Colors.grey),
//           const SizedBox(width: 10),
//           Text(label,
//               style: TextStyle(
//                   fontSize: 14,
//                   fontWeight: _sort == value
//                       ? FontWeight.w700
//                       : FontWeight.w400,
//                   color: _sort == value
//                       ? const Color(0xFF4CAF50)
//                       : const Color(0xFF1A1A2E))),
//         ],
//       ),
//     );
//   }

//   String _sortLabel(String sort) {
//     switch (sort) {
//       case 'name':       return 'Name A-Z';
//       case 'price_asc':  return 'Price ↑';
//       case 'price_desc': return 'Price ↓';
//       default:           return '';
//     }
//   }
// }







// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/controllers/product_controller.dart';
// import 'package:grocery_app/core/theme/app_theme.dart';
// import 'package:grocery_app/widgets/app_search_bar.dart';
// import 'package:grocery_app/widgets/product_card.dart';

// class AllProductsView extends StatefulWidget {
//   const AllProductsView({super.key});

//   @override
//   State<AllProductsView> createState() => _AllProductsViewState();
// }

// class _AllProductsViewState extends State<AllProductsView> {
//   final _ctrl       = Get.find<ProductController>();
//   final _scrollCtrl = ScrollController();
//   final _searchCtrl = TextEditingController();
//   String _sort      = 'default';
//   String _query     = '';

//   @override
//   void initState() {
//     super.initState();
//     _scrollCtrl.addListener(_onScroll);
//   }

//   void _onScroll() {
//     if (_scrollCtrl.position.pixels >=
//         _scrollCtrl.position.maxScrollExtent * 0.85) {
//       _ctrl.loadMore();
//     }
//   }

//   @override
//   void dispose() {
//     _scrollCtrl.dispose();
//     _searchCtrl.dispose();
//     super.dispose();
//   }

//   void _onSearchChanged(String value) {
//     setState(() => _query = value.trim());
//   }

//   void _clearSearch() {
//     _searchCtrl.clear();
//     setState(() => _query = '');
//   }

//   // ── FILTER + SORT combined ──────────────────────────────
//   List get _filteredAndSortedProducts {
//     var list = List.from(_ctrl.allProducts);

//     // 1. Filter by search query first
//     if (_query.isNotEmpty) {
//       final lower = _query.toLowerCase();
//       list = list.where((p) {
//         return p.name.toLowerCase().contains(lower) ||
//             p.description.toLowerCase().contains(lower) ||
//             p.unit.toLowerCase().contains(lower);
//       }).toList();

//       // relevance sort when actively searching (exact/startsWith first)
//       list.sort((a, b) {
//         final aName = a.name.toLowerCase();
//         final bName = b.name.toLowerCase();
//         if (aName == lower && bName != lower) return -1;
//         if (bName == lower && aName != lower) return 1;
//         if (aName.startsWith(lower) && !bName.startsWith(lower)) return -1;
//         if (bName.startsWith(lower) && !aName.startsWith(lower)) return 1;
//         return aName.compareTo(bName);
//       });
//     }

//     // 2. Then apply the selected sort on top (skipped if 'default' while searching,
//     //    so relevance ordering above isn't overridden)
//     if (_query.isEmpty || _sort != 'default') {
//       switch (_sort) {
//         case 'price_asc':
//           list.sort((a, b) => a.price.compareTo(b.price));
//           break;
//         case 'price_desc':
//           list.sort((a, b) => b.price.compareTo(a.price));
//           break;
//         case 'name':
//           list.sort((a, b) => a.name.compareTo(b.name));
//           break;
//         default:
//           break;
//       }
//     }

//     return list;
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF2F5F0),
//       appBar: AppBar(
//         backgroundColor: Colors.transparent,
//         forceMaterialTransparency: true,
//         elevation: 0,
//         systemOverlayStyle: const SystemUiOverlayStyle(
//           statusBarColor: Colors.transparent,
//           statusBarIconBrightness: Brightness.dark,
//         ),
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
//             Text('🛒', style: TextStyle(fontSize: 20)),
//             SizedBox(width: 8),
//             Text(
//               'All Products',
//               style: TextStyle(
//                 color: Color(0xFF1A1A2E),
//                 fontWeight: FontWeight.w800,
//                 fontSize: 18,
//               ),
//             ),
//           ],
//         ),
//         actions: [
//           Padding(
//             padding: const EdgeInsets.only(right: 8),
//             child: PopupMenuButton<String>(
//               icon: Container(
//                 padding: const EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: const Icon(Icons.sort_rounded,
//                     color: Color(0xFF1A1A2E), size: 20),
//               ),
//               shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(12)),
//               onSelected: (v) => setState(() => _sort = v),
//               itemBuilder: (_) => [
//                 _sortItem('default',    'Default',        Icons.grid_view_rounded),
//                 _sortItem('name',       'Name A-Z',       Icons.sort_by_alpha_rounded),
//                 _sortItem('price_asc',  'Price: Low-High',Icons.arrow_upward_rounded),
//                 _sortItem('price_desc', 'Price: High-Low',Icons.arrow_downward_rounded),
//               ],
//             ),
//           ),
//         ],
//         bottom: PreferredSize(
//           preferredSize: const Size.fromHeight(1),
//           child: Container(height: 1, color: Colors.grey[100]),
//         ),
//       ),
//       body: GetBuilder<ProductController>(
//         builder: (ctrl) {
//           if (ctrl.isLoading && ctrl.allProducts.isEmpty) {
//             return const Center(
//               child: CircularProgressIndicator(color: Color(0xFF4CAF50)),
//             );
//           }

//           final products = _filteredAndSortedProducts;

//           return Column(
//             children: [
//               // ── SEARCH BAR ──────────────────────────────────
//               Container(
//                 color: AppTheme.lightTheme.scaffoldBackgroundColor,
//                 padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
//                 child: AppSearchBar(
//                   hintText: "Search in all products...",
//                   controller: _searchCtrl,
//                   onChanged: _onSearchChanged,
//                 ),
//               ),

//               // Count + sort/search label bar
//               // Container(
//               //   color: Colors.white,
//               //   padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
//               //   child: Row(
//               //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               //     children: [
//               //       Expanded(
//               //         child: Text(
//               //           _query.isNotEmpty
//               //               ? '${products.length} result${products.length != 1 ? 's' : ''} for "$_query"'
//               //               : '${products.length} product${products.length != 1 ? 's' : ''}',
//               //           style: TextStyle(
//               //               fontSize: 13,
//               //               color: Colors.grey[600],
//               //               fontWeight: FontWeight.w500),
//               //           overflow: TextOverflow.ellipsis,
//               //         ),
//               //       ),
//               //       if (_query.isNotEmpty)
//               //         GestureDetector(
//               //           onTap: _clearSearch,
//               //           child: Container(
//               //             margin: const EdgeInsets.only(left: 8),
//               //             padding: const EdgeInsets.symmetric(
//               //                 horizontal: 10, vertical: 4),
//               //             decoration: BoxDecoration(
//               //               color: const Color(0xFFFFEBEE),
//               //               borderRadius: BorderRadius.circular(20),
//               //             ),
//               //             child: Row(
//               //               mainAxisSize: MainAxisSize.min,
//               //               children: [
//               //                 const Icon(Icons.close_rounded,
//               //                     size: 12, color: Color(0xFFE53935)),
//               //                 const SizedBox(width: 4),
//               //                 const Text('Clear',
//               //                     style: TextStyle(
//               //                         fontSize: 11,
//               //                         fontWeight: FontWeight.w600,
//               //                         color: Color(0xFFE53935))),
//               //               ],
//               //             ),
//               //           ),
//               //         )
//               //       else if (_sort != 'default')
//               //         GestureDetector(
//               //           onTap: () => setState(() => _sort = 'default'),
//               //           child: Container(
//               //             margin: const EdgeInsets.only(left: 8),
//               //             padding: const EdgeInsets.symmetric(
//               //                 horizontal: 10, vertical: 4),
//               //             decoration: BoxDecoration(
//               //               color: const Color(0xFFE8F5E9),
//               //               borderRadius: BorderRadius.circular(20),
//               //             ),
//               //             child: Row(
//               //               mainAxisSize: MainAxisSize.min,
//               //               children: [
//               //                 const Icon(Icons.close_rounded,
//               //                     size: 12,
//               //                     color: Color(0xFF4CAF50)),
//               //                 const SizedBox(width: 4),
//               //                 Text(_sortLabel(_sort),
//               //                     style: const TextStyle(
//               //                         fontSize: 11,
//               //                         fontWeight: FontWeight.w600,
//               //                         color: Color(0xFF4CAF50))),
//               //               ],
//               //             ),
//               //           ),
//               //         ),
//               //     ],
//               //   ),
//               // ),

//               // Grid
//                Expanded(
//                 child: products.isEmpty
//                     ? Center(
//                         child: Column(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             const Text('😔',
//                                 style: TextStyle(fontSize: 48)),
//                             const SizedBox(height: 12),
//                             Text(
//                               _query.isNotEmpty
//                                   ? 'No products found for "$_query"'
//                                   : 'No products found',
//                               textAlign: TextAlign.center,
//                               style: const TextStyle(
//                                   color: Colors.grey, fontSize: 16),
//                             ),
//                           ],
//                         ),
//                       )
//                     : CustomScrollView(
//                         controller: _scrollCtrl,
//                         physics: const BouncingScrollPhysics(),
//                         slivers: [
 
//                           // ── Product grid ───────────────
//                           SliverPadding(
//                             padding: const EdgeInsets.all(16),
//                             sliver: SliverGrid(
//                               delegate: SliverChildBuilderDelegate(
//                                 (_, i) => VerticalProductCard(
//                                     product: products[i]),
//                                 childCount: products.length,
//                               ),
//                               gridDelegate:
//                                   const SliverGridDelegateWithFixedCrossAxisCount(
//                                 crossAxisCount: 2,
//                                 childAspectRatio: 0.75,
//                                 crossAxisSpacing: 14,
//                                 mainAxisSpacing: 14,
//                               ),
//                             ),
//                           ),
 
//                           // ── Bottom indicator (full width, centered) ──
//                           SliverToBoxAdapter(
//                             child: _buildBottomIndicator(ctrl),
//                           ),
//                         ],
//                       ),
//               ),
//             ],
//           );
//         },
//       ),
//     );
//   }
 
//   Widget _buildBottomIndicator(ProductController ctrl) {
//     if (ctrl.isLoadingMore && _query.isEmpty) {
//       return Container(
//         width: double.infinity,
//         padding: const EdgeInsets.symmetric(vertical: 28),
//         child: const Column(
//           children: [
//             SizedBox(
//               width: 28,
//               height: 28,
//               child: CircularProgressIndicator(
//                 color: Color(0xFF4CAF50),
//                 strokeWidth: 2.5,
//               ),
//             ),
//             SizedBox(height: 10),
//             Text(
//               'Loading more products...',
//               style: TextStyle(
//                 color: Colors.grey,
//                 fontSize: 12,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ],
//         ),
//       );
//     }
 
//     if (!ctrl.hasMore && ctrl.allProducts.isNotEmpty && _query.isEmpty) {
//       return Container(
//         width: double.infinity,
//         padding: const EdgeInsets.symmetric(vertical: 20),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Container(width: 40, height: 1, color: Colors.grey.shade300),
//             const SizedBox(width: 10),
//             Text(
//               'All ${ctrl.allProducts.length} products loaded',
//               style: TextStyle(
//                 color: Colors.grey.shade400,
//                 fontSize: 12,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//             const SizedBox(width: 10),
//             Container(width: 40, height: 1, color: Colors.grey.shade300),
//           ],
//         ),
//       );
//     }
 
//     return const SizedBox(height: 20);
//   }
 
//   PopupMenuItem<String> _sortItem(
//       String value, String label, IconData icon) {
//     return PopupMenuItem(
//       value: value,
//       child: Row(
//         children: [
//           Icon(icon,
//               size: 18,
//               color: _sort == value
//                   ? const Color(0xFF4CAF50)
//                   : Colors.grey),
//           const SizedBox(width: 10),
//           Text(label,
//               style: TextStyle(
//                   fontSize: 14,
//                   fontWeight: _sort == value
//                       ? FontWeight.w700
//                       : FontWeight.w400,
//                   color: _sort == value
//                       ? const Color(0xFF4CAF50)
//                       : const Color(0xFF1A1A2E))),
//         ],
//       ),
//     );
//   }
 
//   String _sortLabel(String sort) {
//     switch (sort) {
//       case 'name':       return 'Name A-Z';
//       case 'price_asc':  return 'Price ↑';
//       case 'price_desc': return 'Price ↓';
//       default:           return '';
//     }
//   }
// }










// lib/modules/products/views/all_products_view.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/product_controller.dart';
import 'package:grocery_app/core/services/connectivity_service.dart';
import 'package:grocery_app/core/theme/app_theme.dart';
import 'package:grocery_app/data/models/product_model.dart';
import 'package:grocery_app/widgets/app_search_bar.dart';
import 'package:grocery_app/widgets/product_card.dart';

class AllProductsView extends StatefulWidget {
  const AllProductsView({super.key});

  @override
  State<AllProductsView> createState() => _AllProductsViewState();
}

class _AllProductsViewState extends State<AllProductsView> {
  final _ctrl        = Get.find<ProductController>();
  final _scrollCtrl  = ScrollController();
  final _searchCtrl  = TextEditingController();
  String _sort       = 'default';
  String _query      = '';
  bool   _searching  = false;
  bool   _searchLoad = false;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
    _ctrl.clearSortSilent(); 
    // Reset sort state when opening view
    // _ctrl.clearSort();
  }

  void _onScroll() {
    // Pagination only when not searching or sorting
    if (_query.isEmpty && _sort == 'default') {
      if (_scrollCtrl.position.pixels >=
          _scrollCtrl.position.maxScrollExtent * 0.85) {
        _ctrl.loadMore();
      }
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollCtrl.dispose();
    _searchCtrl.dispose();
    // Clear sort state when leaving
    _ctrl.clearSortSilent();
    super.dispose();
  }

  // ── SORT SELECTED ─────────────────────────────────────
  Future<void> _onSortSelected(String sort) async {
    setState(() => _sort = sort);

    if (sort == 'default') {
      _ctrl.clearSortSilent();
      return;
    }

    // Server-side sort — fetches ALL products
    await _ctrl.applySortFromServer(sort);
  }

  // ── SEARCH ────────────────────────────────────────────
  void _onSearchChanged(String value) {
    _debounce?.cancel();
    final q = value.trim();
    setState(() => _query = q);

    if (q.isEmpty) {
      setState(() {
        _searching  = false;
        _searchLoad = false;
      });
      return;
    }

    setState(() {
      _searching  = true;
      _searchLoad = true;
    });

    _debounce = Timer(const Duration(milliseconds: 500), () async {
      try {
        await _ctrl.searchProducts(q);
      } finally {
        if (mounted) setState(() => _searchLoad = false);
      }
    });
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchCtrl.clear();
    _ctrl.clearSearch();
    setState(() {
      _query      = '';
      _searching  = false;
      _searchLoad = false;
    });
  }

  // ── WHAT TO DISPLAY ───────────────────────────────────
  // Priority: search > sort > default paginated
  List<ProductModel> get _displayList {
    if (_searching) return _ctrl.searchResults;
    if (_sort != 'default') return _ctrl.sortedResults;
    return _ctrl.allProducts;
  }

  bool get _isServerLoading =>
      _searchLoad || _ctrl.isSortLoading;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F5F0),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        forceMaterialTransparency: true,
        elevation: 0,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
        ),
        leading: GestureDetector(
          onTap: () => Get.back(),
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.arrow_back_ios_new,
                size: 18, color: Color(0xFF1A1A2E)),
          ),
        ),
        title: const Row(
          children: [
            Text('🛒', style: TextStyle(fontSize: 20)),
            SizedBox(width: 8),
            Text('All Products',
                style: TextStyle(
                    color: Color(0xFF1A1A2E),
                    fontWeight: FontWeight.w800,
                    fontSize: 18)),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: PopupMenuButton<String>(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _sort != 'default'
                      ? const Color(0xFFE8F5E9)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.sort_rounded,
                    color: _sort != 'default'
                        ? const Color(0xFF4CAF50)
                        : const Color(0xFF1A1A2E),
                    size: 20),
              ),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              onSelected: _onSortSelected,
              itemBuilder: (_) => [
                _sortItem('default',    'Default',         Icons.grid_view_rounded),
                _sortItem('name',       'Name A–Z',        Icons.sort_by_alpha_rounded),
                _sortItem('price_asc',  'Price: Low–High', Icons.arrow_upward_rounded),
                _sortItem('price_desc', 'Price: High–Low', Icons.arrow_downward_rounded),
              ],
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: Colors.grey[100]),
        ),
      ),
      body: GetBuilder<ProductController>(
        builder: (ctrl) {
          final products = _displayList;

          return Column(
            children: [
              // ── Search bar ────────────────────────────
              Container(
                color: AppTheme.lightTheme.scaffoldBackgroundColor,
                padding:
                    const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: AppSearchBar(
                  hintText: 'Search all products...',
                  controller: _searchCtrl,
                  onChanged: _onSearchChanged,
                ),
              ),

              // ── Status bar ────────────────────────────
              if (_searching || _sort != 'default')
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.fromLTRB(
                      20, 8, 20, 8),
                  child: Row(
                    children: [
                      // Label
                      Expanded(
                        child: _isServerLoading
                            ? const Row(
                                children: [
                                  SizedBox(
                                    width: 14, height: 14,
                                    child:
                                        CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Color(0xFF4CAF50),
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Text('Loading...',
                                      style: TextStyle(
                                          color: Colors.grey,
                                          fontSize: 13)),
                                ],
                              )
                            : Text(
                                _searching
                                    ? '${products.length} result${products.length != 1 ? 's' : ''} for "$_query"'
                                    : '${products.length} products (${_sortLabel(_sort)})',
                                style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey[600],
                                    fontWeight:
                                        FontWeight.w500),
                                overflow: TextOverflow.ellipsis,
                              ),
                      ),
                      // Clear chip
                      GestureDetector(
                        onTap: _searching
                            ? _clearSearch
                            : () => _onSortSelected('default'),
                        child: Container(
                          margin: const EdgeInsets.only(
                              left: 8),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: _searching
                                ? const Color(0xFFFFEBEE)
                                : const Color(0xFFE8F5E9),
                            borderRadius:
                                BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.close_rounded,
                                  size: 12,
                                  color: _searching
                                      ? const Color(
                                          0xFFE53935)
                                      : const Color(
                                          0xFF4CAF50)),
                              const SizedBox(width: 4),
                              Text('Clear',
                                  style: TextStyle(
                                      fontSize: 11,
                                      fontWeight:
                                          FontWeight.w600,
                                      color: _searching
                                          ? const Color(
                                              0xFFE53935)
                                          : const Color(
                                              0xFF4CAF50))),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              // ── Grid ──────────────────────────────────
              Expanded(
                child: _isServerLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                            color: Color(0xFF4CAF50)))
                    : products.isEmpty
                        ? _buildEmpty()
                        : CustomScrollView(
                            controller: _scrollCtrl,
                            physics:
                                const BouncingScrollPhysics(),
                            slivers: [
                              SliverPadding(
                                padding:
                                    const EdgeInsets.all(16),
                                sliver: SliverGrid(
                                  delegate:
                                      SliverChildBuilderDelegate(
                                    (_, i) => VerticalProductCard(
                                        product: products[i]),
                                    childCount: products.length,
                                  ),
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    childAspectRatio: 0.75,
                                    crossAxisSpacing: 14,
                                    mainAxisSpacing: 14,
                                  ),
                                ),
                              ),
                              SliverToBoxAdapter(
                                child: _buildBottomIndicator(
                                    ctrl),
                              ),
                            ],
                          ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('😔', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          Text(
            _searching
                ? 'No products found for "$_query"'
                : 'No products found',
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: Colors.grey, fontSize: 16),
          ),
          if (_searching || _sort != 'default') ...[
            const SizedBox(height: 16),
            GestureDetector(
              onTap: () {
                _clearSearch();
                _onSortSelected('default');
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text('Show All Products',
                    style: TextStyle(
                        color: Color(0xFF4CAF50),
                        fontWeight: FontWeight.w600,
                        fontSize: 13)),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBottomIndicator(ProductController ctrl) {
    // Only show pagination indicator in default mode
    if (_searching || _sort != 'default') {
      return const SizedBox(height: 20);
    }

    if (ctrl.isLoadingMore) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 28),
        child: const Column(
          children: [
            SizedBox(
              width: 28, height: 28,
              child: CircularProgressIndicator(
                  color: Color(0xFF4CAF50), strokeWidth: 2.5),
            ),
            SizedBox(height: 10),
            Text('Loading more products...',
                style: TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                    fontWeight: FontWeight.w500)),
          ],
        ),
      );
    }

    if (!ctrl.hasMore && ctrl.allProducts.isNotEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
                width: 40,
                height: 1,
                color: Colors.grey.shade300),
            const SizedBox(width: 10),
            Text('All ${ctrl.allProducts.length} products loaded',
                style: TextStyle(
                    color: Colors.grey.shade400,
                    fontSize: 12,
                    fontWeight: FontWeight.w500)),
            const SizedBox(width: 10),
            Container(
                width: 40,
                height: 1,
                color: Colors.grey.shade300),
          ],
        ),
      );
    }

    return const SizedBox(height: 20);
  }

  PopupMenuItem<String> _sortItem(
      String value, String label, IconData icon) {
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          Icon(icon,
              size: 18,
              color: _sort == value
                  ? const Color(0xFF4CAF50)
                  : Colors.grey),
          const SizedBox(width: 10),
          Text(label,
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: _sort == value
                      ? FontWeight.w700
                      : FontWeight.w400,
                  color: _sort == value
                      ? const Color(0xFF4CAF50)
                      : const Color(0xFF1A1A2E))),
        ],
      ),
    );
  }

  String _sortLabel(String sort) {
    switch (sort) {
      case 'name':       return 'Name A–Z';
      case 'price_asc':  return 'Price ↑';
      case 'price_desc': return 'Price ↓';
      default:           return '';
    }
  }
}
 
















