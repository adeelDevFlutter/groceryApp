// // import 'package:flutter/material.dart';
// // import 'package:get/get.dart';

// // import '../../../controllers/cart_controller.dart';

// // class CartSummarySection
// //     extends StatelessWidget {

// //   CartSummarySection({
// //     super.key,
// //   });

// //   final CartController controller =
// //       Get.find<CartController>();

// //   @override
// //   Widget build(BuildContext context) {

// //     final subtotal =
// //         controller.totalAmount;

// //     final delivery = 5.0;

// //     final total =
// //         subtotal + delivery;

// //     return Container(

// //       padding: const EdgeInsets.all(24),

// //       decoration: const BoxDecoration(

// //         color: Colors.white,

// //         borderRadius: BorderRadius.vertical(
// //           top: Radius.circular(36),
// //         ),
// //       ),

// //       child: Column(

// //         children: [

// //           summaryRow(
// //             "Subtotal",
// //             subtotal,
// //           ),

// //           const SizedBox(height: 12),

// //           summaryRow(
// //             "Delivery",
// //             delivery,
// //           ),

// //           const SizedBox(height: 20),

// //           Row(

// //             mainAxisAlignment:
// //                 MainAxisAlignment
// //                     .spaceBetween,

// //             children: [

// //               const Text(

// //                 "Total",

// //                 style: TextStyle(
// //                   fontSize: 24,
// //                   fontWeight:
// //                       FontWeight.bold,
// //                 ),
// //               ),

// //               Text(

// //                 "\$${total.toStringAsFixed(2)}",

// //                 style: const TextStyle(
// //                   color: Colors.green,
// //                   fontSize: 26,
// //                   fontWeight:
// //                       FontWeight.bold,
// //                 ),
// //               ),

// //             ],
// //           ),

// //           const SizedBox(height: 24),

// //           SizedBox(

// //             width: double.infinity,
// //             height: 60,

// //             child: ElevatedButton(

// //               onPressed: () {},

// //               style:
// //                   ElevatedButton.styleFrom(

// //                 backgroundColor:
// //                     Colors.green,

// //                 shape:
// //                     RoundedRectangleBorder(
// //                   borderRadius:
// //                       BorderRadius.circular(
// //                     20,
// //                   ),
// //                 ),
// //               ),

// //               child: const Text(

// //                 "Proceed To Checkout",

// //                 style: TextStyle(
// //                   fontSize: 18,
// //                   color: Colors.white,
// //                   fontWeight:
// //                       FontWeight.bold,
// //                 ),
// //               ),
// //             ),
// //           ),

// //         ],
// //       ),
// //     );
// //   }

// //   Widget summaryRow(
// //     String title,
// //     double amount,
// //   ) {

// //     return Row(

// //       mainAxisAlignment:
// //           MainAxisAlignment.spaceBetween,

// //       children: [

// //         Text(
// //           title,
// //           style: const TextStyle(
// //             fontSize: 18,
// //           ),
// //         ),

// //         Text(

// //           "\$${amount.toStringAsFixed(2)}",

// //           style: const TextStyle(
// //             fontSize: 18,
// //             fontWeight: FontWeight.bold,
// //           ),
// //         ),

// //       ],
// //     );
// //   }
// // }


// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/core/services/connectivity_service.dart';
// import '../../../controllers/cart_controller.dart';
// import '../../../controllers/order_controller.dart';

// class CartSummarySection extends StatelessWidget {
//   CartSummarySection({super.key});

//   final CartController  cartController  = Get.find<CartController>();
//   final OrderController orderController = Get.find<OrderController>();

//   @override
//   Widget build(BuildContext context) {
//     final subtotal = cartController.totalAmount;
//     final delivery = 50.0;
//     final total    = subtotal + delivery;

//     return GetBuilder<OrderController>(
//       builder: (orderCtrl) {
//         return Container(
//           padding: const EdgeInsets.all(24),
//           decoration: const BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
//           ),
//           child: Column(
//             children: [
//               summaryRow('subtotal'.tr, subtotal),
//               const SizedBox(height: 12),
//               summaryRow('delivery'.tr, delivery),
//               const SizedBox(height: 20),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                    Text('total'.tr,
//                       style: TextStyle(
//                           fontSize: 24, fontWeight: FontWeight.bold)),
//                   Text(
//                     'Rs ${total.toStringAsFixed(0)}',
//                     style: const TextStyle(
//                         color: Color(0xFF4CAF50),
//                         fontSize: 26,
//                         fontWeight: FontWeight.bold),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 24),
//               SizedBox(
//                 width: double.infinity,
//                 height: 60,
//                 child: ElevatedButton(
//                   // In CartSummarySection, replace the onPressed with this:
// onPressed: orderCtrl.isPlacing
//     ? null
//     : () async {
//         // ── Check if any item is out of stock ────
//         final outOfStock = cartController.cartItems
//             .where((item) => item.product.stock <= 0)
//             .toList();

//         if (outOfStock.isNotEmpty) {
//           final names = outOfStock
//               .map((e) => e.product.name)
//               .join(', ');
//           Get.snackbar(
//             '❌ Cannot Checkout',
//             '$names ${outOfStock.length == 1 ? 'is' : 'are'} out of stock. Remove before proceeding.',
//             snackPosition: SnackPosition.BOTTOM,
//             backgroundColor: const Color(0xFFE53935),
//             colorText: Colors.white,
//             margin: const EdgeInsets.all(16),
//             borderRadius: 12,
//             duration: const Duration(seconds: 4),
//             icon: const Padding(
//               padding: EdgeInsets.only(left: 8),
//               child: Icon(Icons.remove_shopping_cart_rounded,
//                   color: Colors.white, size: 24),
//             ),
//             shouldIconPulse: false,
//           );
//           return;
//         }

//         // ── Connectivity check ───────────────────
//         final ok = await Get.find<ConnectivityService>()
//             .checkAndAlert(
//                 message: 'Connect to internet to place your order');
//         if (!ok) return;

//         // ── Address sheet ────────────────────────
//         final result = await _showAddressSheet(context, total);
//         if (result == null) return;

//         final success = await orderCtrl.placeOrder(
//           items:       cartController.cartItems,
//           totalAmount: total,
//           address:     result['address']!,
//           whatsapp:    result['whatsapp']!,
//         );

//         if (success) {
//           cartController.clearCart();
//           Get.snackbar('Success', 'Your order has been placed successfully');
//           Get.back();
//         }
//       },
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: const Color(0xFF4CAF50),
//                     shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(20)),
//                     elevation: 0,
//                   ),
//                   child: orderCtrl.isPlacing
//                       ? const CircularProgressIndicator(color: Colors.white)
//                       :  Text(
//                           'proceed_checkout'.tr,
//                           style: TextStyle(
//                               fontSize: 18,
//                               color: Colors.white,
//                               fontWeight: FontWeight.bold),
//                         ),
//                 ),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   // ── ADDRESS BOTTOM SHEET ──────────────────────────────
//   Future<Map<String, String>?> _showAddressSheet(
//       BuildContext context, double total) {
//     return showModalBottomSheet<Map<String, String>>(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (_) => _AddressSheet(total: total),
//     );
//   }

//   Widget summaryRow(String title, double amount) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Text(title, style: const TextStyle(fontSize: 18)),
//         Text('Rs ${amount.toStringAsFixed(0)}',
//             style: const TextStyle(
//                 fontSize: 18, fontWeight: FontWeight.bold)),
//       ],
//     );
//   }
// }

// // ── ADDRESS BOTTOM SHEET WIDGET ───────────────────────
// class _AddressSheet extends StatefulWidget {
//   final double total;
//   const _AddressSheet({required this.total});

//   @override
//   State<_AddressSheet> createState() => _AddressSheetState();
// }

// class _AddressSheetState extends State<_AddressSheet> {
//   final _addressCtrl  = TextEditingController();
//   final _whatsappCtrl = TextEditingController();
//   final _formKey      = GlobalKey<FormState>();

//   bool _addressValid  = true;
//   bool _whatsappValid = true;

//   @override
//   void dispose() {
//     _addressCtrl.dispose();
//     _whatsappCtrl.dispose();
//     super.dispose();
//   }

//   void _confirm() {
//     final address  = _addressCtrl.text.trim();
//     final whatsapp = _whatsappCtrl.text.trim();

//     setState(() {
//       _addressValid  = address.isNotEmpty && address.length >= 10;
//       _whatsappValid = whatsapp.isNotEmpty &&
//           (whatsapp.length == 11 || whatsapp.length == 13);
//     });

//     if (!_addressValid || !_whatsappValid) return;

//     Navigator.pop(context, {
//       'address':  address,
//       'whatsapp': whatsapp,
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     final bottom = MediaQuery.of(context).viewInsets.bottom;

//     return Container(
//       padding: EdgeInsets.fromLTRB(24, 8, 24, 24 + bottom),
//       decoration: const BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
//       ),
//       child: SingleChildScrollView(
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             // ── Handle bar ───────────────────────────
//             Center(
//               child: Container(
//                 width: 40,
//                 height: 4,
//                 margin: const EdgeInsets.only(bottom: 20),
//                 decoration: BoxDecoration(
//                   color: Colors.grey[300],
//                   borderRadius: BorderRadius.circular(2),
//                 ),
//               ),
//             ),

//             // ── Title ────────────────────────────────
//             Row(
//               children: [
//                 Container(
//                   width: 40,
//                   height: 40,
//                   decoration: BoxDecoration(
//                     color: const Color(0xFFE8F5E9),
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   child: const Icon(Icons.location_on_rounded,
//                       color: Color(0xFF4CAF50), size: 22),
//                 ),
//                 const SizedBox(width: 12),
//                 const Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text('Delivery Details',
//                         style: TextStyle(
//                             fontSize: 18,
//                             fontWeight: FontWeight.w800,
//                             color: Color(0xFF1A1A2E))),
//                     Text('Enter your address & WhatsApp',
//                         style:
//                             TextStyle(fontSize: 12, color: Colors.grey)),
//                   ],
//                 ),
//               ],
//             ),
//             const SizedBox(height: 24),

//             // ── Order amount summary ──────────────────
//             Container(
//               padding: const EdgeInsets.all(14),
//               decoration: BoxDecoration(
//                 color: const Color(0xFFE8F5E9),
//                 borderRadius: BorderRadius.circular(14),
//               ),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   const Row(
//                     children: [
//                       Icon(Icons.receipt_long_outlined,
//                           color: Color(0xFF4CAF50), size: 18),
//                       SizedBox(width: 8),
//                       Text('Order Total',
//                           style: TextStyle(
//                               fontSize: 14,
//                               fontWeight: FontWeight.w600,
//                               color: Color(0xFF1A1A2E))),
//                     ],
//                   ),
//                   Text(
//                     'Rs ${widget.total.toStringAsFixed(0)}',
//                     style: const TextStyle(
//                         fontSize: 16,
//                         fontWeight: FontWeight.w800,
//                         color: Color(0xFF2E7D32)),
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 20),

//             // ── Address field ─────────────────────────
//             _label('Delivery Address', Icons.home_outlined),
//             const SizedBox(height: 8),
//             TextField(
//               controller: _addressCtrl,
//               maxLines: 3,
//               textCapitalization: TextCapitalization.sentences,
//               onChanged: (_) {
//                 if (!_addressValid) setState(() => _addressValid = true);
//               },
//               decoration: _inputDec(
//                 hint:
//                     'House No, Street No, Area, Bahawalpur...',
//                 error: _addressValid
//                     ? null
//                     : 'Please enter a valid delivery address (min 10 chars)',
//                 assetIcon: 'assets/icons/ic_location.png',
//               ).copyWith(alignLabelWithHint: true),
//             ),
//             const SizedBox(height: 6),
//             // Bahawalpur only note
//             Row(
//               children: [
//                 const Icon(Icons.info_outline,
//                     size: 13, color: Colors.grey),
//                 const SizedBox(width: 4),
//                 Text(
//                   'We deliver within Bahawalpur city only',
//                   style: TextStyle(
//                       fontSize: 11,
//                       color: Colors.grey[500],
//                       fontStyle: FontStyle.italic),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 20),

//             // ── WhatsApp field ────────────────────────
//             _label('WhatsApp Number', Icons.phone_outlined),
//             const SizedBox(height: 8),
//             TextField(
//               controller: _whatsappCtrl,
//               keyboardType: TextInputType.phone,
//               maxLength: 13,
//               inputFormatters: [
//                 FilteringTextInputFormatter.allow(RegExp(r'[0-9+]')),
//               ],
//               onChanged: (_) {
//                 if (!_whatsappValid) setState(() => _whatsappValid = true);
//               },
//               decoration: _inputDec(
//                 hint: '03001234567 or +923001234567',
//                 error: _whatsappValid
//                     ? null
//                     : 'Enter a valid WhatsApp number (11 or 13 digits)',
//                 assetIcon: 'assets/icons/ic_whatsapp.png',
//               ).copyWith(counterText: ''),
//             ),
//             const SizedBox(height: 8),
//             // WhatsApp note
//             Container(
//               padding:
//                   const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//               decoration: BoxDecoration(
//                 color: const Color(0xFFE8F5E9),
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               child: const Row(
//                 children: [
//                   Icon(Icons.info_outline,
//                       size: 14, color: Color(0xFF4CAF50)),
//                   SizedBox(width: 8),
//                   Expanded(
//                     child: Text(
//                       'We will confirm your order on WhatsApp',
//                       style: TextStyle(
//                           fontSize: 12,
//                           color: Color(0xFF1A1A2E),
//                           fontWeight: FontWeight.w500),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 28),

//             // ── Action buttons ────────────────────────
//             Row(
//               children: [
//                 // Cancel
//                 Expanded(
//                   child: GestureDetector(
//                     onTap: () => Navigator.pop(context),
//                     child: Container(
//                       height: 52,
//                       decoration: BoxDecoration(
//                         color: const Color(0xFFF2F5F0),
//                         borderRadius: BorderRadius.circular(16),
//                       ),
//                       child: const Center(
//                         child: Text('Cancel',
//                             style: TextStyle(
//                                 fontSize: 15,
//                                 fontWeight: FontWeight.w600,
//                                 color: Colors.grey)),
//                       ),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 12),
//                 // Confirm
//                 Expanded(
//                   flex: 2,
//                   child: GestureDetector(
//                     onTap: _confirm,
//                     child: Container(
//                       height: 52,
//                       decoration: BoxDecoration(
//                         color: const Color(0xFF4CAF50),
//                         borderRadius: BorderRadius.circular(16),
//                         boxShadow: [
//                           BoxShadow(
//                             color:
//                                 const Color(0xFF4CAF50).withOpacity(0.35),
//                             blurRadius: 12,
//                             offset: const Offset(0, 4),
//                           ),
//                         ],
//                       ),
//                       child: const Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Icon(Icons.check_circle_outline,
//                               color: Colors.white, size: 20),
//                           SizedBox(width: 8),
//                           Text(
//                             'Confirm Order',
//                             style: TextStyle(
//                                 fontSize: 15,
//                                 fontWeight: FontWeight.w700,
//                                 color: Colors.white),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _label(String text, IconData icon) => Row(
//         children: [
//           Icon(icon, size: 16, color: const Color(0xFF4CAF50)),
//           const SizedBox(width: 6),
//           Text(text,
//               style: const TextStyle(
//                   fontSize: 14,
//                   fontWeight: FontWeight.w700,
//                   color: Color(0xFF1A1A2E))),
//         ],
//       );

//  InputDecoration _inputDec({
//   required String hint,
//   String? error,
//   required String assetIcon,
// }) =>
//     InputDecoration(
//       hintText: hint,
//       hintStyle: const TextStyle(
//         color: Colors.grey,
//         fontSize: 13,
//       ),
//       errorText: error,
//       errorStyle: const TextStyle(fontSize: 11),
//       prefixIcon: Padding(
//         padding: const EdgeInsets.all(12),
//         child: Image.asset(
//           assetIcon,
//           width: 20,
//           height: 20,
//         ),
//       ),
//       filled: true,
//       fillColor: error != null
//           ? const Color(0xFFFFEBEE)
//           : const Color(0xFFF8F8F8),
//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(14),
//       ),
//       enabledBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(14),
//       ),
//       focusedBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(14),
//         borderSide: BorderSide(
//           color: error != null
//               ? const Color(0xFFE53935)
//               : const Color(0xFF4CAF50),
//           width: 1.5,
//         ),
//       ),
//       contentPadding: const EdgeInsets.symmetric(
//         horizontal: 14,
//         vertical: 14,
//       ),
//     );
// }







import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/profile_controllers.dart';
import 'package:grocery_app/core/constants/app_colors.dart';
import 'package:grocery_app/core/constants/delevery_constants.dart';
import 'package:grocery_app/core/services/connectivity_service.dart';
import 'package:grocery_app/core/theme/app_colors.dart';
import 'package:grocery_app/shared/widgets/app_text.dart';
import '../../../controllers/cart_controller.dart';
import '../../../controllers/order_controller.dart';

class CartSummarySection extends StatelessWidget {
  CartSummarySection({super.key});

  final CartController cartController = Get.find<CartController>();
  final OrderController orderController = Get.find<OrderController>();


  

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final subtotal = cartController.totalAmount;
    final delivery = DeliveryConstants.calculate(subtotal);
    final total = subtotal + delivery;


    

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
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  onPressed: orderCtrl.isPlacing
                      ? null
                      : () async {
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
);

                          if (success) {
                            cartController.clearCart();
                            Get.snackbar('success'.tr, 'order_placed_success'.tr);
                            Get.back();
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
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

  void _confirm() {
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