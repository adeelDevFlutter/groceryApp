import 'package:flutter/material.dart';

class CategorySlider extends StatelessWidget {
  final List categories;

  const CategorySlider({super.key, required this.categories});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 90,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        itemBuilder: (_, i) {
          final cat = categories[i];

          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundImage: NetworkImage(cat['image']),
                ),
                const SizedBox(height: 6),
                Text(cat['name']),
              ],
            ),
          );
        },
      ),
    );
  }
}