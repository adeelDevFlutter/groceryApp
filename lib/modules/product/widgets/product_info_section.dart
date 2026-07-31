// import 'package:flutter/material.dart';
// import 'package:grocery_app/data/models/product_model.dart';
// import 'package:grocery_app/shared/widgets/quantity_selector.dart';



// class ProductInfoSection extends StatelessWidget {

//   final ProductModel product;

//   const ProductInfoSection({
//     super.key,
//     required this.product,
//   });

//   @override
//   Widget build(BuildContext context) {

//     return Container(

//       width: double.infinity,

//       padding: const EdgeInsets.all(24),

//       decoration: const BoxDecoration(

//         color: Color(0xFFF8F8F8),

//         borderRadius: BorderRadius.vertical(
//           top: Radius.circular(36),
//         ),
//       ),

//       transform:
//           Matrix4.translationValues(
//         0,
//         -30,
//         0,
//       ),

//       child: Column(

//         crossAxisAlignment:
//             CrossAxisAlignment.start,

//         children: [

//           Row(

//             mainAxisAlignment:
//                 MainAxisAlignment
//                     .spaceBetween,

//             children: [

//               Expanded(

//                 child: Text(

//                   product.name,

//                   style: const TextStyle(
//                     fontSize: 30,
//                     fontWeight:
//                         FontWeight.bold,
//                   ),
//                 ),
//               ),

//               Text(

//                 "\$${product.price}",

//                 style: const TextStyle(
//                   color: Colors.green,
//                   fontSize: 30,
//                   fontWeight:
//                       FontWeight.bold,
//                 ),
//               ),

//             ],
//           ),

//           const SizedBox(height: 10),

// QuantitySelector(),

//           Row(

//             children: [

//               const Icon(
//                 Icons.star,
//                 color: Colors.orange,
//               ),

//               // const SizedBox(width: 6),

//               // Text(

//               //   "${product.rating}",

//               //   style: const TextStyle(
//               //     fontWeight:
//               //         FontWeight.bold,
//               //   ),
//               // ),

//               const SizedBox(width: 6),

//           //     Text(
//           //       "(${product.reviews} Reviews)",
//           //     ),

//           //   ],
//           // ),

//           // const SizedBox(height: 24),

//           const Text(

//             "Description",

//             style: TextStyle(
//               fontSize: 22,
//               fontWeight: FontWeight.bold,
//             ),
//           ),

//           const SizedBox(height: 12),

//           // Text(

//           //   product.description,

//           //   style: TextStyle(
//           //     color: Colors.grey.shade700,
//           //     height: 1.7,
//           //     fontSize: 16,
//           //   ),
//           // ),

//           // const SizedBox(height: 24),

//           const Text(

//             "Nutrition",

//             style: TextStyle(
//               fontSize: 22,
//               fontWeight: FontWeight.bold,
//             ),
//           ),

//           const SizedBox(height: 16),

//           Row(

//             mainAxisAlignment:
//                 MainAxisAlignment
//                     .spaceBetween,

//             children: [

//               nutritionCard("100", "Calories"),

//               nutritionCard("35g", "Protein"),

//               nutritionCard("15%", "Vitamin"),

//             ],
//           ),

//         ],
//       ),
//         ] 
//     ) );
//   }

//   Widget nutritionCard(
//       String value,
//       String title) {

//     return Container(

//       width: 100,

//       padding: const EdgeInsets.all(16),

//       decoration: BoxDecoration(

//         color: Colors.white,

//         borderRadius:
//             BorderRadius.circular(24),
//       ),

//       child: Column(

//         children: [

//           Text(

//             value,

//             style: const TextStyle(
//               color: Colors.green,
//               fontSize: 22,
//               fontWeight:
//                   FontWeight.bold,
//             ),
//           ),

//           const SizedBox(height: 8),

//           Text(title),

//         ],
//       ),
//     );
//   }
// }



// import 'package:flutter/material.dart';
// import 'package:grocery_app/data/models/product_model.dart';

// class ProductInfoSection extends StatelessWidget {
//   final ProductModel product;

//   const ProductInfoSection({super.key, required this.product});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(24),
//       decoration: const BoxDecoration(
//         color: Color(0xFFF8F8F8),
//         borderRadius: BorderRadius.vertical(
//           top: Radius.circular(36),
//         ),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             product.name,
//             style: const TextStyle(
//               fontSize: 28,
//               fontWeight: FontWeight.bold,
//             ),
//           ),

//           const SizedBox(height: 8),

//           Text(
//             "\$${product.price}",
//             style: const TextStyle(
//               fontSize: 22,
//               color: Colors.green,
//               fontWeight: FontWeight.bold,
//             ),
//           ),

//           const SizedBox(height: 16),

//           const Text(
//             "Description",
//             style: TextStyle(
//               fontSize: 18,
//               fontWeight: FontWeight.bold,
//             ),
//           ),

//           const SizedBox(height: 8),

//           Text(product.description),
//         ],
//       ),
//     );
//   }
// }


// lib/modules/product/widgets/product_info_section.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:grocery_app/data/models/product_model.dart';
import 'package:grocery_app/modules/home/widgets/local_categories.dart';
import 'package:readmore/readmore.dart';

class ProductInfoSection extends StatelessWidget {
  final ProductModel product;

  const ProductInfoSection({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final category = LocalCategories.getById(product.categoryId);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
      decoration: const BoxDecoration(
        color: Color(0xFFF8F8F8),
        borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── NAME + PRICE ROW ─────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  product.name,
                  style: const TextStyle(
                      fontSize: 28, fontWeight: FontWeight.bold),
                ),
              ),
              Text(
                'Rs ${product.price.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontSize: 28,
                  color: Color(0xFF4CAF50),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // ── CATEGORY + UNIT BADGES ───────────────────
          Row(
            children: [
              if (category != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: category.bgColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Text(category.emoji,
                          style: const TextStyle(fontSize: 14)),
                      const SizedBox(width: 4),
                      Text(
                        category.name,
                        style: TextStyle(
                          color: category.textColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(width: 8),
              if (product.unit.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE3F2FD),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'per ${product.unit}',
                    style: const TextStyle(
                      color: Color(0xFF1565C0),
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
              const Spacer(),
              // Stock indicator
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: product.stock > 0
                      ? const Color(0xFFE8F5E9)
                      : const Color(0xFFFFEBEE),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  product.stock > 0
                      ? '✅ In Stock'
                      : '❌ Out of Stock',
                  style: TextStyle(
                    color: product.stock > 0
                        ? const Color(0xFF2E7D32)
                        : const Color(0xFFC62828),
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // ── DESCRIPTION ──────────────────────────────
          const Text(
            'Description',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ReadMoreText(
  product.description.isNotEmpty
      ? product.description
      : 'No description available.',
  trimLines: 10,
  trimMode: TrimMode.Line,
  trimCollapsedText: ' Show more',
  trimExpandedText: ' Show less',
  style: TextStyle(
    color: Colors.grey.shade700,
    height: 1.7,
    fontSize: 15,
  ),
  moreStyle: const TextStyle(
    color: Color(0xFF4CAF50),
    fontWeight: FontWeight.bold,
  ),
  lessStyle: const TextStyle(
    color: Color(0xFF4CAF50),
    fontWeight: FontWeight.bold,
  ),
),

          // const SizedBox(height: 24),

          // // ── NUTRITION CARDS ───────────────────────────
          // const Text(
          //   'Nutrition',
          //   style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          // ),
          // const SizedBox(height: 16),
          // Row(
          //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
          //   children: [
          //     _nutritionCard('100', 'Calories'),
          //     _nutritionCard('35g', 'Protein'),
          //     _nutritionCard('15%', 'Vitamin'),
          //   ],
          // ),
        ],
      ),
    );
  }

  Widget _nutritionCard(String value, String title) {
    return Container(
      width: 100,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFF4CAF50),
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(title,
              style: const TextStyle(
                  fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }
}