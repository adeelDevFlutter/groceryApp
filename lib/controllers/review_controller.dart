// lib/controllers/review_controller.dart
//
// REVIEWS / RATINGS (muse branch, Dec 2026).
//
// Per-product cache: aik product ke reviews aik dafa fetch hone
// ke baad 5 minute tak cache mein rehte hain — detail dobara
// khulne par Appwrite query dobara nahi hoti (free tier).
// Home/list par koi query NAHI — card sirf wohi average dikhata
// hai jo pehle se cache mein ho (detail se aaya hua).

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import 'package:grocery_app/controllers/profile_controllers.dart';
import 'package:grocery_app/core/services/appwrite_auth_service.dart';
import 'package:grocery_app/data/models/review_model.dart';
import 'package:grocery_app/data/reposetories/review_repository.dart';

class _CachedReviews {
  final List<ReviewModel> reviews;
  final DateTime fetchedAt;

  const _CachedReviews(this.reviews, this.fetchedAt);

  ReviewSummary summary(String productId) =>
      ReviewSummary.fromReviews(productId, reviews);
}

class ReviewController extends GetxController {
  final ReviewRepository _repo = ReviewRepository();

  /// Cache 5 minute — us ke baad dobara fetch.
  static const _cacheTtl = Duration(minutes: 5);

  final Map<String, _CachedReviews> _cache = {};
  final Map<String, bool> _loading = {};

  bool isLoading(String productId) => _loading[productId] ?? false;

  /// Cached summary — null matlab abhi fetch hua hi nahi.
  /// Card isay hi istemal karta hai (koi query nahi karta).
  ReviewSummary? cachedSummary(String productId) {
    final cached = _cache[productId];
    if (cached == null) return null;
    if (DateTime.now().difference(cached.fetchedAt) > _cacheTtl) {
      return null;
    }
    return cached.summary(productId);
  }

  List<ReviewModel> cachedReviews(String productId) {
    final cached = _cache[productId];
    if (cached == null) return const [];
    if (DateTime.now().difference(cached.fetchedAt) > _cacheTtl) {
      return const [];
    }
    return cached.reviews;
  }

  /// Product detail khulne par aik dafa — cache fresh ho to
  /// dobara query nahi.
  Future<void> loadReviews(String productId) async {
    final clean = productId.trim();
    if (clean.isEmpty) return;
    if (_loading[clean] == true) return;
    final cached = _cache[clean];
    if (cached != null &&
        DateTime.now().difference(cached.fetchedAt) <= _cacheTtl) {
      return;
    }
    _loading[clean] = true;
    update();
    try {
      final reviews = await _repo.getReviewsForProduct(clean);
      _cache[clean] = _CachedReviews(reviews, DateTime.now());
    } finally {
      _loading[clean] = false;
      update();
    }
  }

  /// Is user ka is product par review (agar cache mein ho).
  ReviewModel? myReview(String productId) {
    final userId = AppwriteAuthService.currentUserId;
    if (userId == null) return null;
    for (final r in cachedReviews(productId)) {
      if (r.userId == userId) return r;
    }
    return null;
  }

  /// Review submit karo — guest nahi de sakta.
  /// Kamyabi par cache foran update hota hai (average + count
  /// + list aik hi waqt par badalte hain, dobara query nahi).
  /// Null matlab collection abhi bani nahi / session nahi.
  Future<ReviewModel?> submitReview({
    required String productId,
    required int rating,
    required String comment,
  }) async {
    final firebaseUser = FirebaseAuth.instance.currentUser;
    if (firebaseUser == null) return null;

    final appwriteUserId =
        await AppwriteAuthService.ensureSessionForCurrentUser(
      firebaseEmail: firebaseUser.email,
    );
    if (appwriteUserId == null) return null;

    String userName = '';
    try {
      userName = Get.find<ProfileController>().name.trim();
    } catch (_) {}
    if (userName.isEmpty) {
      userName = firebaseUser.displayName?.trim() ?? '';
    }
    if (userName.isEmpty && (firebaseUser.email ?? '').isNotEmpty) {
      userName = firebaseUser.email!.split('@').first;
    }

    final saved = await _repo.submitReview(
      productId: productId,
      userId: appwriteUserId,
      userName: userName,
      rating: rating,
      comment: comment,
    );
    if (saved == null) return null;

    // Cache update — purana review ho to replace, warna add.
    final cached = _cache[productId];
    final reviews = List<ReviewModel>.from(
      cached?.reviews ?? const <ReviewModel>[],
    );
    final idx = reviews.indexWhere((r) => r.id == saved.id);
    if (idx >= 0) {
      reviews[idx] = saved;
    } else {
      reviews.insert(0, saved);
    }
    // Naye review ke baad sort: naye pehle.
    reviews.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    _cache[productId] = _CachedReviews(reviews, DateTime.now());
    update();
    return saved;
  }

  /// Kisi product ki cache saaf karo (zaroorat par).
  void invalidate(String productId) {
    _cache.remove(productId);
    update();
  }

  @visibleForTesting
  void debugSeedForTest(String productId, List<ReviewModel> reviews) {
    _cache[productId] = _CachedReviews(reviews, DateTime.now());
  }
}
