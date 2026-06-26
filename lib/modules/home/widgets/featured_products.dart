import 'package:flutter/material.dart';
import 'package:grocery_app/widgets/product_card.dart';


class ProductSection extends StatelessWidget {
  final String title;
  final List products;

  const ProductSection({
    super.key,
    required this.title,
    required this.products,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 10),

        SizedBox(
          height: 220,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: products.length,
            itemBuilder: (_, i) {
              return ProductCard(product: products[i]);
            },
          ),
        ),
      ],
    );
  }
}






// class ProductCard extends StatelessWidget {
//   final Map product;

//   const ProductCard({super.key, required this.product});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width: 150,
//       margin: const EdgeInsets.only(right: 12),
//       padding: const EdgeInsets.all(10),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: const [
//           BoxShadow(color: Colors.black12, blurRadius: 6),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [

//           Expanded(
//             child: Image.network(product['image']),
//           ),

//           const SizedBox(height: 8),

//           Text(
//             product['name'],
//             maxLines: 1,
//             overflow: TextOverflow.ellipsis,
//           ),

//           Text(
//             "Rs ${product['price']}",
//             style: const TextStyle(
//               fontWeight: FontWeight.bold,
//             ),
//           ),

//           const Spacer(),

//           ElevatedButton(
//             onPressed: () {},
//             child: const Text("Add"),
//           )
//         ],
//       ),
//     );
//   }
// }