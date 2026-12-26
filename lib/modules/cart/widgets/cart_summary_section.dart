import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:grocery_app/controllers/profile_controllers.dart';
import 'package:grocery_app/core/constants/app_colors.dart';
import 'package:grocery_app/core/constants/app_dialogues.dart';
import 'package:grocery_app/core/constants/delevery_constants.dart';
import 'package:grocery_app/core/services/guest_mode_service.dart';
import 'package:grocery_app/core/services/connectivity_service.dart';
import 'package:grocery_app/core/theme/app_colors.dart';
import 'package:grocery_app/data/models/cart_model.dart';
import 'package:grocery_app/data/models/delivery_slot.dart';
import 'package:grocery_app/modules/cart/widgets/delivery_slot_picker.dart';
import 'package:grocery_app/shared/widgets/app_text.dart';
import '../../../controllers/cart_controller.dart';
import '../../../controllers/order_controller.dart';

class CartSummarySection extends StatelessWidget {
  CartSummarySection({super.key});

  final CartController cartController = Get.find<CartController>();
  final OrderController orderController = Get.find<OrderController>();

  // WHATSAPP ORDER (muse branch): dukaan ka WhatsApp number —
  // wohi jo Help & Support screen par istemal hota hai
  // (help_support_view.dart openWhatsApp).
  static const String _shopWhatsappNumber = '923331727772';

  /// Order ki tafseel receipt-style Roman Urdu message mein —
  /// WhatsApp par pehle se likha hua khule ga, customer sirf
  /// Send dabaye ga. Chat wala andaaz nahi, proper order
  /// receipt jaisa format hai (bold heading, separator lines).
  String _buildWhatsappMessage({
    required List<CartModel> items,
    required double total,
    required Map<String, String> result,
  }) {
    const separator = '━━━━━━━━━━━━━━';
    final lines = <String>[
      '🧾 *NAYA ORDER*',
      separator,
      '*Items:*',
    ];
    for (final item in items) {
      final product = item.product;
      final unit = product.unit.trim();
      final unitPart = unit.isNotEmpty &&
              !product.name.toLowerCase().contains(unit.toLowerCase())
          ? ' ($unit)'
          : '';
      lines.add(
        '• ${product.name}$unitPart × ${item.quantity} '
        '— Rs ${item.totalPrice.toStringAsFixed(0)}',
      );
    }
    lines.add(separator);
    lines.add('*Total: Rs ${total.toStringAsFixed(0)}*');

    final slotValue = result['deliverySlot'] ?? '';
    final slotLabel = slotValue.isEmpty || slotValue == 'ASAP'
        ? 'Jald az jald (ASAP)'
        : DeliverySlot.parse(slotValue).label(false);
    lines.add('*Delivery:* $slotLabel');
    lines.add('');

    final name = Get.find<ProfileController>().name.trim();
    if (name.isNotEmpty) lines.add('*Naam:* $name');
    lines.add('*Phone:* ${result['whatsapp'] ?? ''}');
    lines.add('*Address:* ${result['address'] ?? ''}');

    final note = (result['note'] ?? '').trim();
    if (note.isNotEmpty) lines.add('*Note:* $note');

    return lines.join('\n');
  }

  /// WhatsApp kholo tayyar message ke saath. Na khule to false —
  /// order pehle hi place ho chuka hota hai, koi nuqsan nahi.
  Future<bool> _openWhatsapp(String message) async {
    final uri = Uri.parse(
      'https://wa.me/$_shopWhatsappNumber'
      '?text=${Uri.encodeComponent(message)}',
    );
    try {
      return await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      return false;
    }
  }


  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final subtotal = cartController.totalAmount;
    final delivery = DeliveryConstants.calculate(subtotal);
    final total = subtotal + delivery;
    // DISCOUNT (muse branch): kul bachat — discounted price ki
    // wajah se. 0 ho to row dikhti hi nahi.
    final savings = cartController.cartItems.fold(
      0.0,
      (sum, e) =>
          sum +
          (e.product.price - e.product.discountedPrice) *
              e.quantity,
    );


    return GetBuilder<OrderController>(
      builder: (orderCtrl) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(36)),
          ),
          child: Column(
            children: [
              summaryRow(context, 'subtotal'.tr, subtotal),
              if (savings > 0) ...[
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    AppText(
                      'you_saved'.tr,
                      isBody: true,
                      color: AppColors.success,
                      fontWeight: FontWeight.w600,
                    ),
                    AppText(
                      'Rs ${savings.toStringAsFixed(0)}',
                      isBody: true,
                      fontWeight: FontWeight.bold,
                      color: AppColors.success,
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              summaryRow(context, 'delivery'.tr, delivery),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AppText(
                    'total'.tr,
                    isHeading: true,
                    color: theme.colorScheme.onSurface,
                  ),
                  AppText(
                    'Rs ${total.toStringAsFixed(0)}',
                    isHeading: true,
                    color: AppColors.primary,
                  ),
                ],
              ),
              // MINIMUM ORDER patti: Rs 1,000 se kam ho to
              // saaf batao kitna aur daalna hai.
              if (subtotal < DeliveryConstants.minimumOrderAmount) ...[
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline_rounded,
                          size: 18, color: AppColors.warning),
                      const SizedBox(width: 8),
                      Expanded(
                        child: AppText(
                          'minimum_order_msg'.trParams({
                            'amount': (DeliveryConstants
                                        .minimumOrderAmount -
                                    subtotal)
                                .toStringAsFixed(0),
                          }),
                          isCaption: true,
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  onPressed: orderCtrl.isPlacing
                      ? null
                      : () async {
                          // GUEST CART: tokri guest bhar sakta hai,
                          // lekin order ke liye login zaroori hai.
                          // Tokri waisi ki waisi rehti hai.
                          if (Get.isRegistered<GuestService>() &&
                              Get.find<GuestService>().isGuest) {
                            AppDialogs.showLoginRequired(
                              action: 'place your order',
                            );
                            return;
                          }

                          // MINIMUM ORDER rok (WhatsApp order bhi
                          // yahin se guzarta hai).
                          if (subtotal <
                              DeliveryConstants.minimumOrderAmount) {
                            Get.snackbar(
                              'minimum_order_msg'.trParams({
                                'amount': (DeliveryConstants
                                            .minimumOrderAmount -
                                        subtotal)
                                    .toStringAsFixed(0),
                              }),
                              '',
                              snackPosition: SnackPosition.BOTTOM,
                              backgroundColor: AppColors.warning,
                              colorText: Colors.white,
                              margin: const EdgeInsets.all(16),
                              borderRadius: 12,
                              duration: const Duration(seconds: 3),
                            );
                            return;
                          }

                          // ── Check if any item is out of stock ────
                          final outOfStock = cartController.cartItems
                              .where((item) => item.product.stock <= 0)
                              .toList();

                          if (outOfStock.isNotEmpty) {
                            final names = outOfStock
                                .map((e) => e.product.name)
                                .join(', ');
                            Get.snackbar(
                              '❌ ${'cannot_checkout'.tr}',
                              '${'out_of_stock_items'.tr}: $names ${outOfStock.length == 1 ? 'is' : 'are'} ${'out_of_stock'.tr}. ${'remove_before_proceeding'.tr}',
                              snackPosition: SnackPosition.BOTTOM,
                              backgroundColor: AppColors.error,
                              colorText: Colors.white,
                              margin: const EdgeInsets.all(16),
                              borderRadius: 12,
                              duration: const Duration(seconds: 4),
                              icon: const Padding(
                                padding: EdgeInsets.only(left: 8),
                                child: Icon(
                                  Icons.remove_shopping_cart_rounded,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                              shouldIconPulse: false,
                            );
                            return;
                          }

                          // ── Connectivity check ───────────────────
                          final ok = await Get.find<ConnectivityService>()
                              .checkAndAlert(
                                  message: 'connect_to_internet'.tr);
                          if (!ok) return;

                          // ── Address sheet ────────────────────────
                          final result = await _showAddressSheet(context, total);
                          if (result == null) return;

                         final success = await orderCtrl.placeOrder(
  items: cartController.cartItems,
  totalAmount: total,
  address: result['address']!,
  whatsapp: result['whatsapp']!,
  note: result['note'] ?? '',
  // DELIVERY SLOT (muse branch): na chune to 'ASAP'.
  deliverySlot: result['deliverySlot'] ?? '',
);

                          if (success) {
                            // WHATSAPP ORDER (muse branch): cart
                            // saaf hone se PEHLE message bana lo.
                            final viaWhatsapp =
                                result['viaWhatsapp'] == 'true';
                            final whatsappMessage = viaWhatsapp
                                ? _buildWhatsappMessage(
                                    items: List.of(
                                        cartController.cartItems),
                                    total: total,
                                    result: result,
                                  )
                                : null;
                            cartController.clearCart();
                            Get.back();
                            if (whatsappMessage != null) {
                              final opened =
                                  await _openWhatsapp(whatsappMessage);
                              Get.snackbar(
                                'success'.tr,
                                opened
                                    ? 'order_placed_success'.tr
                                    : 'order_placed_whatsapp_not_opened'
                                        .tr,
                              );
                            } else {
                              Get.snackbar('success'.tr,
                                  'order_placed_success'.tr);
                            }
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryButton,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    elevation: 0,
                  ),
                  child: orderCtrl.isPlacing
                      ? const CircularProgressIndicator(color: Colors.white)
                      : AppText(
                          'proceed_checkout'.tr,
                          isButton: true,
                          color: Colors.white,
                        ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ── ADDRESS BOTTOM SHEET ──────────────────────────────
  Future<Map<String, String>?> _showAddressSheet(
      BuildContext context, double total) {
    return showModalBottomSheet<Map<String, String>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddressSheet(total: total),
    );
  }

  Widget summaryRow(BuildContext context, String title, double amount) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        AppText(
          title,
          isBody: true,
          color: theme.colorScheme.onSurface,
        ),
        AppText(
          'Rs ${amount.toStringAsFixed(0)}',
          isBody: true,
          fontWeight: FontWeight.bold,
          color: theme.colorScheme.onSurface,
        ),
      ],
    );
  }
}

// ── ADDRESS BOTTOM SHEET WIDGET ───────────────────────
// ── ADDRESS BOTTOM SHEET WIDGET ───────────────────────
class _AddressSheet extends StatefulWidget {
  final double total;
  const _AddressSheet({required this.total});

  @override
  State<_AddressSheet> createState() => _AddressSheetState();
}

class _AddressSheetState extends State<_AddressSheet> {
  final _addressCtrl  = TextEditingController();
  final _whatsappCtrl = TextEditingController();
  final _noteCtrl     = TextEditingController();   // ← NEW
  final _formKey      = GlobalKey<FormState>();

  bool _addressValid  = true;
  bool _whatsappValid = true;

  // DELIVERY SLOT (muse branch): default ASAP — user kuch na
  // chune to bhi order jald az jald jata hai.
  DeliverySlot _selectedSlot = DeliverySlot.asap();

  @override
  void initState() {
    super.initState();

    // Prefill from saved profile defaults.
    final profile = Get.find<ProfileController>();

    _addressCtrl.text  = profile.address;
    _whatsappCtrl.text = profile.phone;

    _addressValid  = _addressCtrl.text.trim().isEmpty
        || _addressCtrl.text.trim().length >= 10;
    _whatsappValid = _whatsappCtrl.text.trim().isEmpty
        || _whatsappCtrl.text.trim().length == 11
        || _whatsappCtrl.text.trim().length == 13;
  }

  @override
  void dispose() {
    _addressCtrl.dispose();
    _whatsappCtrl.dispose();
    _noteCtrl.dispose();   // ← NEW
    super.dispose();
  }

  void _confirm({bool viaWhatsapp = false}) {
    final address  = _addressCtrl.text.trim();
    final whatsapp = _whatsappCtrl.text.trim();
    final note     = _noteCtrl.text.trim();   // ← NEW

    setState(() {
      _addressValid = address.isNotEmpty && address.length >= 10;
      _whatsappValid = whatsapp.isNotEmpty &&
          (whatsapp.length == 11 || whatsapp.length == 13);
    });

    if (!_addressValid || !_whatsappValid) return;

    Navigator.pop(context, {
      'address': address,
      'whatsapp': whatsapp,
      'note': note,   // ← NEW
      // DELIVERY SLOT (muse branch): 'ASAP' ya
      // 'YYYY-MM-DD|HH:MM-HH:MM'.
      'deliverySlot': _selectedSlot.value,
      // WHATSAPP ORDER (muse branch): order place ke baad
      // WhatsApp kholna hai ya nahi.
      'viaWhatsapp': viaWhatsapp ? 'true' : 'false',
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottom = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      child: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
    behavior: HitTestBehavior.opaque,
        child: Container(
          padding: EdgeInsets.fromLTRB(24, 8, 24, 24 + bottom),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // ── Handle bar ───────────────────────────
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
        
                // ── Title ────────────────────────────────
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.location_on_rounded,
                        color: AppColors.primary,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText(
                          'delivery_details'.tr,
                          isTitle: true,
                          color: theme.colorScheme.onSurface,
                        ),
                        AppText(
                          'enter_address_whatsapp'.tr,
                          isCaption: true,
                          color: Colors.grey,
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 24),
        
                // ── Use saved chip ───────────────────────
                GetBuilder<ProfileController>(
                  builder: (profile) {
                    final hasSaved = profile.address.trim().isNotEmpty;
                    if (!hasSaved) return const SizedBox.shrink();
        
                    return Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _addressCtrl.text  = profile.address;
                            _whatsappCtrl.text = profile.phone;
                            _addressValid      = true;
                            _whatsappValid     = true;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.bookmark_outline_rounded,
                                size: 14,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 6),
                              AppText(
                                'use_saved_address'.tr,
                                isCaption: true,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        
                // ── Order amount summary ──────────────────
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.receipt_long_outlined,
                            color: AppColors.primary,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          AppText(
                            'order_total'.tr,
                            isBody: true,
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.onSurface,
                          ),
                        ],
                      ),
                      AppText(
                        'Rs ${widget.total.toStringAsFixed(0)}',
                        isTitle: true,
                        color: AppColors.success,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
        
                // ── Address field ─────────────────────────
                _label(context, 'delivery_address'.tr, Icons.home_outlined),
                const SizedBox(height: 8),
                TextField(
                  controller: _addressCtrl,
                  maxLines: 3,
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: (_) {
                    if (!_addressValid) setState(() => _addressValid = true);
                  },
                  decoration: _inputDec(
                    context,
                    hint: 'address_hint'.tr,
                    error: _addressValid
                        ? null
                        : 'valid_address_required'.tr,
                    assetIcon: 'assets/icons/ic_location.png',
                  ).copyWith(alignLabelWithHint: true),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.info_outline, size: 13, color: Colors.grey),
                    const SizedBox(width: 4),
                    AppText(
                      'city_only'.tr,
                      isCaption: true,
                      color: Colors.grey.shade500,
                      style: const TextStyle(fontStyle: FontStyle.italic),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
        
                // ── WhatsApp field ────────────────────────
                _label(context, 'whatsapp_number'.tr, Icons.phone_outlined),
                const SizedBox(height: 8),
                TextField(
                  controller: _whatsappCtrl,
                  keyboardType: TextInputType.phone,
                  maxLength: 13,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9+]')),
                  ],
                  onChanged: (_) {
                    if (!_whatsappValid) setState(() => _whatsappValid = true);
                  },
                  decoration: _inputDec(
                    context,
                    hint: 'whatsapp_hint'.tr,
                    error: _whatsappValid
                        ? null
                        : 'valid_whatsapp_required'.tr,
                    assetIcon: 'assets/icons/ic_whatsapp.png',
                  ).copyWith(counterText: ''),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline,
                        size: 14,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: AppText(
                          'whatsapp_note'.tr,
                          isCaption: true,
                          fontWeight: FontWeight.w500,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
        
                // ══════════════════════════════════════════
                // ── DELIVERY SLOT (muse branch) ───────────
                // ══════════════════════════════════════════
                DeliverySlotPicker(
                  selected: _selectedSlot,
                  onSelected: (slot) {
                    setState(() => _selectedSlot = slot);
                  },
                ),
                const SizedBox(height: 20),

                // ══════════════════════════════════════════
                // ── DELIVERY NOTE (NEW) ───────────────────
                // ══════════════════════════════════════════
                Row(
                  children: [
                    const Icon(
                      Icons.edit_note_rounded,
                      size: 16,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 6),
                    AppText(
                      'delivery_note'.tr,
                      isBody: true,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurface,
                    ),
                    const SizedBox(width: 6),
                    AppText(
                      '(${'optional'.tr})',
                      isCaption: true,
                      color: Colors.grey.shade500,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _noteCtrl,
                  maxLines: 3,
                  minLines: 2,
                  maxLength: 200,
                  textCapitalization: TextCapitalization.sentences,
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(200),
                  ],
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: theme.colorScheme.onSurface,
                    height: 1.4,
                  ),
                  decoration: InputDecoration(
                    hintText: 'delivery_note_hint'.tr,
                    hintStyle: TextStyle(
                      color: Colors.grey.shade500,
                      fontSize: 13,
                      height: 1.4,
                    ),
                    filled: true,
                    fillColor: theme.scaffoldBackgroundColor,
                    contentPadding: const EdgeInsets.all(14),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: Colors.grey.shade200,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: AppColors.primary,
                        width: 1.5,
                      ),
                    ),
                    counterStyle: TextStyle(
                      color: Colors.grey.shade500,
                      fontSize: 11,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.lightbulb_outline_rounded,
                        size: 14,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: AppText(
                          'delivery_note_example'.tr,
                          isCaption: true,
                          fontWeight: FontWeight.w500,
                          color: theme.colorScheme.onSurface.withOpacity(0.75),
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
        
                const SizedBox(height: 28),
        
                // ── Action buttons ────────────────────────
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          height: 52,
                          decoration: BoxDecoration(
                            color: theme.scaffoldBackgroundColor,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Center(
                            child: AppText(
                              'cancel'.tr,
                              isButton: true,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: GestureDetector(
                        onTap: _confirm,
                        child: Container(
                          height: 52,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withOpacity(0.35),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.check_circle_outline,
                                color: Colors.white,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              AppText(
                                'confirm_order'.tr,
                                isButton: true,
                                color: Colors.white,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // ── WhatsApp order button ─────────────────
                // WHATSAPP ORDER (muse branch): wohi form
                // validation pehle (address + phone zaroori,
                // laal error) — phir order app mein place,
                // phir WhatsApp tayyar message ke saath khule.
                GestureDetector(
                  onTap: () => _confirm(viaWhatsapp: true),
                  child: Container(
                    height: 52,
                    decoration: BoxDecoration(
                      color: const Color(0xFF25D366),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF25D366)
                              .withOpacity(0.35),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 30,
                          height: 30,
                          padding: const EdgeInsets.all(5),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: Image.asset(
                            'assets/icons/ic_whatsapp.png',
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(width: 10),
                        AppText(
                          'whatsapp_order'.tr,
                          isButton: true,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(BuildContext context, String text, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.primary),
        const SizedBox(width: 6),
        AppText(
          text,
          isBody: true,
          fontWeight: FontWeight.w700,
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ],
    );
  }

  InputDecoration _inputDec(
    BuildContext context, {
    required String hint,
    String? error,
    required String assetIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: Colors.grey,
        fontSize: 13,
      ),
      errorText: error,
      errorStyle: const TextStyle(fontSize: 11),
      prefixIcon: Padding(
        padding: const EdgeInsets.all(12),
        child: Image.asset(
          assetIcon,
          width: 20,
          height: 20,
        ),
      ),
      filled: true,
      fillColor: error != null
          ? AppColors.error.withOpacity(0.1)
          : Theme.of(context).scaffoldBackgroundColor,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: error != null
              ? AppColors.error
              : AppColors.primary,
          width: 1.5,
        ),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 14,
      ),
    );
  }
}