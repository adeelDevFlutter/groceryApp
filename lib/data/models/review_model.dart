// lib/data/models/review_model.dart
//
// REVIEWS / RATINGS (muse branch, Dec 2026).
//
// Appwrite collection `reviews` — Aadi console se banayega
// (steps PR #1 body mein). Collection na ho to app chalta hai —
// repository 404 par khaali list deta hai, crash nahi.
//
// Aik user aik product par AIK hi review de sakta hai — dobara
// likhe to purana update hota hai (productId + userId se dhoond
// kar). Is liye average hamesha sahi rehta hai (double count nahi).

import 'package:flutter/foundation.dart';

class ReviewModel {
  final String id;
  final String productId;
  final String userId;
  final String userName;
  final int rating; // 1-5
  final String comment;
  final DateTime createdAt;

  const ReviewModel({
    required this.id,
    required this.productId,
    required this.userId,
    required this.userName,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  /// Naam ke initials — avatar circle ke liye.
  String get initials {
    final trimmed = userName.trim();
    if (trimmed.isEmpty) return '?';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return (parts.first.substring(0, 1) +
            parts.last.substring(0, 1))
        .toUpperCase();
  }

  factory ReviewModel.fromMap(
    Map<String, dynamic> m,
    String id,
  ) {
    if (m['data'] is Map) {
      m = Map<String, dynamic>.from(m['data'] as Map);
    }
    int rating = 1;
    final raw = m['rating'];
    if (raw is num) {
      rating = raw.toInt();
    } else if (raw is String) {
      rating = int.tryParse(raw) ?? 1;
    }
    final createdAtValue = m['\$createdAt']?.toString();
    return ReviewModel(
      id: id,
      productId: m['productId']?.toString() ?? '',
      userId: m['userId']?.toString() ?? '',
      userName: m['userName']?.toString().trim().isNotEmpty == true
          ? m['userName'].toString()
          : 'Customer',
      rating: rating.clamp(1, 5),
      comment: m['comment']?.toString() ?? '',
      createdAt: createdAtValue != null
          ? DateTime.tryParse(createdAtValue) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'userId': userId,
      'userName': userName,
      'rating': rating,
      'comment': comment,
    };
  }
}

/// Aik product ki rating summary — reviews se compute hoti hai.
class ReviewSummary {
  final String productId;

  /// Kul reviews.
  final int count;

  /// Average 0-5 (koi review na ho to 0.0).
  final double average;

  /// counts[1..5] — har star kitne reviews.
  final Map<int, int> counts;

  const ReviewSummary({
    required this.productId,
    required this.count,
    required this.average,
    required this.counts,
  });

  factory ReviewSummary.fromReviews(
    String productId,
    List<ReviewModel> reviews,
  ) {
    final counts = {1: 0, 2: 0, 3: 0, 4: 0, 5: 0};
    var total = 0;
    for (final r in reviews) {
      counts[r.rating] = (counts[r.rating] ?? 0) + 1;
      total += r.rating;
    }
    return ReviewSummary(
      productId: productId,
      count: reviews.length,
      average: reviews.isEmpty ? 0.0 : total / reviews.length,
      counts: counts,
    );
  }

  /// Khaali summary — koi review nahi.
  factory ReviewSummary.empty(String productId) {
    return ReviewSummary(
      productId: productId,
      count: 0,
      average: 0.0,
      counts: const {1: 0, 2: 0, 3: 0, 4: 0, 5: 0},
    );
  }

  /// Aik decimal — "4.5".
  String get averageLabel => average.toStringAsFixed(1);

  /// 5★ ka hissa (0.0-1.0) — distribution bar ke liye.
  double shareOf(int stars) {
    if (count == 0) return 0.0;
    return (counts[stars] ?? 0) / count;
  }
}
