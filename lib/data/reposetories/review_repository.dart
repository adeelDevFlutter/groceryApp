// lib/data/reposetories/review_repository.dart
//
// REVIEWS / RATINGS (muse branch, Dec 2026).
//
// Appwrite collection `reviews` — Aadi console se banayega
// (steps PR #1 body mein). Collection ya attribute na ho to
// app CHALTA hai:
//   - list: 404 / koi bhi error → khaali list (UI "koi review
//     nahi" dikhata hai, crash nahi).
//   - submit: 404 → false (controller user ko batata hai ke
//     reviews abhi tayyar nahi — order/review ke ilawa kuch
//     nahi rukta).
//
// FREE TIER: aik product ke reviews SIRF tab fetch hote hain jab
// product detail khule (per-product aik query, limit 100).
// Controller result 5 minute cache karta hai — dobara khulne par
// dobara query nahi. Home/list par koi review query NAHI hoti.
//
// READ: raw HTTP (project header) — reviews read "Any" hain, is
// liye session ki zaroorat nahi (product repo wala tareeqa).
// WRITE: AppwriteService.client.call (session wala transport) —
// OrderRepository wala tareeqa, kyunke SDK ka `Document.fromMap`
// flat documents theek se nahi parhta (OrderRepository header
// note 9 dekhein) — response raw flat JSON se parho.

import 'dart:convert';

import 'package:appwrite/appwrite.dart';
import 'package:appwrite/src/enums.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'package:grocery_app/core/constants/appwrite_constants.dart';
import 'package:grocery_app/core/services/appwrite_service.dart';
import 'package:grocery_app/data/models/review_model.dart';

class ReviewRepository {
  Map<String, String> get _headers => {
        'X-Appwrite-Project': AppwriteService.projectId,
        'Content-Type': 'application/json',
      };

  Uri _buildUri({required List<String> queries}) {
    return Uri.parse(
      '${AppwriteService.endpoint}'
      '/databases/'
      '${AppwriteConstants.databaseId}'
      '/collections/'
      '${AppwriteConstants.reviewsCollectionId}'
      '/documents',
    ).replace(
      queryParameters: {'queries[]': queries},
    );
  }

  /// Aik product ke saare reviews (naye pehle).
  /// Collection na ho / network error → [] (khaali, crash nahi).
  Future<List<ReviewModel>> getReviewsForProduct(
    String productId,
  ) async {
    final clean = productId.trim();
    if (clean.isEmpty) return [];

    try {
      final uri = _buildUri(
        queries: [
          jsonEncode({
            'method': 'equal',
            'attribute': 'productId',
            'values': [clean],
          }),
          jsonEncode({
            'method': 'orderDesc',
            'attribute': '\$createdAt',
          }),
          jsonEncode({
            'method': 'limit',
            'values': [100],
          }),
        ],
      );
      final response = await http.get(uri, headers: _headers);
      if (response.statusCode != 200) {
        // 404 = collection abhi bani nahi — khaali list.
        debugPrint(
          '⚠️ Reviews fetch HTTP ${response.statusCode} '
          'for $clean (collection shayad bani nahi)',
        );
        return [];
      }
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final docs = (body['documents'] as List? ?? [])
          .whereType<Map>()
          .map((d) => Map<String, dynamic>.from(d))
          .toList();
      return docs
          .map((d) => ReviewModel.fromMap(
                d,
                d['\$id']?.toString() ?? '',
              ))
          .toList();
    } catch (e) {
      debugPrint('❌ Reviews fetch error: $e');
      return [];
    }
  }

  /// Is user ne is product par pehle review diya hai?
  /// Milay to wo review (update ke liye), warna null.
  /// Collection na ho / error → null (phir create try hoga).
  Future<ReviewModel?> getMyReview({
    required String productId,
    required String userId,
  }) async {
    try {
      final uri = _buildUri(
        queries: [
          jsonEncode({
            'method': 'equal',
            'attribute': 'productId',
            'values': [productId],
          }),
          jsonEncode({
            'method': 'equal',
            'attribute': 'userId',
            'values': [userId],
          }),
          jsonEncode({
            'method': 'limit',
            'values': [1],
          }),
        ],
      );
      final response = await http.get(uri, headers: _headers);
      if (response.statusCode != 200) return null;
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final docs = (body['documents'] as List? ?? [])
          .whereType<Map>()
          .toList();
      if (docs.isEmpty) return null;
      final d = Map<String, dynamic>.from(docs.first);
      return ReviewModel.fromMap(d, d['\$id']?.toString() ?? '');
    } catch (e) {
      debugPrint('❌ My review lookup error: $e');
      return null;
    }
  }

  /// Review do — ya purana update karo (aik user, aik review).
  ///
  /// Pehle productId + userId se dhoondho: mila to updateDocument,
  /// na mila to createDocument. Permissions: parh koi bhi sakta
  /// hai (read Any), badal/delete sirf apna review (user:).
  /// Collection na ho (404) → false — app crash nahi karta.
  Future<ReviewModel?> submitReview({
    required String productId,
    required String userId,
    required String userName,
    required int rating,
    required String comment,
  }) async {
    final safeRating = rating.clamp(1, 5);
    final data = {
      'productId': productId,
      'userId': userId,
      'userName': userName.trim().isEmpty ? 'Customer' : userName.trim(),
      'rating': safeRating,
      'comment': comment.trim(),
    };

    try {
      final existing = await getMyReview(
        productId: productId,
        userId: userId,
      );

      if (existing != null) {
        final res = await AppwriteService.client.call(
          HttpMethod.patch,
          path:
              '/databases/${AppwriteConstants.databaseId}/collections/${AppwriteConstants.reviewsCollectionId}/documents/${existing.id}',
          params: {'data': data},
          headers: {'content-type': 'application/json'},
        );
        final updated = Map<String, dynamic>.from(res.data as Map);
        return ReviewModel.fromMap(
          updated,
          updated['\$id']?.toString() ?? existing.id,
        );
      }

      final res = await AppwriteService.client.call(
        HttpMethod.post,
        path:
            '/databases/${AppwriteConstants.databaseId}/collections/${AppwriteConstants.reviewsCollectionId}/documents',
        params: {
          'documentId': ID.unique(),
          'data': data,
          'permissions': [
            Permission.read(Role.any()),
            Permission.update(Role.user(userId)),
            Permission.delete(Role.user(userId)),
          ],
        },
        headers: {'content-type': 'application/json'},
      );
      final created = Map<String, dynamic>.from(res.data as Map);
      return ReviewModel.fromMap(
        created,
        created['\$id']?.toString() ?? '',
      );
    } on AppwriteException catch (e) {
      // 404 = collection abhi bani nahi. 401 = session nahi.
      debugPrint('❌ Submit review ${e.code}: ${e.message}');
      return null;
    } catch (e) {
      debugPrint('❌ Submit review error: $e');
      return null;
    }
  }
}
