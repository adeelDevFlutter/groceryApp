
// // lib/modules/home/views/home_view.dart
// import 'dart:async';

// import 'package:carousel_slider/carousel_options.dart';
// import 'package:carousel_slider/carousel_slider.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/controllers/navigation_controller.dart';
// import 'package:grocery_app/controllers/product_controller.dart';
// import 'package:grocery_app/core/constants/app_colors.dart';
// import 'package:grocery_app/core/services/connectivity_service.dart';
// import 'package:grocery_app/data/models/category_model.dart';
// import 'package:grocery_app/data/models/product_model.dart';
// import 'package:grocery_app/modules/home/views/chat_agnet_view.dart';
// import 'package:grocery_app/modules/home/widgets/local_categories.dart';
// import 'package:grocery_app/shared/widgets/app_drawer.dart';
// import 'package:grocery_app/widgets/app_search_bar.dart';
// import 'package:grocery_app/widgets/product_card.dart';

// class HomeView extends StatefulWidget {
//   const HomeView({super.key});

//   @override
//   State<HomeView> createState() => _HomeViewState();
// }

// class _HomeViewState extends State<HomeView> with TickerProviderStateMixin {
//   late final AnimationController _fadeCtrl;
//   late final Animation<double> _fadeAnim;
//   late final ScrollController _scrollCtrl;
//   late final ProductController _productCtrl;
//   StreamSubscription<int>? _scrollTopSub;

//   // ── SEARCH STATE ──────────────────────────────────
//   final TextEditingController _searchTextCtrl = TextEditingController();
//   List<ProductModel> _searchResults = [];
//   bool _isSearching = false;
//   bool _searchLoading = false;
  

//   @override
//   void initState() {
//     super.initState();
//     _productCtrl = Get.find<ProductController>();

//     _fadeCtrl = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 600),
//     );
//     _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
//     _fadeCtrl.forward();

//     _scrollCtrl = ScrollController();
//     _scrollCtrl.addListener(_onScroll);
//     _scrollTopSub =
//         Get.find<NavigationController>().scrollToTopTrigger.listen((_) {
//       if (_scrollCtrl.hasClients) {
//         _scrollCtrl.animateTo(
//           0,
//           duration: const Duration(milliseconds: 400),
//           curve: Curves.easeOut,
//         );
//       }
//     });
//   }

//   void _onScroll() {
//     if (_scrollCtrl.position.pixels >=
//         _scrollCtrl.position.maxScrollExtent * 0.8) {
//       _productCtrl.loadMore();
//     }
//   }

//   String getGreeting() {
//   final hour = DateTime.now().hour;

//   if (hour >= 5 && hour < 12) {
//     return "good_morning".tr;
//   } else if (hour >= 12 && hour < 17) {
//     return "good_afternoon".tr;
//   } else if (hour >= 17 && hour < 21) {
//     return "good_evening".tr;
//   } else {
//     return "good_night".tr;
//   }
// }

// String getGreetingMessage() {
//   final hour = DateTime.now().hour;

//   if (hour >= 5 && hour < 12) {
//     return 'greeting_morning_message'.tr;
//   } else if (hour >= 12 && hour < 17) {
//     return 'greeting_afternoon_message'.tr;
//   } else if (hour >= 17 && hour < 21) {
//     return 'greeting_evening_message'.tr;
//   } else {
//     return 'greeting_night_message'.tr;
//   }
// }

//   // ── SEARCH LOGIC — same matching/sorting as SearchView ──
//   // void _onSearchChanged(String query) {
//   //   final q = query.trim();
//   //   if (q.isEmpty) {
//   //     setState(() {
//   //       _isSearching = false;
//   //       _searchResults = [];
//   //     });
//   //     return;
//   //   }

//   //   final lower = q.toLowerCase();
//   //   final results = _productCtrl.allProducts.where((p) {
//   //     return p.name.toLowerCase().contains(lower) ||
//   //         p.description.toLowerCase().contains(lower) ||
//   //         p.unit.toLowerCase().contains(lower);
//   //   }).toList();

//   //   results.sort((a, b) {
//   //     final aName = a.name.toLowerCase();
//   //     final bName = b.name.toLowerCase();
//   //     if (aName == lower && bName != lower) return -1;
//   //     if (bName == lower && aName != lower) return 1;
//   //     if (aName.startsWith(lower) && !bName.startsWith(lower)) return -1;
//   //     if (bName.startsWith(lower) && !aName.startsWith(lower)) return 1;
//   //     return aName.compareTo(bName);
//   //   });

//   //   setState(() {
//   //     _isSearching = true;
//   //     _searchResults = results;
//   //   });
//   // }
//   // Replace the existing _onSearchChanged method:
// Future<void> _onSearchChanged(String query) async {
//   final q = query.trim();

//   if (q.isEmpty) {
//     setState(() {
//       _isSearching   = false;
//       _searchResults = [];
//       _searchLoading = false;
//     });
//     return;
//   }

//   setState(() {
//     _isSearching   = true;
//     _searchLoading = true;
//     _searchResults = [];
//   });

//   try {
//     List<ProductModel> results;

//     if (Get.find<ConnectivityService>().isOnline.value) {
//       // ── Online: search ALL products from Appwrite ──
//       results = await _productCtrl.searchFromAppwrite(q);
//     } else {
//       // ── Offline: search Hive cache ─────────────────
//       final lower = q.toLowerCase();
//       results = _productCtrl.allProducts.where((p) =>
//           p.name.toLowerCase().contains(lower) ||
//           p.description.toLowerCase().contains(lower)).toList();
//     }

//     // Sort — exact match first
//     final lower = q.toLowerCase();
//     results.sort((a, b) {
//       final aName = a.name.toLowerCase();
//       final bName = b.name.toLowerCase();
//       if (aName == lower && bName != lower) return -1;
//       if (bName == lower && aName != lower) return 1;
//       if (aName.startsWith(lower) && !bName.startsWith(lower)) return -1;
//       if (bName.startsWith(lower) && !aName.startsWith(lower)) return 1;
//       return aName.compareTo(bName);
//     });

//     setState(() {
//       _searchResults = results;
//       _searchLoading = false;
//     });
//   } catch (e) {
//     setState(() => _searchLoading = false);
//   }
// }

//   void _clearSearch() {
//     _searchTextCtrl.clear();
//     setState(() {
//       _isSearching = false;
//       _searchResults = [];
//     });
//   }

//   @override
//   void dispose() {
//     _fadeCtrl.dispose();
//     _scrollCtrl.dispose();
//     _searchTextCtrl.dispose();
//     _scrollTopSub?.cancel();
//     super.dispose();
//   }

 

//  @override
// Widget build(BuildContext context) {
//   return Scaffold(
//     backgroundColor: const Color(0xFFF2F5F0),
//     appBar: AppBar(
//       backgroundColor: Colors.transparent,
//       forceMaterialTransparency: true,
//       elevation: 0,
//       systemOverlayStyle: const SystemUiOverlayStyle(
//         statusBarColor: Colors.transparent,
//         statusBarIconBrightness: Brightness.dark,
//       ),
//       title: Directionality(
//         textDirection: TextDirection.ltr,
//         child: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//              Image.asset(
//         'assets/images/App_logo.png',
//         height: 30,
//         width: 30,
//             ),
            
           
           
//             RichText(
//           text: const TextSpan(
//             children: [
        
//         TextSpan(
//           text: 'rocery',
//           style: TextStyle(
//             color: AppColors.green, // Green from logo
//             fontSize: 26,
//             fontWeight: FontWeight.w800,
//             letterSpacing: -0.4,
//           ),
//         ),
//         TextSpan(
//           text: 'Ghar',
//           style: TextStyle(
//             color: AppColors.orange, // Orange from logo
//             fontSize: 26,
//             fontWeight: FontWeight.w800,
//             letterSpacing: -0.4,
//           ),
//         ),
//             ],
//           ),
//         )
            
//           ],
//         ),
//       ),
//                   centerTitle: true,
//     ),
//     drawer: const AppDrawer(),
//      onDrawerChanged: (isOpened) {
//     if (isOpened) {
//       FocusManager.instance.primaryFocus?.unfocus();
//     }
//   },
//     body: Column(
//       children: [
//         _buildOfflineBanner(),
//         Expanded(
//           child: FadeTransition(
//             opacity: _fadeAnim,
//             child: RefreshIndicator(
//               color: const Color(0xFF4CAF50),
//               onRefresh: () => _productCtrl.loadInitial(),
//               child: SingleChildScrollView(
//                 controller: _scrollCtrl,
//                 physics: const AlwaysScrollableScrollPhysics(),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     _buildHeader(),
//                     const SizedBox(height: 20),

//                     Padding(
//                       padding: const EdgeInsets.symmetric(horizontal: 20),
//                       child: AppSearchBar(
//                         // hintText: "Search fresh products....",
//                         hintText: 'search_hint'.tr,
//                         controller: _searchTextCtrl,
//                         onChanged: _onSearchChanged,
                        
//                       ),
//                     ),
//                     const SizedBox(height: 20),

//                     // ── BRANCH: searching vs normal home ──
//                     if (_isSearching)
//                       _buildSearchResults()
//                     else
//                       Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Padding(
//                             padding: const EdgeInsets.symmetric(horizontal: 20),
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 // _buildPromoBanner(),
//                                 // const SizedBox(height: 28),
//                                 // _buildQuickStats(),
//                                 // const SizedBox(height: 28),
//                                _buildSectionHeader('categories'.tr, 'see_all'.tr,
//                                     () => Get.toNamed('/all-categories')),
//                                 const SizedBox(height: 16),
//                               ],
//                             ),
//                           ),
//                           _buildCategoryList(),
//                           const SizedBox(height: 28),
//                           Padding(
//                             padding: const EdgeInsets.symmetric(horizontal: 20),
//                             child: _buildSectionHeader('popular_products'.tr, 'see_all'.tr,
//                                 () => Get.toNamed('/featured-products')),
//                           ),
//                           const SizedBox(height: 16),
//                           _buildPopularProducts(),
//                           const SizedBox(height: 28),
//                           // Padding(
//                           //   padding: const EdgeInsets.symmetric(horizontal: 20),
//                           //   child: _buildOfferBanner(),
//                           // ),
//                           // const SizedBox(height: 28),
//                           Padding(
//                             padding: const EdgeInsets.symmetric(horizontal: 20),
//                             child: _buildSectionHeader('all_products'.tr, 'see_all'.tr, 
//                                 () => Get.toNamed('/all-products')),
//                           ),
//                           const SizedBox(height: 16),
//                           _buildAllProductsGrid(),
//                           _buildLoadMoreIndicator(),
//                         ],
//                       ),

//                     const SizedBox(height: 40),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ),
        
//       ],
//     ),
//     // In HomeView scaffold, add floatingActionButton:
// floatingActionButton: Padding(
//   padding: const EdgeInsets.only(bottom: 60),
//   child: FloatingActionButton(
//     onPressed: () => Get.to(
//       () => const VoiceAgentView(),
//       transition: Transition.downToUp,
//       duration: const Duration(milliseconds: 300),
//     ),
//     backgroundColor: const Color(0xFF4CAF50),
//     elevation: 6,
//     child: const Text(
//       '🤖',
//       style: TextStyle(fontSize: 24),
//     ),
//   ),
// ),
//   );
// }

// // Widget _buildSearchResults() {
// //   return Padding(
// //     padding: const EdgeInsets.symmetric(horizontal: 20),
// //     child: Column(
// //       crossAxisAlignment: CrossAxisAlignment.start,
// //       children: [
// //         // ── RESULT COUNT + CLEAR BUTTON ──────────────────
// //         Padding(
// //           padding: const EdgeInsets.symmetric(vertical: 12),
// //           child: Row(
// //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //             children: [
// //               Expanded(
// //                 child: Text(
// //                   '${_searchResults.length} result${_searchResults.length != 1 ? 's' : ''} for "${_searchTextCtrl.text.trim()}"',
// //                   style: const TextStyle(
// //                     fontSize: 13,
// //                     fontWeight: FontWeight.w600,
// //                     color: Colors.grey,
// //                   ),
// //                   overflow: TextOverflow.ellipsis,
// //                 ),
// //               ),
// //               GestureDetector(
// //                 onTap: _clearSearch,
// //                 child: Container(
// //                   margin: const EdgeInsets.only(left: 8),
// //                   padding: const EdgeInsets.symmetric(
// //                       horizontal: 10, vertical: 4),
// //                   decoration: BoxDecoration(
// //                     color: const Color(0xFFFFEBEE),
// //                     borderRadius: BorderRadius.circular(20),
// //                   ),
// //                   child: const Row(
// //                     mainAxisSize: MainAxisSize.min,
// //                     children: [
// //                       Icon(Icons.close_rounded,
// //                           size: 12, color: Color(0xFFE53935)),
// //                       SizedBox(width: 4),
// //                       Text(
// //                         'Clear',
// //                         style: TextStyle(
// //                           fontSize: 11,
// //                           fontWeight: FontWeight.w600,
// //                           color: Color(0xFFE53935),
// //                         ),
// //                       ),
// //                     ],
// //                   ),
// //                 ),
// //               ),
// //             ],
// //           ),
// //         ),

// //         // ── EMPTY STATE ───────────────────────────────────
// //         if (_searchResults.isEmpty)
// //           Padding(
// //             padding: const EdgeInsets.symmetric(vertical: 30),
// //             child: Center(
// //               child: Column(
// //                 children: [
// //                   const Text('😔', style: TextStyle(fontSize: 48)),
// //                   const SizedBox(height: 12),
// //                   Text(
// //                     'No products found for "${_searchTextCtrl.text.trim()}"',
// //                     textAlign: TextAlign.center,
// //                     style: const TextStyle(color: Colors.grey, fontSize: 14),
// //                   ),
// //                 ],
// //               ),
// //             ),
// //           )
// //         else
// //           GridView.builder(
// //             shrinkWrap: true,
// //             physics: const NeverScrollableScrollPhysics(),
// //             gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
// //               crossAxisCount: 2,
// //               childAspectRatio: 0.75,
// //               crossAxisSpacing: 14,
// //               mainAxisSpacing: 14,
// //             ),
// //             itemCount: _searchResults.length,
// //             itemBuilder: (_, i) =>
// //                 VerticalProductCard(product: _searchResults[i]),
// //           ),
// //       ],
// //     ),
// //   );
// // }


// Widget _buildSearchResults() {
//   return Padding(
//     padding: const EdgeInsets.symmetric(horizontal: 20),
//     child: Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         // Count + clear
//         Padding(
//           padding: const EdgeInsets.symmetric(vertical: 12),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Expanded(
//                 child: _searchLoading
//                     ? const Row(
//                         children: [
//                           SizedBox(
//                             width: 14, height: 14,
//                             child: CircularProgressIndicator(
//                                 strokeWidth: 2,
//                                 color: Color(0xFF4CAF50)),
//                           ),
//                           SizedBox(width: 8),
//                           Text('Searching all products...',
//                               style: TextStyle(
//                                   color: Colors.grey, fontSize: 13)),
//                         ],
//                       )
//                     : Text(
//                         '${_searchResults.length} result${_searchResults.length != 1 ? 's' : ''} for "${_searchTextCtrl.text.trim()}"',
//                         style: const TextStyle(
//                             fontSize: 13,
//                             fontWeight: FontWeight.w600,
//                             color: Colors.grey),
//                         overflow: TextOverflow.ellipsis,
//                       ),
//               ),
//               GestureDetector(
//                 onTap: _clearSearch,
//                 child: Container(
//                   margin: const EdgeInsets.only(left: 8),
//                   padding: const EdgeInsets.symmetric(
//                       horizontal: 10, vertical: 4),
//                   decoration: BoxDecoration(
//                     color: const Color(0xFFFFEBEE),
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                   child:  Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Icon(Icons.close_rounded,
//                           size: 12, color: Color(0xFFE53935)),
//                       SizedBox(width: 4),
//                       Text('clear'.tr,
//                           style: TextStyle(
//                               fontSize: 11,
//                               fontWeight: FontWeight.w600,
//                               color: Color(0xFFE53935))),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),

//         // Loading spinner
//         if (_searchLoading)
//           const Padding(
//             padding: EdgeInsets.symmetric(vertical: 40),
//             child: Center(
//               child: CircularProgressIndicator(
//                   color: Color(0xFF4CAF50)),
//             ),
//           )
//         // Empty state
//         else if (_searchResults.isEmpty)
//           Padding(
//             padding: const EdgeInsets.symmetric(vertical: 30),
//             child: Center(
//               child: Column(
//                 children: [
//                   const Text('😔',
//                       style: TextStyle(fontSize: 48)),
//                   const SizedBox(height: 12),
//                   Text(
//                     'No products found for "${_searchTextCtrl.text.trim()}"',
//                     textAlign: TextAlign.center,
//                     style: const TextStyle(
//                         color: Colors.grey, fontSize: 14),
//                   ),
//                 ],
//               ),
//             ),
//           )
//         // Results grid
//         else
//           GridView.builder(
//             shrinkWrap: true,
//             physics: const NeverScrollableScrollPhysics(),
//             gridDelegate:
//                 const SliverGridDelegateWithFixedCrossAxisCount(
//               crossAxisCount: 2,
//               childAspectRatio: 0.75,
//               crossAxisSpacing: 14,
//               mainAxisSpacing: 14,
//             ),
//             itemCount: _searchResults.length,
//             itemBuilder: (_, i) =>
//                 VerticalProductCard(product: _searchResults[i]),
//           ),
//       ],
//     ),
//   );
// }

//   // ── OFFLINE BANNER ─────────────────────────────────────────────
//   // Sits above the scroll — always visible when offline
//   Widget _buildOfflineBanner() {
//     return Obx(() {
//       final online = Get.find<ConnectivityService>().isOnline.value;
//       if (online) return const SizedBox.shrink();
//       return Container(
//         width: double.infinity,
//         padding: const EdgeInsets.symmetric(vertical: 10),
//         color: const Color(0xFFFF9800),
//         child:  Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(Icons.wifi_off, color: Colors.white, size: 16),
//             SizedBox(width: 8),
//             Text(
//               // 'Offline — showing cached data',
//               'offline_cached'.tr,
//               style: TextStyle(
//                 color: Colors.white,
//                 fontSize: 12,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ],
//         ),
//       );
//     });
//   }

//   // ── LOAD MORE INDICATOR ────────────────────────────────────────
//   // Shows spinner at bottom when fetching next page
//   Widget _buildLoadMoreIndicator() {
//   return GetBuilder<ProductController>(
//     builder: (ctrl) {

//       // ── LOADING NEXT PAGE ────────────────────────────
//       if (ctrl.isLoadingMore) {
//         return Container(
//           width: double.infinity,
//           padding: const EdgeInsets.symmetric(vertical: 24),
//           child:  Column(
//             children: [
//               SizedBox(
//                 width: 28,
//                 height: 28,
//                 child: CircularProgressIndicator(
//                   color: Color(0xFF4CAF50),
//                   strokeWidth: 2.5,
//                 ),
//               ),
//               SizedBox(height: 10),
//               Text(
//                 // 'Loading more products...',
//                 "loading_more_products".tr,
//                 style: TextStyle(
//                   color: Colors.grey,
//                   fontSize: 12,
//                   fontWeight: FontWeight.w500,
//                 ),
//               ),
//             ],
//           ),
//         );
//       }

//       // ── ALL PRODUCTS LOADED ──────────────────────────
//       if (!ctrl.hasMore && ctrl.allProducts.isNotEmpty) {
//         return Container(
//           width: double.infinity,
//           padding: const EdgeInsets.symmetric(vertical: 20),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Container(
//                 width: 40,
//                 height: 1,
//                 color: Colors.grey.shade300,
//               ),
//               const SizedBox(width: 10),
//               Text(
//                 // 'All ${ctrl.allProducts.length} products loaded',
//                 "${ctrl.allProducts.length} ${"all_products_loaded".tr}",

//                 style: TextStyle(
//                   color: Colors.grey.shade400,
//                   fontSize: 12,
//                   fontWeight: FontWeight.w500,
//                 ),
//               ),
//               const SizedBox(width: 10),
//               Container(
//                 width: 40,
//                 height: 1,
//                 color: Colors.grey.shade300,
//               ),
//             ],
//           ),
//         );
//       }

//       return const SizedBox.shrink();
//     },
//   );
// }

//   // ── CATEGORY LIST ──────────────────────────────────────────────
//   Widget _buildCategoryList() {
//     return SizedBox(
//       height: 100,
//       child: ListView.builder(
//         scrollDirection: Axis.horizontal,
//         padding: const EdgeInsets.only(left: 20),
//         physics: const BouncingScrollPhysics(),
//         itemCount: LocalCategories.all.length,
//         itemBuilder: (context, index) {
//           final cat = LocalCategories.all[index];
//           return _CategoryChip(
//             category: cat,
//             isSelected: false,
//             onTap: () => Get.toNamed(
//               '/category-items',
//               arguments: cat,
//             ),
//           );
//         },
//       ),
//     );
//   }

//   // ── ALL PRODUCTS GRID ──────────────────────────────────────────
//   Widget _buildAllProductsGrid() {
//   return GetBuilder<ProductController>(
//     builder: (ctrl) {
//       if (ctrl.isLoading && ctrl.allProducts.isEmpty) {
//         return const Center(
//           child: Padding(
//             padding: EdgeInsets.all(40),
//             child: CircularProgressIndicator(color: Color(0xFF4CAF50)),
//           ),
//         );
//       }

//       if (ctrl.displayProducts.isEmpty) {
//         return Center(
//           child: Padding(
//             padding: const EdgeInsets.all(40),
//             child: Column(
//               children: [
//                 const Text('😔', style: TextStyle(fontSize: 48)),
//                 const SizedBox(height: 12),
//                  Text(
//                   "no_products".tr,
//                   style: TextStyle(color: Colors.grey, fontSize: 16),
//                 ),
//                 const SizedBox(height: 16),
//                 GestureDetector(
//                   onTap: _productCtrl.loadInitial,
//                   child: Container(
//                     padding: const EdgeInsets.symmetric(
//                         horizontal: 20, vertical: 10),
//                     decoration: BoxDecoration(
//                       color: const Color(0xFF4CAF50),
//                       borderRadius: BorderRadius.circular(20),
//                     ),
//                     child:  Text(
//                       'retry'.tr,
//                       style: TextStyle(
//                         color: Colors.white,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         );
//       }

//       return Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 20),
//         child: GridView.builder(
//           shrinkWrap: true,
//           physics: const NeverScrollableScrollPhysics(),
//           gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//             crossAxisCount: 2,
//             childAspectRatio: 0.75,
//             crossAxisSpacing: 14,
//             mainAxisSpacing: 14,
//           ),
//           itemCount: ctrl.displayProducts.length,
//           itemBuilder: (_, i) =>
//               VerticalProductCard(product: ctrl.displayProducts[i]),
//         ),
//       );
//     },
//   );
// }



//   // ── POPULAR PRODUCTS ───────────────────────────────────────────
//   // Widget _buildPopularProducts() {
//   //   return SizedBox(
//   //     height: 260,
//   //     child: GetBuilder<ProductController>(
//   //       builder: (ctrl) {
//   //         final featured =
//   //             // ctrl.allProducts.where((p) => p.isFeatured).toList();
//   //             ctrl.allProducts
//   //   .where((p) => p.isFeatured)
//   //   .toList()
//   //   .reversed
//   //   .toList();
//   //         final toShow = featured.isNotEmpty ? featured : ctrl.allProducts;

//   //         if (toShow.isEmpty) {
//   //           return const Center(
//   //             child: CircularProgressIndicator(color: Color(0xFF4CAF50)),
//   //           );
//   //         }

//   //         return ListView.builder(
//   //           scrollDirection: Axis.horizontal,
//   //           padding: const EdgeInsets.only(left: 20),
//   //           itemCount: toShow.length,
//   //           itemBuilder: (_, i) => ProductCard(product: toShow[i]),
//   //         );
//   //       },
//   //     ),
//   //   );
//   // }

//   Widget _buildPopularProducts() {
//   return SizedBox(
//     height: 260,
//     child: GetBuilder<ProductController>(
//       builder: (ctrl) {
//         final featured = ctrl.allProducts
//             .where((p) => p.isFeatured)
//             .toList();

//         if (featured.isEmpty) {
//           return const Center(
//             child: CircularProgressIndicator(
//               color: Color(0xFF4CAF50),
//             ),
//           );
//         }

//         return CarouselSlider.builder(
//           itemCount: featured.length,
//           itemBuilder: (context, index, realIndex) {
//             return ProductCard(product: featured[index]);
//           },
//           options: CarouselOptions(
//             height: 260,
//             autoPlay: true,
//             autoPlayInterval: const Duration(seconds: 3),
//             autoPlayAnimationDuration: const Duration(milliseconds: 800),
//             enlargeCenterPage: false,
//             viewportFraction: 0.55,
//             enableInfiniteScroll: true,
//           ),
//         );
//       },
//     ),
//   );
// }

//   // ── HEADER ─────────────────────────────────────────────────────
//   Widget _buildHeader() {
//   return Padding(
//     padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
//     child: Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 getGreeting(),
//                 style: TextStyle(
//                   fontSize: 18,
//                   fontWeight: FontWeight.w700,
//                   color: const Color(0xFF1A1A2E),
//                 ),
//               ),
//               const SizedBox(height: 4),
//               Text(
//                 getGreetingMessage(),
//                 style: TextStyle(
//                   fontSize: 13,
//                   color: Colors.grey[600],
//                   fontWeight: FontWeight.w500,
//                 ),
//               ),
//               // const SizedBox(height: 8),
//               // const Text(
//               //   'Fresh Groceries',
//               //   style: TextStyle(
//               //     fontSize: 24,
//               //     fontWeight: FontWeight.w800,
//               //     color: Color(0xFF1A1A2E),
//               //   ),
//               // ),
//             ],
//           ),
//         ),
//         Container(
//           width: 44,
//           height: 44,
//           decoration: BoxDecoration(
//              color: Theme.of(context).cardColor,
//             shape: BoxShape.circle,
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withOpacity(0.08),
//                 blurRadius: 10,
//                 offset: const Offset(0, 4),
//               ),
//             ],
//           ),
//           child: const Icon(
//             Icons.notifications_outlined,
//             color: Color(0xFF1A1A2E),
//             size: 22,
//           ),
//         ),
//       ],
//     ),
//   );
// }

//   // ── SEARCH BAR ─────────────────────────────────────────────────
//   // Widget _buildSearchBar() {
//   //   return GestureDetector(
//   //     onTap: () => Get.toNamed('/search'),
//   //     child: Container(
//   //       height: 50,
//   //       decoration: BoxDecoration(
//   //         color: Colors.white,
//   //         borderRadius: BorderRadius.circular(14),
//   //         boxShadow: [
//   //           BoxShadow(
//   //             color: Colors.black.withOpacity(0.05),
//   //             blurRadius: 10,
//   //             offset: const Offset(0, 4),
//   //           ),
//   //         ],
//   //       ),
//   //       child: Row(
//   //         children: [
//   //           const SizedBox(width: 16),
//   //           Icon(Icons.search, color: Colors.grey[400], size: 22),
//   //           const SizedBox(width: 10),
//   //           Text(
//   //             'Search fresh products...',
//   //             style: TextStyle(color: Colors.grey[400], fontSize: 14),
//   //           ),
//   //         ],
//   //       ),
//   //     ),
//   //   );
//   // }

  

//   // ── PROMO BANNER ───────────────────────────────────────────────
//   Widget _buildPromoBanner() {
//     return Container(
//       height: 140,
//       decoration: BoxDecoration(
//         gradient: const LinearGradient(
//           colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         borderRadius: BorderRadius.circular(20),
//       ),
//       padding: const EdgeInsets.all(20),
//       child: Row(
//         children: [
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Container(
//                   padding: const EdgeInsets.symmetric(
//                       horizontal: 10, vertical: 4),
//                   decoration: BoxDecoration(
//                     color: Colors.white.withOpacity(0.2),
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                   child: const Text(
//                     '🎉 Special Offer',
//                     style: TextStyle(
//                       color: Colors.white,
//                       fontSize: 11,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 8),
//                 const Text(
//                   'Get 20% off\nyour first order!',
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontSize: 18,
//                     fontWeight: FontWeight.w800,
//                     height: 1.2,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           const Text('🛒', style: TextStyle(fontSize: 60)),
//         ],
//       ),
//     );
//   }

//   // ── QUICK STATS ────────────────────────────────────────────────
//   Widget _buildQuickStats() {
//     return GetBuilder<ProductController>(
//       builder: (ctrl) => Row(
//         children: [
//           _StatChip(
//             icon: Icons.inventory_2_outlined,
//             label: '${ctrl.allProducts.length} Items',
//             color: const Color(0xFF4CAF50),
//           ),
//           const SizedBox(width: 12),
//           _StatChip(
//             icon: Icons.local_offer_outlined,
//             label:
//                 '${ctrl.allProducts.where((p) => p.isFeatured).length} Deals',
//             color: const Color(0xFFFF7043),
//           ),
//           const SizedBox(width: 12),
//           _StatChip(
//             icon: Icons.category_outlined,
//             label: '${LocalCategories.all.length} Categories',
//             color: const Color(0xFF7C4DFF),
//           ),
//         ],
//       ),
//     );
//   }

//   // ── SECTION HEADER ─────────────────────────────────────────────
//   Widget _buildSectionHeader(
//       String title, String actionLabel, VoidCallback onAction) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Text(
//           title,
//           style: const TextStyle(
//             fontSize: 18,
//             fontWeight: FontWeight.w800,
//             color: Color(0xFF1A1A2E),
//           ),
//         ),
//         GestureDetector(
//           onTap: onAction,
//           child: Text(
//             actionLabel,
//             style: const TextStyle(
//               fontSize: 13,
//               fontWeight: FontWeight.w600,
//               color: Color(0xFF4CAF50),
//             ),
//           ),
//         ),
//       ],
//     );
//   }

  

//   // ── OFFER BANNER ───────────────────────────────────────────────
//   Widget _buildOfferBanner() {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: const Color(0xFFFFF3E0),
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: const Color(0xFFFFCC80)),
//       ),
//       child: Row(
//         children: [
//           const Text('⚡', style: TextStyle(fontSize: 32)),
//           const SizedBox(width: 12),
//           const Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   'Flash Sale Today!',
//                   style: TextStyle(
//                     fontWeight: FontWeight.w800,
//                     fontSize: 15,
//                     color: Color(0xFFE65100),
//                   ),
//                 ),
//                 SizedBox(height: 2),
//                 Text(
//                   'Up to 40% off on selected items',
//                   style: TextStyle(fontSize: 12, color: Color(0xFFBF360C)),
//                 ),
//               ],
//             ),
//           ),
//           Container(
//             padding:
//                 const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
//             decoration: BoxDecoration(
//               color: const Color(0xFFFF7043),
//               borderRadius: BorderRadius.circular(20),
//             ),
//             child: const Text(
//               'Shop Now',
//               style: TextStyle(
//                 color: Colors.white,
//                 fontSize: 12,
//                 fontWeight: FontWeight.w700,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ── STAT CHIP ───────────────────────────────────────────────────
// class _StatChip extends StatelessWidget {
//   final IconData icon;
//   final String label;
//   final Color color;

//   const _StatChip({
//     required this.icon,
//     required this.label,
//     required this.color,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Expanded(
//       child: Container(
//         padding:
//             const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(12),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.04),
//               blurRadius: 8,
//               offset: const Offset(0, 2),
//             ),
//           ],
//         ),
//         child: Row(
//           children: [
//             Icon(icon, color: color, size: 16),
//             const SizedBox(width: 6),
//             Flexible(
//               child: Text(
//                 label,
//                 style: const TextStyle(
//                     fontSize: 11, fontWeight: FontWeight.w600),
//                 overflow: TextOverflow.ellipsis,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// // ── CATEGORY CHIP ───────────────────────────────────────────────
// class _CategoryChip extends StatelessWidget {
//   final CategoryModel category;
//   final bool isSelected;
//   final VoidCallback onTap;

//   const _CategoryChip({
//     required this.category,
//     required this.isSelected,
//     required this.onTap,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap,
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 250),
//         curve: Curves.easeOut,
//         margin: const EdgeInsets.only(right: 12),
//         padding:
//             const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(22),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.05),
//               blurRadius: 8,
//               offset: const Offset(0, 4),
//             ),
//           ],
//         ),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Container(
//               width: 42,
//               height: 42,
//               decoration: BoxDecoration(
//                 color: category.bgColor,
//                 shape: BoxShape.circle,
//               ),
//               child: Center(
//                 child: Text(
//                   category.emoji,
//                   style: const TextStyle(fontSize: 20),
//                 ),
//               ),
//             ),
//             const SizedBox(height: 6),
//             Text(
//               category.name,
//               style: const TextStyle(
//                 fontWeight: FontWeight.w700,
//                 fontSize: 11,
//                 color: Color(0xFF1A1A2E),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }








import 'dart:async';
import 'dart:io';
import 'package:carousel_slider/carousel_options.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/navigation_controller.dart';
import 'package:grocery_app/controllers/product_controller.dart';
import 'package:grocery_app/core/constants/app_colors.dart';
import 'package:grocery_app/core/helpers/category_localization.dart';
import 'package:grocery_app/core/services/connectivity_service.dart';
import 'package:grocery_app/core/theme/app_bar_extension.dart';
import 'package:grocery_app/core/theme/app_colors.dart';
import 'package:grocery_app/data/models/category_model.dart';
import 'package:grocery_app/data/models/product_model.dart';
import 'package:grocery_app/modules/home/views/chat_agnet_view.dart';
import 'package:grocery_app/modules/home/widgets/local_categories.dart';
import 'package:grocery_app/modules/home/widgets/service_card.dart';
import 'package:grocery_app/shared/widgets/app_drawer.dart';
import 'package:grocery_app/shared/widgets/app_text.dart';
import 'package:grocery_app/shared/widgets/app_text_style.dart';
import 'package:grocery_app/widgets/app_search_bar.dart';
import 'package:grocery_app/widgets/product_card.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> with TickerProviderStateMixin {
  late final AnimationController _fadeCtrl;
  late final Animation<double> _fadeAnim;
  late final ScrollController _scrollCtrl;
  late final ProductController _productCtrl;
  StreamSubscription<int>? _scrollTopSub;

  // ── SEARCH STATE ──────────────────────────────────
  final TextEditingController _searchTextCtrl = TextEditingController();
  List<ProductModel> _searchResults = [];
  bool _isSearching = false;
  bool _searchLoading = false;
  bool _servicesExpanded = false;

  @override
  void initState() {
    super.initState();
    _productCtrl = Get.find<ProductController>();

    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _fadeCtrl.forward();

    _scrollCtrl = ScrollController();
    _scrollCtrl.addListener(_onScroll);
    _scrollTopSub =
        Get.find<NavigationController>().scrollToTopTrigger.listen((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          0,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _onScroll() {
    if (_scrollCtrl.position.pixels >=
        _scrollCtrl.position.maxScrollExtent * 0.8) {
      _productCtrl.loadMore();
    }
  }

  String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) {
      return "good_morning".tr;
    } else if (hour >= 12 && hour < 17) {
      return "good_afternoon".tr;
    } else if (hour >= 17 && hour < 21) {
      return "good_evening".tr;
    } else {
      return "good_night".tr;
    }
  }

  String getGreetingMessage() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) {
      return 'greeting_morning_message'.tr;
    } else if (hour >= 12 && hour < 17) {
      return 'greeting_afternoon_message'.tr;
    } else if (hour >= 17 && hour < 21) {
      return 'greeting_evening_message'.tr;
    } else {
      return 'greeting_night_message'.tr;
    }
  }

  Future<void> _onSearchChanged(String query) async {
    final q = query.trim();

    if (q.isEmpty) {
      setState(() {
        _isSearching = false;
        _searchResults = [];
        _searchLoading = false;
      });
      return;
    }

    setState(() {
      _isSearching = true;
      _searchLoading = true;
      _searchResults = [];
    });

    try {
      List<ProductModel> results;

      if (Get.find<ConnectivityService>().isOnline.value) {
        results = await _productCtrl.searchFromAppwrite(q);
      } else {
        final lower = q.toLowerCase();
        results = _productCtrl.allProducts.where((p) =>
            p.name.toLowerCase().contains(lower) ||
            p.description.toLowerCase().contains(lower)).toList();
      }

      final lower = q.toLowerCase();
      results.sort((a, b) {
        final aName = a.name.toLowerCase();
        final bName = b.name.toLowerCase();
        if (aName == lower && bName != lower) return -1;
        if (bName == lower && aName != lower) return 1;
        if (aName.startsWith(lower) && !bName.startsWith(lower)) return -1;
        if (bName.startsWith(lower) && !aName.startsWith(lower)) return 1;
        return aName.compareTo(bName);
      });

      setState(() {
        _searchResults = results;
        _searchLoading = false;
      });
    } catch (e) {
      setState(() => _searchLoading = false);
    }
  }

  void _clearSearch() {
    _searchTextCtrl.clear();
    setState(() {
      _isSearching = false;
      _searchResults = [];
    });
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    _scrollCtrl.dispose();
    _searchTextCtrl.dispose();
    _scrollTopSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        forceMaterialTransparency: true,
        elevation: 0,
        systemOverlayStyle: context.statusBarStyle,
        title: Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'assets/images/App_logo.png',
                height: 30,
                width: 30,
              ),
              const SizedBox(width: 4),
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: 'rocery',
                      style: AppTextStyles.large.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                    TextSpan(
                      text: 'Ghar',
                      style: AppTextStyles.large.copyWith(
                        color: AppColors.secondary,
                      ),
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
        centerTitle: true,
      ),
      drawer: const AppDrawer(),
      onDrawerChanged: (isOpened) {
        if (isOpened) {
          FocusManager.instance.primaryFocus?.unfocus();
        }
      },
      body: Column(
        children: [
          _buildOfflineBanner(),
          Expanded(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: RefreshIndicator(
                color: AppColors.primary,
                onRefresh: () => _productCtrl.loadInitial(),
                child: SingleChildScrollView(
                  controller: _scrollCtrl,
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(),
                      const SizedBox(height: 20),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: AppSearchBar(
                          hintText: 'search_hint'.tr,
                          controller: _searchTextCtrl,
                          onChanged: _onSearchChanged,
                        ),
                      ),
                      const SizedBox(height: 20),
                      if (_isSearching)
                        _buildSearchResults()
                      else
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _sectionContent(
                                  child: _buildSectionHeader(
                                    'categories'.tr,
                                    'see_all'.tr,
                                    () => Get.toNamed('/all-categories'),
                                  ),
                                ),
                                const SizedBox(height: 16),
                              ],
                            ),
                            // _buildCategoryList(),
                            // const SizedBox(height: 28),
                            // Padding(
                            //   padding: const EdgeInsets.symmetric(horizontal: 20),
                            //   child: _buildSectionHeader(
                            //     'popular_products'.tr,
                            //     'see_all'.tr,
                            //     () => Get.toNamed('/featured-products'),
                            //   ),
                            // ),
 _buildCategoryList(),

const SizedBox(height: 20),

_buildEverydayServices(),

const SizedBox(height: 28),

_sectionContent(
  child: _buildSectionHeader(
    'popular_products'.tr,
    'see_all'.tr,
    () => Get.toNamed('/featured-products'),
  ),
),
                            const SizedBox(height: 16),
                            _buildPopularProducts(),
                            const SizedBox(height: 28),
                            _sectionContent(
                              child: _buildSectionHeader(
                                'all_products'.tr,
                                'see_all'.tr,
                                () => Get.toNamed('/all-products'),
                              ),
                            ),
                            const SizedBox(height: 16),
                            _buildAllProductsGrid(),
                            _buildLoadMoreIndicator(),
                          ],
                        ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 60),
        child: FloatingActionButton(
          onPressed: () => Get.to(
            () => const VoiceAgentView(),
            transition: Transition.downToUp,
            duration: const Duration(milliseconds: 300),
          ),
          backgroundColor: AppColors.primary,
          elevation: 6,
          child: const Text(
            '🤖',
            style: TextStyle(fontSize: 24),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchResults() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: _searchLoading
                      ? Row(
                          children: [
                            const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(width: 8),
                           AppText(
  'searching_all_products'.tr,
  isCaption: true,
),
],
)
: AppText(
  _searchResults.length == 1
      ? '${_searchResults.length} ${'search_result_singular'.tr} "${_searchTextCtrl.text.trim()}"'
      : '${_searchResults.length} ${'search_result_plural'.tr} "${_searchTextCtrl.text.trim()}"',
  isCaption: true,
  fontWeight: FontWeight.w600,
),
                ),
                GestureDetector(
                  onTap: _clearSearch,
                  child: Container(
                    margin: const EdgeInsets.only(left: 8),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFEBEE),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.close_rounded,
                          size: 12,
                          color: Color(0xFFE53935),
                        ),
                        const SizedBox(width: 4),
                        AppText(
                          'clear'.tr,
                          isCaption: true,
                          color: const Color(0xFFE53935),
                          fontWeight: FontWeight.w600,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_searchLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: CircularProgressIndicator(
                  color: AppColors.primary,
                ),
              ),
            )
          else if (_searchResults.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 30),
              child: Center(
                child: Column(
                  children: [
                    const Text('😔', style: TextStyle(fontSize: 48)),
                    const SizedBox(height: 12),
                    AppText(
                      'No products found for "${_searchTextCtrl.text.trim()}"',
                      isBody: true,
                      color: Colors.grey,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.75,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
              ),
              itemCount: _searchResults.length,
              itemBuilder: (_, i) =>
                  VerticalProductCard(product: _searchResults[i]),
            ),
        ],
      ),
    );
  }

  Widget _buildOfflineBanner() {
    return Obx(() {
      final online = Get.find<ConnectivityService>().isOnline.value;
      if (online) return const SizedBox.shrink();
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 10),
        color: const Color(0xFFFF9800),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off, color: Colors.white, size: 16),
            const SizedBox(width: 8),
            AppText(
              'offline_cached'.tr,
              isCaption: true,
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ],
        ),
      );
    });
  }

  Widget _buildLoadMoreIndicator() {
    return GetBuilder<ProductController>(
      builder: (ctrl) {
        if (ctrl.isLoadingMore) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Column(
              children: [
                const SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(
                    color: AppColors.primary,
                    strokeWidth: 2.5,
                  ),
                ),
                const SizedBox(height: 10),
                AppText(
                  "loading_more_products".tr,
                  isCaption: true,
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ],
            ),
          );
        }

        if (!ctrl.hasMore && ctrl.allProducts.isNotEmpty) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 40,
                  height: 1,
                  color: Colors.grey.shade300,
                ),
                const SizedBox(width: 10),
                AppText(
                  "${ctrl.allProducts.length} ${"all_products_loaded".tr}",
                  isCaption: true,
                  color: Colors.grey.shade400,
                  fontWeight: FontWeight.w500,
                ),
                const SizedBox(width: 10),
                Container(
                  width: 40,
                  height: 1,
                  color: Colors.grey.shade300,
                ),
              ],
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildCategoryList() {
    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(left: 20),
        physics: const BouncingScrollPhysics(),
        itemCount: LocalCategories.all.length,
        itemBuilder: (context, index) {
          final cat = LocalCategories.all[index];
          return _CategoryChip(
            category: cat,
            isSelected: false,
            onTap: () => Get.toNamed(
              '/category-items',
              arguments: cat,
            ),
          );
        },
      ),
    );
  }

  Widget _buildAllProductsGrid() {
    return GetBuilder<ProductController>(
      builder: (ctrl) {
        if (ctrl.isLoading && ctrl.allProducts.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(40),
              child: CircularProgressIndicator(
                color: AppColors.primary,
              ),
            ),
          );
        }

        if (ctrl.displayProducts.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(40),
              child: Column(
                children: [
                  const Text('😔', style: TextStyle(fontSize: 48)),
                  const SizedBox(height: 12),
                  AppText(
                    "no_products".tr,
                    isBody: true,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: _productCtrl.loadInitial,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 10),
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
                ],
              ),
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.75,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
            ),
            itemCount: ctrl.displayProducts.length,
            itemBuilder: (_, i) =>
                VerticalProductCard(product: ctrl.displayProducts[i]),
          ),
        );
      },
    );
  }

  Widget _buildPopularProducts() {
  return SizedBox(
    height: 260,
    child: GetBuilder<ProductController>(
      builder: (ctrl) {
        final featured = ctrl.allFeaturedProducts.isNotEmpty
            ? ctrl.allFeaturedProducts
            : ctrl.allProducts.where((p) => p.isFeatured).toList();

        if (featured.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(
              color: AppColors.primary,
            ),
          );
        }

        return CarouselSlider.builder(
          itemCount: featured.length,
          itemBuilder: (context, index, realIndex) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: ProductCard(
                product: featured[index],
              ),
            );
          },
          options: CarouselOptions(
            height: 260,
            autoPlay: true,
           
            autoPlayInterval: const Duration(seconds: 3),
            autoPlayAnimationDuration:
                const Duration(milliseconds: 800),
            enlargeCenterPage: false,

            // Slightly wider card than current implementation
            viewportFraction: 0.60,

            // Important
            padEnds: true,

            enableInfiniteScroll: true,
          ),
        );
      },
    ),
  );
}

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  getGreeting(),
                  isHeading: true,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
                const SizedBox(height: 4),
                AppText(
                  getGreetingMessage(),
                  isCaption: true,
                  color: Colors.grey[600],
                ),
              ],
            ),
          ),
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child:  Icon(
              Icons.notifications_outlined,
              color: Theme.of(context).colorScheme.onSurface,
              size: 22,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionContent({
  required Widget child,
}) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: child,
  );
}

  Widget _buildSectionHeader(
      String title, String actionLabel, VoidCallback onAction) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        AppText(
          title,
          isTitle: true,
          color: Theme.of(context).colorScheme.onSurface,
        ),
        GestureDetector(
          onTap: onAction,
          child: AppText(
            actionLabel,
            isButton: true,
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }
Widget _buildEverydayServices() {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Column(
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () {
            setState(() {
              _servicesExpanded = !_servicesExpanded;
            });
          },
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: .12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.grid_view_rounded,
                    color: AppColors.primary,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(
                        'everyday_services_title'.tr,
                        isTitle: true,
                      ),
                      const SizedBox(height: 2),
                      AppText(
                        'everyday_services_subtitle'.tr,
                        isCaption: true,
                        color: Colors.grey,
                      ),
                    ],
                  ),
                ),

                AnimatedRotation(
                  turns: _servicesExpanded ? .5 : 0,
                  duration: const Duration(milliseconds: 250),
                  child: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface,
                  ),
                ),
              ],
            ),
          ),
        ),

        AnimatedSize(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          child: _servicesExpanded
              ? Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: _buildServiceCards(),
                )
              : const SizedBox.shrink(),
        ),
      ],
    ),
  );
}

Widget _buildServiceCards() {
  return Row(
    children: [
      Expanded(
        child: _serviceCard(
          icon: Icons.local_fire_department_rounded,
          title: 'service_cylinder_title'.tr,
          subtitle: 'service_cylinder_subtitle'.tr,
          onTap: () {
            Get.toNamed('/cylinder-refill');
          },
        ),
      ),

      const SizedBox(width: 12),

      Expanded(
        child: _serviceCard(
          icon: Icons.print_rounded,
          title: 'service_photocopy_title'.tr,
          subtitle: 'service_photocopy_subtitle'.tr,
          onTap: () {
            Get.toNamed('/photocopy');
          },
        ),
      ),
    ],
  );
}

Widget _serviceCard({
  required IconData icon,
  required String title,
  required String subtitle,
  required VoidCallback onTap,
}) {
  final theme = Theme.of(context);
  
  return GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: .08),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: .12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: AppColors.primary,
            ),
          ),

          const SizedBox(height: 12),

          AppText(
            title,
            isBody: true,
            fontWeight: FontWeight.w700,
          ),

          const SizedBox(height: 3),

          AppText(
            subtitle,
            isCaption: true,
            color: Colors.grey,
          ),

          const SizedBox(height: 8),

          Row(
            children: [
              AppText(
                'service_order_now'.tr,
                isCaption: true,
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
              const SizedBox(width: 3),
              const Icon(
                Icons.arrow_forward_rounded,
                size: 15,
                color: AppColors.primary,
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
}

// ── CATEGORY CHIP ───────────────────────────────────────────────
class _CategoryChip extends StatelessWidget {
  final CategoryModel category;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: category.bgColor,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  category.emoji,
                  style: const TextStyle(fontSize: 20),
                ),
              ),
            ),
            const SizedBox(height: 6),
            AppText(
              CategoryLocalization.getName(category.id),isCaption: true,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ],
        ),
      ),
    );
  }
}