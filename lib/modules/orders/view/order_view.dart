import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/cart_controller.dart';
import 'package:grocery_app/controllers/language_controller.dart';
import 'package:grocery_app/controllers/order_controller.dart';
import 'package:grocery_app/controllers/product_controller.dart';
import 'package:grocery_app/core/constants/app_colors.dart';
import 'package:grocery_app/core/constants/widgetHelpers.dart';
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

class _OrderCard extends StatefulWidget {
  final OrderModel order;
  final OrderController controller;

  const _OrderCard({
    required this.order,
    required this.controller,
  });

  @override
  State<_OrderCard> createState() => _OrderCardState();
}

class _OrderCardState extends State<_OrderCard> {
  bool _adding = false;

  OrderModel get order => widget.order;
  OrderController get controller => widget.controller;

  // ── Helper: find current product by id ─────────────────
  ProductModel? _findProduct(String id) {
    final ctrl = Get.find<ProductController>();
    try {
      return ctrl.allProducts.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  // ── Check if reorder should be shown ───────────────────
  bool get _canReorder =>
      order.status == OrderStatus.delivered ||
      order.status == OrderStatus.cancelled;

  // ── Reorder logic ──────────────────────────────────────
  Future<void> _reorder() async {
    if (_adding) return;
    setState(() => _adding = true);

    final cartCtrl = Get.find<CartController>();

    int added = 0;
    int skipped = 0;

    for (final item in order.items) {
      final product = _findProduct(item.productId);

      // Skip if product no longer exists or is out of stock
      if (product == null || product.stock <= 0) {
        skipped++;
        continue;
      }

      cartCtrl.addToCart(product: product, quantity: item.quantity);
      added++;
    }

    setState(() => _adding = false);

    if (added == 0) {
      WidgetHelpers.errorSnackbar(
        'error'.tr,
        skipped > 0 ? 'items_unavailable'.tr : 'reorder_failed'.tr,
      );
      return;
    }

    // Success — show message + jump to navigation shell
    final msg = skipped > 0
        ? '$added ${'items_added'.tr} • $skipped ${'unavailable'.tr}'
        : '$added ${'items_added'.tr}';

    WidgetHelpers.successSnackbar('added_to_cart'.tr, msg);

    // Return user to home tab (they'll see cart badge update)
    Get.until((route) => Get.currentRoute == '/navigation');
  }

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
          // ── ORDER HEADER (unchanged) ─────────────────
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
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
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

          // ── ORDER ITEMS (unchanged) ──────────────────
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
                          child: Text(
                            '🛒',
                            style: TextStyle(fontSize: 24),
                          ),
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

          // ── ORDER FOOTER (modified) ──────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              children: [
                Row(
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

                // ── REORDER BUTTON (only for delivered/cancelled) ──
                if (_canReorder) ...[
                  const SizedBox(height: 14),
                  GestureDetector(
                    onTap: _adding ? null : _reorder,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: double.infinity,
                      height: 48,
                      decoration: BoxDecoration(
                        gradient: _adding
                            ? null
                            : LinearGradient(
                                colors: [
                                  AppColors.primary,
                                  AppColors.success,
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                        color: _adding ? Colors.grey.shade300 : null,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: _adding
                            ? []
                            : [
                                BoxShadow(
                                  color: AppColors.primary
                                      .withOpacity(0.3),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                      ),
                      child: Center(
                        child: _adding
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.5,
                                ),
                              )
                            : Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.replay_rounded,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 8),
                                  AppText(
                                    'reorder'.tr,
                                    isButton: true,
                                    color: Colors.white,
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
                ],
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