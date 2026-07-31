// import 'package:flutter/material.dart';
// import 'package:grocery_app/data/models/product_model.dart';

// import '../../../shared/widgets/quantity_selector.dart';

// class ProductView extends StatelessWidget {
//   const ProductView({super.key, required ProductModel product});

//   @override
//   Widget build(BuildContext context) {

//     return Scaffold(

//       backgroundColor: Colors.white,

//       body: Stack(

//         children: [

//           SingleChildScrollView(

//             child: Column(

//               crossAxisAlignment:
//                   CrossAxisAlignment.start,

//               children: [

//                 Stack(

//                   children: [

//                     Hero(

//                       tag: "productImage",

//                       child: Container(

//                         height: 380,
//                         width: double.infinity,

//                         decoration: const BoxDecoration(

//                           image: DecorationImage(

//                             image: NetworkImage(
//                               "https://images.unsplash.com/photo-1523049673857-eb18f1d7b578",
//                             ),

//                             fit: BoxFit.cover,
//                           ),
//                         ),
//                       ),
//                     ),

//                     Positioned(

//                       top: 50,
//                       left: 20,

//                       child: CircleAvatar(

//                         backgroundColor:
//                             Colors.white,

//                         child: IconButton(

//                           onPressed: () {
//                             Navigator.pop(context);
//                           },

//                           icon: const Icon(
//                             Icons.arrow_back,
//                           ),
//                         ),
//                       ),
//                     ),

//                   ],
//                 ),

//                 Padding(

//                   padding: const EdgeInsets.all(24),

//                   child: Column(

//                     crossAxisAlignment:
//                         CrossAxisAlignment.start,

//                     children: [

//                       Row(

//                         mainAxisAlignment:
//                             MainAxisAlignment
//                                 .spaceBetween,

//                         children: [

//                           const Expanded(

//                             child: Text(

//                               "Fresh Avocado",

//                               style: TextStyle(
//                                 fontSize: 30,
//                                 fontWeight:
//                                     FontWeight.bold,
//                               ),
//                             ),
//                           ),

//                           const QuantitySelector(),

//                         ],
//                       ),

//                       const SizedBox(height: 18),

//                       Row(

//                         children: [

//                           const Text(

//                             "\$12",

//                             style: TextStyle(
//                               fontSize: 28,
//                               color: Colors.green,
//                               fontWeight:
//                                   FontWeight.bold,
//                             ),
//                           ),

//                           const SizedBox(width: 14),

//                           Text(

//                             "\$15",

//                             style: TextStyle(

//                               decoration:
//                                   TextDecoration
//                                       .lineThrough,

//                               color: Colors.grey.shade600,

//                               fontSize: 18,
//                             ),
//                           ),

//                         ],
//                       ),

//                       const SizedBox(height: 18),

//                       Row(

//                         children: [

//                           const Icon(
//                             Icons.star,
//                             color: Colors.orange,
//                           ),

//                           const SizedBox(width: 6),

//                           const Text(
//                             "4.8",
//                             style: TextStyle(
//                               fontWeight:
//                                   FontWeight.bold,
//                             ),
//                           ),

//                           const SizedBox(width: 8),

//                           Text(
//                             "(320 Reviews)",
//                             style: TextStyle(
//                               color:
//                                   Colors.grey.shade600,
//                             ),
//                           ),

//                         ],
//                       ),

//                       const SizedBox(height: 30),

//                       const Text(

//                         "Description",

//                         style: TextStyle(
//                           fontSize: 22,
//                           fontWeight:
//                               FontWeight.bold,
//                         ),
//                       ),

//                       const SizedBox(height: 14),

//                       Text(

//                         "Fresh organic avocados directly from the farm with premium quality and healthy nutrition.",

//                         style: TextStyle(

//                           height: 1.7,

//                           color: Colors.grey.shade700,

//                           fontSize: 16,
//                         ),
//                       ),

//                       const SizedBox(height: 30),

//                       const Text(

//                         "Nutrition",

//                         style: TextStyle(
//                           fontSize: 22,
//                           fontWeight:
//                               FontWeight.bold,
//                         ),
//                       ),

//                       const SizedBox(height: 18),

//                       Row(

//                         children: [

//                           nutritionCard(
//                             "Calories",
//                             "160",
//                           ),

//                           nutritionCard(
//                             "Fat",
//                             "15g",
//                           ),

//                           nutritionCard(
//                             "Fiber",
//                             "7g",
//                           ),

//                         ],
//                       ),

//                       const SizedBox(height: 120),

//                     ],
//                   ),
//                 ),

//               ],
//             ),
//           ),

//           Positioned(

//             bottom: 0,
//             left: 0,
//             right: 0,

//             child: Container(

//               padding: const EdgeInsets.all(20),

//               decoration: BoxDecoration(

//                 color: Colors.white,

//                 borderRadius:
//                     const BorderRadius.vertical(
//                   top: Radius.circular(30),
//                 ),

//                 boxShadow: [

//                   BoxShadow(
//                     color:
//                         Colors.black.withOpacity(0.06),

//                     blurRadius: 10,
//                   ),
//                 ],
//               ),

//               child: SizedBox(

//                 height: 60,

//                 child: ElevatedButton(

//                   onPressed: () {},

//                   style: ElevatedButton.styleFrom(

//                     backgroundColor: Colors.green,

//                     shape: RoundedRectangleBorder(
//                       borderRadius:
//                           BorderRadius.circular(18),
//                     ),
//                   ),

//                   child: const Text(

//                     "Add To Cart",

//                     style: TextStyle(
//                       fontSize: 18,
//                       color: Colors.white,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ),

//         ],
//       ),
//     );
//   }

//   Widget nutritionCard(
//     String title,
//     String value,
//   ) {

//     return Expanded(

//       child: Container(

//         margin: const EdgeInsets.only(right: 12),

//         padding: const EdgeInsets.all(16),

//         decoration: BoxDecoration(

//           color: Colors.grey.shade100,

//           borderRadius:
//               BorderRadius.circular(18),
//         ),

//         child: Column(

//           children: [

//             Text(

//               value,

//               style: const TextStyle(
//                 fontWeight: FontWeight.bold,
//                 fontSize: 20,
//               ),
//             ),

//             const SizedBox(height: 8),

//             Text(
//               title,
//               style: TextStyle(
//                 color: Colors.grey.shade700,
//               ),
//             ),

//           ],
//         ),
//       ),
//     );
//   }
// }







// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/data/models/product_model.dart';
// import 'package:grocery_app/modules/product/widgets/product_imageSlider.dart';
// import 'package:grocery_app/shared/widgets/quantity_selector.dart';

// import '../../../controllers/product_controller.dart';

// import '../widgets/product_info_section.dart';

// import '../widgets/add_to_cart_section.dart';
// import '../widgets/related_products_section.dart';

// class ProductView extends StatelessWidget {

//   final ProductModel product;

//   const ProductView({
//     super.key,
//     required this.product,
//   });

//   @override
//   Widget build(BuildContext context) {

//     final ProductController controller =
//         Get.find<ProductController>();

//    WidgetsBinding.instance.addPostFrameCallback((_) {

//   controller.initializeProduct(
//     product.id,
//   );
// });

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
//                       product: product,
//                     ),

//                     ProductInfoSection(
//                       product: product,
//                     ),

//                     // QuantitySelector(),

//                     RelatedProductsSection(
//                       currentProduct: product,
//                     ),

//                     const SizedBox(height: 120),

//                   ],
//                 ),
//               ),

//               AddToCartSection(
//                 product: product,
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
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      body: GetBuilder<ProductController>(
        builder: (_) {
          return Stack(
            children: [
              SingleChildScrollView(
                child: Column(
                  children: [
                    ProductImageSlider(
                      product: widget.product,
                    ),

                    ProductInfoSection(
                      product: widget.product,
                    ),

                    // QuantitySelector(),

                    RelatedProductsSection(
                      currentProduct: widget.product,
                    ),

                    const SizedBox(height: 120),
                  ],
                ),
              ),

              AddToCartSection(
                product: widget.product,
              ),
            ],
          );
        },
      ),
    );
  }
}