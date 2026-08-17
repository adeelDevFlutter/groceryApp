// // lib/modules/orders/views/orders_view.dart
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/controllers/order_controller.dart';
// import 'package:grocery_app/core/helpers/appwrite_helper.dart';
// import 'package:grocery_app/data/models/order_model.dart';
// import 'package:grocery_app/widgets/appBackButton.dart';

// class OrdersView extends StatefulWidget {
//   const OrdersView({super.key});

//   @override
//   State<OrdersView> createState() => _OrdersViewState();
// }

// class _OrdersViewState extends State<OrdersView> {
//   late final OrderController controller;

//   @override
//   void initState() {
//     super.initState();
//     // ✅ OrderBinding already registered it — just find it
//     controller = Get.find<OrderController>();
//     // Reload every time screen opens
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       controller.loadOrders();
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF2F5F0),
//       appBar: AppBar(
//          backgroundColor: Colors.transparent,
//       forceMaterialTransparency: true,
//       elevation: 0,
//       systemOverlayStyle: const SystemUiOverlayStyle(
//         statusBarColor: Colors.transparent,
//         statusBarIconBrightness: Brightness.dark,),
//         centerTitle: true,
//         leading: AppBackButton(),
//         title: const Text(
//           'My Orders',
//           style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E)),
//         ),
       
//         iconTheme: const IconThemeData(color: Color(0xFF1A1A2E)),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.refresh, color: Color(0xFF4CAF50)),
//             onPressed: controller.loadOrders,
//           ),
//         ],
//       ),
//       body: GetBuilder<OrderController>(
//         builder: (ctrl) {
//           if (ctrl.isLoading) {
//             return const Center(
//               child: CircularProgressIndicator(color: Color(0xFF4CAF50)),
//             );
//           }

//           if (ctrl.orders.isEmpty) {
//             return Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   const Text('🛍️', style: TextStyle(fontSize: 64)),
//                   const SizedBox(height: 16),
//                   const Text(
//                     'No orders yet',
//                     style: TextStyle(
//                         fontSize: 20, fontWeight: FontWeight.bold,
//                         color: Color(0xFF1A1A2E)),
//                   ),
//                   const SizedBox(height: 8),
//                   const Text(
//                     'Your placed orders will appear here',
//                     style: TextStyle(color: Colors.grey),
//                   ),
//                   const SizedBox(height: 24),
//                   ElevatedButton(
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: const Color(0xFF4CAF50),
//                       shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(16)),
//                       padding: const EdgeInsets.symmetric(
//                           horizontal: 32, vertical: 14),
//                     ),
//                     onPressed: () => Get.back(),
//                     child: const Text('Start Shopping',
//                         style: TextStyle(color: Colors.white,
//                             fontWeight: FontWeight.bold)),
//                   ),
//                 ],
//               ),
//             );
//           }

//           return RefreshIndicator(
//             color: const Color(0xFF4CAF50),
//             onRefresh: ctrl.loadOrders,   // pull-to-refresh
//             child: ListView.builder(
//               padding: const EdgeInsets.all(16),
//               itemCount: ctrl.orders.length,
//               itemBuilder: (_, i) => _OrderCard(
//                 order: ctrl.orders[i],
//                 controller: ctrl,
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
// }

// class _OrderCard extends StatelessWidget {
//   final OrderModel order;
//   final OrderController controller;

//   const _OrderCard({required this.order, required this.controller});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(24),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 12,
//           ),
//         ],
//       ),
//       child: Column(
//         children: [
//           // ── ORDER HEADER ─────────────────────────────
//           Padding(
//             padding: const EdgeInsets.all(16),
//             child: Row(
//               children: [
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         'Order #${order.id.substring(order.id.length - 8).toUpperCase()}',
//                         style: const TextStyle(
//                           fontWeight: FontWeight.bold,
//                           fontSize: 15,
//                         ),
//                       ),
//                       const SizedBox(height: 4),
//                       Text(
//                         _formatDate(order.createdAt),
//                         style: const TextStyle(
//                             color: Colors.grey, fontSize: 12),
//                       ),
//                     ],
//                   ),
//                 ),
//                 // Status badge
//                 Container(
//                   padding: const EdgeInsets.symmetric(
//                       horizontal: 12, vertical: 6),
//                   decoration: BoxDecoration(
//                     color: controller
//                         .statusColor(order.status)
//                         .withOpacity(0.12),
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                   child: Text(
//                     controller.statusLabel(order.status),
//                     style: TextStyle(
//                       color: controller.statusColor(order.status),
//                       fontWeight: FontWeight.w700,
//                       fontSize: 12,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),

//           const Divider(height: 1),

//           // ── ORDER ITEMS ───────────────────────────────
//           ...order.items.map(
//             (item) => Padding(
//               padding: const EdgeInsets.symmetric(
//                   horizontal: 16, vertical: 10),
//               child: Row(
//                 children: [
//                   ClipRRect(
//                     borderRadius: BorderRadius.circular(12),
//                     child: Image.network(
//                       AppwriteHelper.getImageUrl(item.imageId),
//                       width: 56,
//                       height: 56,
//                       fit: BoxFit.cover,
//                       errorBuilder: (_, __, ___) => Container(
//                         width: 56,
//                         height: 56,
//                         color: const Color(0xFFE8F5E9),
//                         child: const Center(
//                             child: Text('🛒',
//                                 style: TextStyle(fontSize: 24))),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 12),
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           item.productName,
//                           style: const TextStyle(
//                               fontWeight: FontWeight.w600),
//                         ),
//                         Text(
//                           'x${item.quantity}  ·  Rs ${item.subtotal.toStringAsFixed(0)}',
//                           style: const TextStyle(
//                               color: Colors.grey, fontSize: 13),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),

//           const Divider(height: 1),

//           // ── ORDER FOOTER ──────────────────────────────
//           Padding(
//             padding: const EdgeInsets.all(16),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(
//                   '${order.totalItems} item${order.totalItems != 1 ? 's' : ''}',
//                   style: const TextStyle(color: Colors.grey),
//                 ),
//                 Text(
//                   'Total: Rs ${order.totalAmount.toStringAsFixed(0)}',
//                   style: const TextStyle(
//                     fontWeight: FontWeight.bold,
//                     fontSize: 16,
//                     color: Color(0xFF4CAF50),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   String _formatDate(DateTime d) =>
//       '${d.day} ${_month(d.month)} ${d.year}  ${d.hour}:${d.minute.toString().padLeft(2, '0')}';

//   String _month(int m) => [
//         '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
//         'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
//       ][m];
// }




// lib/modules/orders/views/orders_view.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/language_controller.dart';
import 'package:grocery_app/controllers/order_controller.dart';
import 'package:grocery_app/controllers/product_controller.dart';
import 'package:grocery_app/core/constants/app_colors.dart';
import 'package:grocery_app/core/helpers/appwrite_helper.dart';
import 'package:grocery_app/core/theme/app_bar_extension.dart';
import 'package:grocery_app/core/theme/app_colors.dart';
import 'package:grocery_app/data/models/order_model.dart';
import 'package:grocery_app/data/models/product_model.dart';
import 'package:grocery_app/shared/widgets/app_text.dart';
import 'package:grocery_app/widgets/appBackButton.dart';

class OrdersView extends StatefulWidget {
  const OrdersView({super.key});

  @override
  State<OrdersView> createState() => _OrdersViewState();
}

class _OrdersViewState extends State<OrdersView> {
  late final OrderController controller;
  final productController = Get.find<ProductController>();

  dynamic productForItem(dynamic item) {
    return productController.allProducts.firstWhereOrNull(
      (p) => p.id == item.productId,
    );
  }

  @override
  void initState() {
    super.initState();
    controller = Get.find<OrderController>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.loadOrders();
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
        centerTitle: true,
        leading: const AppBackButton(),
        title: AppText(
          'orders'.tr,
          isTitle: true,
          color: theme.colorScheme.onSurface,
        ),
        iconTheme: IconThemeData(color: theme.colorScheme.onSurface),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: AppColors.primary),
            onPressed: controller.loadOrders,
          ),
        ],
      ),
      body: GetBuilder<OrderController>(
        builder: (ctrl) {
          if (ctrl.isLoading) {
            return Center(
              child: CircularProgressIndicator(
                color: AppColors.primary,
              ),
            );
          }

          if (ctrl.orders.isEmpty) {
            return _buildEmptyState(context);
          }

          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: ctrl.loadOrders,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: ctrl.orders.length,
              itemBuilder: (_, i) => _OrderCard(
                order: ctrl.orders[i],
                controller: ctrl,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🛍️', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          AppText(
            'No orders yet',
            isHeading: true,
            color: theme.colorScheme.onSurface,
          ),
          const SizedBox(height: 8),
          AppText(
            'Your placed orders will appear here',
            isBody: true,
            color: Colors.grey,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.symmetric(
                  horizontal: 32, vertical: 14),
            ),
            onPressed: () => Get.back(),
            child: AppText(
              'Start Shopping',
              isButton: true,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final OrderModel order;
  final OrderController controller;
  ProductModel? _findProduct(String id) {
  final controller = Get.find<ProductController>();

  try {
    return controller.allProducts.firstWhere((p) => p.id == id);
  } catch (_) {
    return null;
  }
}

  const _OrderCard({required this.order, required this.controller});

  @override
  Widget build(BuildContext context) {
    final isUrdu = Get.find<LanguageController>().isUrdu.value;
    final theme = Theme.of(context);
    
    

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
          ),
        ],
      ),
      child: Column(
        children: [
          // ── ORDER HEADER ─────────────────────────────
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(
                        'Order #${order.id.substring(order.id.length - 8).toUpperCase()}',
                        isBody: true,
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onSurface,
                      ),
                      const SizedBox(height: 4),
                      AppText(
                        _formatDate(order.createdAt),
                        isCaption: true,
                        color: Colors.grey,
                      ),
                    ],
                  ),
                ),
                // Status badge
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: controller
                        .statusColor(order.status)
                        .withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: AppText(
                    controller.statusLabel(order.status),
                    isCaption: true,
                    fontWeight: FontWeight.w700,
                    color: controller.statusColor(order.status),
                  ),
                ),
              ],
            ),
          ),

          // ── ORDER ITEMS (No divider) ──────────────────
          ...order.items.map((item) {
            final product = _findProduct(item.productId);

           
            

            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      AppwriteHelper.getImageUrl(item.imageId),
                      width: 56,
                      height: 56,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 56,
                        height: 56,
                        color: AppColors.primary.withOpacity(0.1),
                        child: const Center(
                          child: Text('🛒', style: TextStyle(fontSize: 24)),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        
                        AppText(
                          product?.displayName(isUrdu) ?? item.productName,
                          isBody: true,
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.onSurface,
                        ),
                        AppText(
                          'x${item.quantity}  ·  Rs ${item.subtotal.toStringAsFixed(0)}',
                          isCaption: true,
                          color: Colors.grey,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),

          // ── ORDER FOOTER (No divider) ──────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                AppText(
                  '${order.totalItems} item${order.totalItems != 1 ? 's' : ''}',
                  isCaption: true,
                  color: Colors.grey,
                ),
                AppText(
                  'Total: Rs ${order.totalAmount.toStringAsFixed(0)}',
                  isTitle: true,
                  color: AppColors.primary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime d) =>
      '${d.day} ${_month(d.month)} ${d.year}  ${d.hour}:${d.minute.toString().padLeft(2, '0')}';

  String _month(int m) => [
        '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ][m];
}