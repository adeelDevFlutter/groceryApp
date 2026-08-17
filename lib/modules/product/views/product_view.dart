


// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/controllers/product_controller.dart';
// import 'package:grocery_app/data/models/product_model.dart';
// import 'package:grocery_app/modules/product/widgets/add_to_cart_section.dart';
// import 'package:grocery_app/modules/product/widgets/product_imageSlider.dart';
// import 'package:grocery_app/modules/product/widgets/product_info_section.dart';
// import 'package:grocery_app/modules/product/widgets/related_products_section.dart';

// class ProductView extends StatefulWidget {
//   final ProductModel product;

//   const ProductView({
//     super.key,
//     required this.product,
//   });

//   @override
//   State<ProductView> createState() => _ProductViewState();
// }

// class _ProductViewState extends State<ProductView> {
//   late final ProductController controller;

//   @override
//   void initState() {
//     super.initState();

//     controller = Get.find<ProductController>();

//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       controller.initializeProduct(widget.product.id);
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF8F8F8),
//       body: GetBuilder<ProductController>(
//         builder: (_) {
//           return Stack(
//             children: [
//               SingleChildScrollView(
//                 child: Column(
//                   children: [
//                     ProductImageSlider(
//                       product: widget.product,
//                     ),

//                     ProductInfoSection(
//                       product: widget.product,
//                     ),

//                     // QuantitySelector(),

//                     RelatedProductsSection(
//                       currentProduct: widget.product,
//                     ),

//                     const SizedBox(height: 120),
//                   ],
//                 ),
//               ),

//               AddToCartSection(
//                 product: widget.product,
//               ),
//             ],
//           );
//         },
//       ),
//     );
//   }
// }



import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/product_controller.dart';
import 'package:grocery_app/core/constants/app_colors.dart';
import 'package:grocery_app/data/models/product_model.dart';
import 'package:grocery_app/modules/product/widgets/add_to_cart_section.dart';
import 'package:grocery_app/modules/product/widgets/product_imageSlider.dart';

import 'package:grocery_app/modules/product/widgets/product_info_section.dart';
import 'package:grocery_app/modules/product/widgets/related_products_section.dart';

class ProductView extends StatefulWidget {
  final ProductModel product;

  const ProductView({
    super.key,
    required this.product,
  });

  @override
  State<ProductView> createState() => _ProductViewState();
}

class _ProductViewState extends State<ProductView> {
  late final ProductController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.find<ProductController>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.initializeProduct(widget.product.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: GetBuilder<ProductController>(
        builder: (_) {
          return Stack(
            children: [
              SingleChildScrollView(
                child: Column(
                  children: [
                    ProductImageSlider(product: widget.product),
                    ProductInfoSection(product: widget.product),
                    RelatedProductsSection(currentProduct: widget.product),
                    const SizedBox(height: 120),
                  ],
                ),
              ),
              AddToCartSection(product: widget.product),
            ],
          );
        },
      ),
    );
  }
}