// // lib/modules/services/widgets/cylinder_order_sheet.dart

// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/controllers/cart_controller.dart';
// import 'package:grocery_app/data/models/cart_model.dart';
// import 'package:grocery_app/data/models/product_model.dart';

// class CylinderOrderSheet extends StatefulWidget {
//   final String categoryId;
//   const CylinderOrderSheet({super.key, required this.categoryId});

//   @override
//   State<CylinderOrderSheet> createState() => _CylinderOrderSheetState();
// }

// class _CylinderOrderSheetState extends State<CylinderOrderSheet> {
//   String _selectedSize = '10kg';

//   final _sizes = [
//     {'size': '8kg',  'label': '8 KG',  'desc': 'Home / Small use', 'emoji': '🔵'},
//     {'size': '10kg', 'label': '10 KG', 'desc': 'Standard household', 'emoji': '🟡'},
//     {'size': '12kg', 'label': '12 KG', 'desc': 'Large family / shop', 'emoji': '🔴'},
//   ];

//   double get _price {
//     switch (_selectedSize) {
//       case '8kg':  return widget.product.price;
//       case '10kg': return widget.product.price * 1.2;
//       case '12kg': return widget.product.price * 1.5;
//       default:     return widget.product.price;
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: const BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
//       ),
//       padding: EdgeInsets.fromLTRB(
//           24, 16, 24, 24 + MediaQuery.of(context).viewInsets.bottom),
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           // Handle
//           Center(
//             child: Container(
//               width: 40, height: 4,
//               decoration: BoxDecoration(
//                 color: Colors.grey[300],
//                 borderRadius: BorderRadius.circular(2),
//               ),
//             ),
//           ),
//           const SizedBox(height: 20),

//           // Title
//           Row(
//             children: [
//               const Text('🔵', style: TextStyle(fontSize: 32)),
//               const SizedBox(width: 12),
//               Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const Text('Cylinder Refill',
//                       style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
//                   Text('Rider picks up, refills & returns',
//                       style: TextStyle(fontSize: 12, color: Colors.grey[500])),
//                 ],
//               ),
//             ],
//           ),
//           const SizedBox(height: 20),

//           // How it works
//           Container(
//             padding: const EdgeInsets.all(14),
//             decoration: BoxDecoration(
//               color: const Color(0xFFE3F2FD),
//               borderRadius: BorderRadius.circular(14),
//             ),
//             child: const Row(
//               children: [
//                 Text('ℹ️', style: TextStyle(fontSize: 18)),
//                 SizedBox(width: 10),
//                 Expanded(
//                   child: Text(
//                     'Keep your cylinder ready. Our rider will collect it, '
//                     'get it refilled at the nearest station, and return it to you.',
//                     style: TextStyle(fontSize: 12, color: Color(0xFF1565C0), height: 1.4),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(height: 20),

//           // Size selection
//           const Align(
//             alignment: Alignment.centerLeft,
//             child: Text('Select Cylinder Size',
//                 style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
//           ),
//           const SizedBox(height: 12),

//           ..._sizes.map((s) {
//             final selected = _selectedSize == s['size'];
//             return GestureDetector(
//               onTap: () => setState(() => _selectedSize = s['size']!),
//               child: AnimatedContainer(
//                 duration: const Duration(milliseconds: 200),
//                 margin: const EdgeInsets.only(bottom: 10),
//                 padding: const EdgeInsets.all(14),
//                 decoration: BoxDecoration(
//                   color: selected
//                       ? const Color(0xFFE8F5E9)
//                       : const Color(0xFFF8F8F8),
//                   borderRadius: BorderRadius.circular(14),
//                   border: Border.all(
//                     color: selected
//                         ? const Color(0xFF4CAF50)
//                         : Colors.grey.shade200,
//                     width: selected ? 2 : 1,
//                   ),
//                 ),
//                 child: Row(
//                   children: [
//                     Text(s['emoji']!, style: const TextStyle(fontSize: 24)),
//                     const SizedBox(width: 12),
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(s['label']!,
//                               style: const TextStyle(
//                                   fontSize: 15, fontWeight: FontWeight.w700)),
//                           Text(s['desc']!,
//                               style: TextStyle(
//                                   fontSize: 12, color: Colors.grey[500])),
//                         ],
//                       ),
//                     ),
//                     if (selected)
//                       const Icon(Icons.check_circle_rounded,
//                           color: Color(0xFF4CAF50), size: 22),
//                   ],
//                 ),
//               ),
//             );
//           }),

//           const SizedBox(height: 8),

//           // Price + Add button
//           Row(
//             children: [
//               Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const Text('Total',
//                       style: TextStyle(fontSize: 12, color: Colors.grey)),
//                   Text('Rs ${_price.toStringAsFixed(0)}',
//                       style: const TextStyle(
//                           fontSize: 22,
//                           fontWeight: FontWeight.w900,
//                           color: Color(0xFF4CAF50))),
//                 ],
//               ),
//               const SizedBox(width: 16),
//               Expanded(
//                 child: ElevatedButton(
//                   onPressed: _addToCart,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: const Color(0xFF4CAF50),
//                     foregroundColor: Colors.white,
//                     padding: const EdgeInsets.symmetric(vertical: 16),
//                     shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(16)),
//                     elevation: 0,
//                   ),
//                   child: const Text('Add Cylinder Refill',
//                       style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   void _addToCart() {
//     // Build a synthetic product with correct price for this size
//     final sizedProduct = ProductModel(
//       id:          '${widget.product.id}_$_selectedSize',
//       name:        '${widget.product.name} ($_selectedSize)',
//       nameUr:      widget.product.nameUr,
//       price:       _price,
//       imageId:     widget.product.imageId,
//       categoryId:  widget.product.categoryId,
//       description: widget.product.description,
//       unit:        _selectedSize,
//       isAvailable: true,
//       isFeatured:  false,
//       stock:       999,
//       serviceType: ServiceType.cylinder,
//       cylinderSize: _selectedSize,
//     );

//     Get.find<CartController>().addToCart(
//       product: sizedProduct,
//       quantity: 1,
//       serviceData: CylinderServiceData(size: _selectedSize),
//     );

//     Get.back();
//     Get.snackbar(
//       '✅ Cylinder Refill Added',
//       '$_selectedSize cylinder refill added to cart',
//       snackPosition: SnackPosition.TOP,
//       backgroundColor: const Color(0xFF4CAF50),
//       colorText: Colors.white,
//       borderRadius: 16,
//       margin: const EdgeInsets.all(16),
//       duration: const Duration(seconds: 2),
//     );
//   }
// }



// lib/core/services/cylinder_order_sheet.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/cart_controller.dart';
import 'package:grocery_app/controllers/language_controller.dart';
import 'package:grocery_app/core/constants/app_colors.dart';
import 'package:grocery_app/core/constants/widgetHelpers.dart';
import 'package:grocery_app/core/theme/app_colors.dart';
import 'package:grocery_app/data/models/cart_model.dart';
import 'package:grocery_app/data/models/product_model.dart';
import 'package:grocery_app/shared/widgets/app_text.dart';

class CylinderOrderSheet extends StatefulWidget {
  final String categoryId;

  const CylinderOrderSheet({
    super.key,
    required this.categoryId,
  });

  @override
  State<CylinderOrderSheet> createState() => _CylinderOrderSheetState();
}

class _CylinderOrderSheetState extends State<CylinderOrderSheet> {
  // ── Cylinder options — edit prices here ──────────────
  final List<Map<String, dynamic>> _options = const [
    {
      'size': '8kg',
      'label': '8 KG',
      'desc': 'Home / small use',
      'emoji': '🔵',
      'price': 800.0,
    },
    {
      'size': '10kg',
      'label': '10 KG',
      'desc': 'Standard household',
      'emoji': '🟡',
      'price': 1000.0,
    },
    {
      'size': '12kg',
      'label': '12 KG',
      'desc': 'Large family / shop',
      'emoji': '🔴',
      'price': 1200.0,
    },
  ];

  int _selectedIndex = 1; // default to 10kg

  Map<String, dynamic> get _selected => _options[_selectedIndex];
  double get _price => (_selected['price'] as double);

  // Get localized descriptions
  String _getDescForSize(String size) {
    final isUrdu = Get.find<LanguageController>().isUrdu.value;
    switch (size) {
      case '8kg':
        return isUrdu ? 'گھر / چھوٹے استعمال' : 'Home / small use';
      case '10kg':
        return isUrdu ? 'معیاری گھریلو' : 'Standard household';
      case '12kg':
        return isUrdu ? 'بڑا خاندان / دکان' : 'Large family / shop';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isUrdu = Get.find<LanguageController>().isUrdu.value;

    return SafeArea(
      child: Container(
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: EdgeInsets.fromLTRB(
            24, 16, 24, 24 + MediaQuery.of(context).viewInsets.bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
      
            // Header
            Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Center(
                    child: Text('🛢️', style: TextStyle(fontSize: 28)),
                  ),
                ),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      'cylinder_title'.tr,
                      isHeading: true,
                      color: theme.colorScheme.onSurface,
                    ),
                    AppText(
                      'cylinder_subtitle'.tr,
                      isCaption: true,
                      color: Colors.grey.shade500,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
      
            // Info banner
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Text('ℹ️', style: TextStyle(fontSize: 16)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: AppText(
                      'cylinder_info_banner'.tr,
                      isCaption: true,
                      color: AppColors.primary,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
      
            Align(
              alignment: Alignment.centerLeft,
              child: AppText(
                'cylinder_select_size'.tr,
                isBody: true,
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 12),
      
            // Options
            ..._options.asMap().entries.map((entry) {
              final i = entry.key;
              final opt = entry.value;
              final selected = _selectedIndex == i;
              final desc = _getDescForSize(opt['size']);
      
              return GestureDetector(
                onTap: () => setState(() => _selectedIndex = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.primary.withValues(alpha: 0.08)
                        : theme.scaffoldBackgroundColor,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: selected
                          ? AppColors.primary
                          : Colors.grey.shade200,
                      width: selected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(opt['emoji'], style: const TextStyle(fontSize: 26)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText(
                              opt['label'],
                              isBody: true,
                              fontWeight: FontWeight.w700,
                              color: theme.colorScheme.onSurface,
                            ),
                            AppText(
                              desc,
                              isCaption: true,
                              color: Colors.grey.shade500,
                            ),
                          ],
                        ),
                      ),
                      AppText(
                        'Rs ${(opt['price'] as double).toStringAsFixed(0)}',
                        isBody: true,
                        fontWeight: FontWeight.w800,
                        color: selected
                            ? AppColors.primary
                            : theme.colorScheme.onSurface,
                      ),
                      const SizedBox(width: 8),
                      AnimatedOpacity(
                        duration: const Duration(milliseconds: 180),
                        opacity: selected ? 1.0 : 0.0,
                        child: const Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.primary,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
      
            const SizedBox(height: 8),
      
            // Total + Add button
            Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      'total'.tr,
                      isCaption: true,
                      color: Colors.grey,
                    ),
                    AppText(
                      'Rs ${_price.toStringAsFixed(0)}',
                      isHeading: true,
                      color: AppColors.primary,
                    ),
                  ],
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _addToCart,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    child: AppText(
                      'cylinder_add_button'.tr,
                      isButton: true,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _addToCart() {
    final isUrdu = Get.find<LanguageController>().isUrdu.value;
    final size = _selected['size'] as String;
    final sizeLabel = _selected['label'] as String;

     final alreadyAdded = Get.find<CartController>().cartItems.any(
    (item) => item.product.id == 'cylinder_$size',
  );

  if (alreadyAdded) {
    Navigator.pop(context);

    

    WidgetHelpers.warningSnackbar('already_in_cart'.tr, '${'cylinder'.tr} ${'already_in_cart_msg'.tr}');

    return;
  }

    // Synthetic product — no Appwrite fetch needed
    final product = ProductModel(
      id: 'cylinder_$size',
      name: isUrdu ? 'سلنڈر ری فل ($sizeLabel)' : 'Cylinder Refill ($sizeLabel)',
      nameUr: 'سلنڈر ری فل ($sizeLabel)',
      price: _price,
      imageId: 'assets/images/cylinder.png',
      categoryId: widget.categoryId,
      description: isUrdu ? 'سلنڈر ری فل سروس — $sizeLabel' : 'Cylinder refill service — $sizeLabel',
      unit: size,
      isAvailable: true,
      stock: 999,
      serviceType: ServiceType.cylinder,
      cylinderSize: size,
    );

    Get.find<CartController>().addToCart(
      product: product,
      quantity: 1,
      serviceData: CylinderServiceData(size: size),
    );

    Navigator.pop(context);

    // Use WidgetHelpers for consistent snackbar
    WidgetHelpers.successSnackbar(
      '${'added'.tr}!',
      '${'cylinder_added_cart'.tr} ($sizeLabel)',
    );
  }
}