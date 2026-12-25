// lib/widgets/star_rating.dart
//
// REVIEWS (muse branch, Dec 2026).
//
// Chhota reusable star display — product card, product detail,
// review cards sab yahi istemal karte hain. Sirf display hai
// (tap nahi) — star picker WriteReviewSheet mein alag hai.

import 'package:flutter/material.dart';

class StarRating extends StatelessWidget {
  /// 0.0 – 5.0 (average ho sakta hai).
  final double rating;
  final double size;
  final Color color;
  final Color emptyColor;

  const StarRating({
    super.key,
    required this.rating,
    this.size = 16,
    this.color = const Color(0xFFFFB300),
    this.emptyColor = const Color(0xFFE0E0E0),
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final starValue = rating - i;
        IconData icon;
        Color iconColor;
        if (starValue >= 0.75) {
          icon = Icons.star_rounded;
          iconColor = color;
        } else if (starValue >= 0.25) {
          icon = Icons.star_half_rounded;
          iconColor = color;
        } else {
          icon = Icons.star_border_rounded;
          iconColor = emptyColor;
        }
        return Icon(icon, size: size, color: iconColor);
      }),
    );
  }
}

/// Average + count — "★ 4.5 (23)" jaisa compact chip.
/// Rating na ho (count 0) to kuch nahi dikhata (SizedBox).
class RatingChip extends StatelessWidget {
  final double average;
  final int count;
  final double starSize;

  const RatingChip({
    super.key,
    required this.average,
    required this.count,
    this.starSize = 13,
  });

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return const SizedBox.shrink();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.star_rounded,
          size: starSize + 2,
          color: const Color(0xFFFFB300),
        ),
        const SizedBox(width: 2),
        Text(
          average.toStringAsFixed(1),
          style: TextStyle(
            fontSize: starSize,
            fontWeight: FontWeight.w700,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        const SizedBox(width: 3),
        Text(
          '($count)',
          style: TextStyle(
            fontSize: starSize - 1,
            fontWeight: FontWeight.w500,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }
}
