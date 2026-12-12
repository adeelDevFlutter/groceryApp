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

