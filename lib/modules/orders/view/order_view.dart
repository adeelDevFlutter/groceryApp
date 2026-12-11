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
import 'package:grocery_app/modules/orders/widgets/order_tracking_timeline.dart';
import 'package:grocery_app/modules/product/widgets/app_network_image.dart';
import 'package:grocery_app/data/reposetories/product_repository.dart';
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

  // ── FIX 23 (muse branch): LIVE product images ─────────────
  // Order items mein save hua imageId order banne waqt ka
  // snapshot hota hai — brand swap (Dec 5) ke baad purane
  // imageId wali files bucket se delete ho chuki hain (live
  // check: Banana/Potato ke purane imageId 404 dete hain), is
  // liye purane orders ki image saved imageId se nahi aati.
  // Yahan saare dikhai dene wale orders ke products EK query
  // mein taaze laate hain (getProductsByIds, free tier) aur
  // image hamesha LIVE product se pehle lete hain.
  final Map<String, ProductModel> _liveProducts = {};
  final Set<String> _liveRequestedIds = {};
  bool _liveFetching = false;

  Future<void> _ensureLiveProducts(List<OrderModel> orders) async {
    if (_liveFetching) return;

    final ids = <String>{};
    for (final o in orders) {
      for (final item in o.items) {
        final id = item.productId.trim();
        if (id.isEmpty) continue;
        if (_liveProducts.containsKey(id)) continue;
        if (_liveRequestedIds.contains(id)) continue;
        ids.add(id);
      }
    }
    if (ids.isEmpty) return;

    _liveRequestedIds.addAll(ids);
    _liveFetching = true;
    try {
      final fresh = await Get.find<ProductRepository>()
          .getProductsByIds(ids.toList());
      if (!mounted) return;
      setState(() {
        for (final p in fresh) {
          _liveProducts[p.id] = p;
        }
      });
    } catch (e) {
      debugPrint('❌ Order history live images error: $e');
    } finally {
      _liveFetching = false;
    }
  }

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

          // FIX 23: history khulte hi saare items ke products
          // EK query mein taaze lao (live image ke liye).
          _ensureLiveProducts(ctrl.orders);

          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: ctrl.loadOrders,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: ctrl.orders.length,
              itemBuilder: (_, i) => _OrderCard(
                order: ctrl.orders[i],
                controller: ctrl,
                liveProducts: _liveProducts,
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
              backgroundColor: AppColors.primaryButton,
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

  /// FIX 23: Appwrite se taaze laaye gaye products (live imageId
  /// ke liye) — parent OrdersView EK query mein bharta hai.
  final Map<String, ProductModel> liveProducts;

  const _OrderCard({
    required this.order,
    required this.controller,
    this.liveProducts = const {},
  });

  @override
  State<_OrderCard> createState() => _OrderCardState();
}

class _OrderCardState extends State<_OrderCard> {
  bool _adding = false;
  bool _cancelling = false;

  // TRACKING (muse branch): timeline khula hai ya band.
  bool _showTracking = false;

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
  //
  // FIX (muse branch, Reorder bug): pehle _findProduct() sirf
  // ProductController.allProducts (locally loaded, 10-by-10
  // pagination) mein dhoondhta tha — jo product local list mein
  // loaded nahi tha wo `null` milta tha aur _reorder() usko
  // khamoshi se skip kar deta tha (sirf count badhta tha, naam
  // nahi batata tha). Aadi ke test mein 5 items mein se 2 isi
  // liye ghaib ho gaye thay.
  //
  // Ab: pehle local mein dhoondho, jo na mile unko Appwrite se
  // EK hi query mein lao (getProductsByIds — poore order ke liye
  // aik query, free tier ke liye). Jo phir bhi na mile ya stock 0
  // ho, usko skip karo lekin NAAM ke saath batao — khamoshi se
  // item ghayab karna band. Stock quantity se kam ho to jitna
  // dastiyab hai utna add karo aur batao.
  Future<void> _reorder() async {
    if (_adding) return;
    setState(() => _adding = true);

    final cartCtrl = Get.find<CartController>();
    final isUrdu = Get.find<LanguageController>().isUrdu.value;

    int added = 0;

    // Skipped / kam quantity wale items — NAAM ke saath, taaki
    // user ko pata chale ke kya hua (sirf count nahi).
    final List<String> skipped = [];
    final List<String> partial = [];

    // ── 1) Local list mein dhoondho ──
    final Map<String, ProductModel> found = {};
    final List<String> missingIds = [];

    for (final item in order.items) {
      final product = _findProduct(item.productId);
      if (product != null) {
        found[item.productId] = product;
      } else {
        missingIds.add(item.productId);
      }
    }

    // ── 2) Jo local mein nahi — Appwrite se fresh lao ──
    // getProductsByIds: ek query mein saare missing ids, fresh
    // price/stock ke saath. Na mile to [] — caller usko "nahi
    // mila" samjhe, "product maujood nahi" nahi.
    if (missingIds.isNotEmpty) {
      try {
        final fresh = await Get.find<ProductRepository>()
            .getProductsByIds(missingIds);
        for (final p in fresh) {
          found[p.id] = p;
        }
      } catch (e) {
        debugPrint('❌ Reorder fresh fetch error: $e');
      }
    }

    // ── 3) Har item add karo, naam ke saath report karo ──
    for (final item in order.items) {
      // Naam hamesha order ke saved data se lo (ID se nahi) —
      // product Appwrite se bhi na mile to bhi naam dikhe.
      final name = item.displayName(isUrdu).trim().isNotEmpty
          ? item.displayName(isUrdu)
          : item.productId;

      final product = found[item.productId];

      // Product kahin bhi nahi mila (delete ho gaya / ID ghalat).
      if (product == null) {
        skipped.add('$name — ${'reorder_not_found'.tr}');
        continue;
      }

      // Stock khatm ya product band.
      if (!product.isAvailable || product.stock <= 0) {
        skipped.add('$name — ${'reorder_out_of_stock'.tr}');
        continue;
      }

      // Cart mein pehle se kitna hai — us se zyada add nahi ho
      // sakta (CartController.addToCart stock se zyada par rok
      // deta hai, is liye pehle se hisab karo).
      final alreadyInCart = cartCtrl.cartItems
          .where((e) => e.product.id == product.id)
          .fold<int>(0, (sum, e) => sum + e.quantity);
      final canAdd = product.stock - alreadyInCart;

      if (canAdd <= 0) {
        skipped.add('$name — ${'reorder_out_of_stock'.tr}');
        continue;
      }

      // Stock chahiye se kam ho to jitna hai utna add karo aur
      // batao — khamoshi se kam mat karo, skip bhi mat karo.
      if (canAdd < item.quantity) {
        cartCtrl.addToCart(product: product, quantity: canAdd);
        added++;
        partial.add(
          '$name — ${'reorder_only_available'.tr.replaceFirst('{count}', '$canAdd')}',
        );
        continue;
      }

      cartCtrl.addToCart(product: product, quantity: item.quantity);
      added++;
    }

    setState(() => _adding = false);

    // ── 4) User ko batao — naam ke saath, sirf count nahi ──
    final notes = [...skipped, ...partial];

    if (added == 0) {
      WidgetHelpers.errorSnackbar(
        'error'.tr,
        notes.isNotEmpty ? notes.join('\n') : 'reorder_failed'.tr,
      );
      return;
    }

    // Success — show message + jump to navigation shell
    final msg = notes.isEmpty
        ? '$added ${'items_added'.tr}'
        : '$added ${'items_added'.tr}\n${notes.join('\n')}';

    WidgetHelpers.successSnackbar('added_to_cart'.tr, msg);

    // Return user to home tab (they'll see cart badge update)
    Get.until((route) => Get.currentRoute == '/navigation');
  }

  // ── CANCEL CONFIRM DIALOG (muse branch) ────────────
  Future<void> _confirmCancel(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: AppText(
          'cancel_order'.tr,
          isTitle: true,
          color: Theme.of(ctx).colorScheme.onSurface,
        ),
        content: AppText(
          'cancel_order_msg'.tr,
          isBody: true,
          color: Theme.of(ctx).colorScheme.onSurface,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: AppText(
              'keep_order'.tr,
              isButton: true,
              color: AppColors.primary,
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: AppText(
              'cancel_order'.tr,
              isButton: true,
              color: AppColors.error,
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _cancelling = true);
    await controller.cancelOrder(order);
    if (mounted) setState(() => _cancelling = false);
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

          // ── ORDER ITEMS ──────────────────────────────
          //
          // FIX 22 (muse branch): har item ki pehchan pehli
          // nazar mein — saaf image, saaf naam, rate aur
          // quantity. Pehle yahan raw Image.network tha (koi
          // shimmer nahi, 404/khaali imageId par sirf 🛒 emoji)
          // aur sirf subtotal dikhta tha — is liye Aadi ko
          // image nazar hi nahi aati thi, khaas taur par purane
          // orders mein jin ke items mein imageId save hi nahi
          // hua tha. Ab: app ka standard AppNetworkImage
          // (cart/product card wala hi — shimmer + retry),
          // imageId pehle order ke saved data se, na mile to
          // locally loaded product se (koi extra Appwrite
          // query nahi, free tier), aur dono mein na ho to
          // neutral placeholder (toota icon nahi).
          ...order.items.map((item) {
            final product = _findProduct(item.productId);

            // Naam: pehle order ke saved data se (Urdu mode
            // mein Urdu naam), phir live product se.
            final savedName = item.displayName(isUrdu).trim();
            final name = savedName.isNotEmpty
                ? savedName
                : (product?.displayName(isUrdu).trim().isNotEmpty ==
                        true
                    ? product!.displayName(isUrdu)
                    : item.productName);

            // Image — FIX 23: hamesha LIVE product se pehle lo.
            // Order banne waqt save hua imageId purana ho sakta
            // hai (brand swap mein purani files delete ho gayi
            // thin — Banana/Potato ke purane imageId 404 dete
            // hain), is liye saved imageId aakhri sahara hai:
            // 1) taaza live product, 2) local list ka product,
            // 3) order mein save hua imageId, 4) placeholder.
            final live = widget.liveProducts[item.productId];
            final imageId =
                (live?.imageId.trim().isNotEmpty == true)
                    ? live!.imageId.trim()
                    : (product?.imageId.trim().isNotEmpty == true)
                        ? product!.imageId.trim()
                        : item.imageId.trim();

            final unit = item.unit.trim();

            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  imageId.isEmpty
                      ? Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color:
                                AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.image_outlined,
                            color: Colors.grey,
                            size: 26,
                          ),
                        )
                      : AppNetworkImage(
                          imageUrl:
                              AppwriteHelper.getImageUrl(imageId),
                          width: 56,
                          height: 56,
                          borderRadius: BorderRadius.circular(12),
                        ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText(
                          name,
                          isBody: true,
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.onSurface,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        // DISCOUNT (muse branch): discount laga
                        // ho to asal unit price strikethrough +
                        // discounted unit price; warna pehle jaisa.
                        Row(
                          children: [
                            if (item.hasDiscount)
                              AppText(
                                'Rs ${item.effectiveOriginalPrice.toStringAsFixed(0)}',
                                isCaption: true,
                                color: Colors.grey,
                                decoration:
                                    TextDecoration.lineThrough,
                              ),
                            if (item.hasDiscount)
                              const SizedBox(width: 6),
                            AppText(
                              'Rs ${item.price.toStringAsFixed(0)} × ${item.quantity}'
                              '${unit.isNotEmpty ? '  ·  $unit' : ''}',
                              isCaption: true,
                              color: Colors.grey,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  AppText(
                    'Rs ${item.subtotal.toStringAsFixed(0)}',
                    isBody: true,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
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
                // ── DELIVERY SLOT (muse branch) ────────
                // Har order ke saath us ka slot nazar aaye.
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.schedule_rounded,
                        size: 15,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: AppText(
                          order.deliverySlotLabel(isUrdu),
                          isCaption: true,
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      AppText(
                        'delivery_slot'.tr,
                        isCaption: true,
                        color: Colors.grey,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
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

                // ── TRACK ORDER (muse branch) ──────────
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () {
                    setState(
                      () => _showTracking = !_showTracking,
                    );
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: _showTracking
                          ? AppColors.primary.withOpacity(0.1)
                          : theme.scaffoldBackgroundColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.primary.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.local_shipping_outlined,
                              size: 18,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 8),
                            AppText(
                              _showTracking
                                  ? 'hide_tracking'.tr
                                  : 'track_order'.tr,
                              isBody: true,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ],
                        ),
                        Icon(
                          _showTracking
                              ? Icons.keyboard_arrow_up_rounded
                              : Icons.keyboard_arrow_down_rounded,
                          color: AppColors.primary,
                        ),
                      ],
                    ),
                  ),
                ),
                if (_showTracking) ...[
                  const SizedBox(height: 16),
                  OrderTrackingTimeline(order: order),
                ],

                // ── CANCEL ORDER (muse branch, admin contract)
                // Sirf PENDING order cancel ho sakta hai
                // (confirmed ke baad nahi — order_note).
                // Confirm dialog ke baad controller cancel
                // karta hai: status 'cancelled' + history mein
                // 'cancelled' event append.
                if (order.status == OrderStatus.pending) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: OutlinedButton.icon(
                      onPressed: _cancelling
                          ? null
                          : () => _confirmCancel(context),
                      icon: const Icon(
                        Icons.cancel_outlined,
                        size: 18,
                        color: AppColors.error,
                      ),
                      label: _cancelling
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.error,
                              ),
                            )
                          : AppText(
                              'cancel_order'.tr,
                              isButton: true,
                              color: AppColors.error,
                            ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(
                          color: AppColors.error,
                          width: 1.2,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],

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