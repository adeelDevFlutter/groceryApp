// lib/data/reposetories/banner_repository.dart
//
// PUBLICITY BANNER (muse branch, Dec 2026).
//
// FREE TIER: banner fetch aik halki query hai (limit 10,
// sirf active) aur result GetStorage mein 30 minute cache
// hota hai — har home open par reads nahi lagte. Cache
// ho to foran wahi dikhta hai; 30 minute se purana ho to
// background mein taza hota hai. Pull-to-refresh par
// force refresh hota hai (home ka refreshHome isay bhi
// bulata hai — dekhein BannerController.refreshBanners).
//
// Collection/attributes abhi console mein tayyar na hon to
// app CHALTA hai: koi bhi error → cache ya khaali list,
// banner wala hissa home par dikhta hi nahi, featured
// auto-slide waisa hi rehta hai jaisa pehle tha.
//
// READ: raw HTTP (project header) — banners read "Any"
// hain, session ki zaroorat nahi (review repo wala
// tareeqa, SDK ke flat-document masle se bhi bachaav).

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;

import 'package:grocery_app/core/constants/appwrite_constants.dart';
import 'package:grocery_app/core/services/appwrite_service.dart';
import 'package:grocery_app/data/models/banner_model.dart';

class BannerRepository {
  static const String _cacheKey = 'home_banners_cache';
  static const String _cacheAtKey = 'home_banners_cache_at';
  static const Duration _cacheTtl = Duration(minutes: 30);

  final GetStorage _box = GetStorage();

  Map<String, String> get _headers => {
        'X-Appwrite-Project': AppwriteService.projectId,
        'Content-Type': 'application/json',
      };

  /// Cache mein rakhe banners (network ke baghair).
  /// Cache na ho to khaali list.
  List<BannerModel> cachedBanners() {
    try {
      final raw = _box.read(_cacheKey);
      if (raw is! String || raw.isEmpty) return [];
      final list = jsonDecode(raw) as List;
      return list
          .whereType<Map<String, dynamic>>()
          .map(BannerModel.fromMap)
          .where((b) => b.isActive && b.imageId.isNotEmpty)
          .toList();
    } catch (_) {
      return [];
    }
  }

  bool get _cacheFresh {
    final at = _box.read(_cacheAtKey);
    if (at is! int) return false;
    return DateTime.now().millisecondsSinceEpoch - at <
        _cacheTtl.inMilliseconds;
  }

  /// Active banners tartib (sortOrder) ke saath.
  /// Cache taza ho aur [forceRefresh] na ho to network
  /// query bilkul nahi hoti (free-tier reads bachein).
  Future<List<BannerModel>> getActiveBanners({
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && _cacheFresh) return cachedBanners();

    try {
      final banners = await _fetchFromAppwrite();
      if (banners == null) {
        // Error — purana cache hi dikhao, home khaali na ho.
        return cachedBanners();
      }
      await _box.write(
        _cacheKey,
        jsonEncode(banners.map((b) => b.toMap()).toList()),
      );
      await _box.write(
        _cacheAtKey,
        DateTime.now().millisecondsSinceEpoch,
      );
      return banners;
    } catch (e) {
      debugPrint('⚠️ Banner fetch failed: $e');
      return cachedBanners();
    }
  }

  /// Appwrite se fetch. Error par null (caller cache use
  /// karega), kamyabi par list (khaali bhi ho sakti hai —
  /// matlab koi active banner nahi, cache bhi khaali karo).
  Future<List<BannerModel>?> _fetchFromAppwrite() async {
    // Pehle sirf active + tartib wali query. Attributes
    // (isActive/sortOrder) console mein abhi na bane hon
    // to ye query 400 degi — tab saada query par wapas
    // aao aur filter/tartib phone par kar lo, taaki
    // console setup se pehle bhi feature na toote.
    var docs = await _query([
      jsonEncode({
        'method': 'equal',
        'attribute': 'isActive',
        'values': [true],
      }),
      jsonEncode({'method': 'orderAsc', 'attribute': 'sortOrder'}),
      jsonEncode({'method': 'limit', 'values': [10]}),
    ]);
    docs ??= await _query([
      jsonEncode({'method': 'limit', 'values': [10]}),
    ]);
    if (docs == null) return null;

    final banners = docs
        .map(BannerModel.fromMap)
        .where((b) => b.isActive && b.imageId.isNotEmpty)
        .toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return banners;
  }

  Future<List<Map<String, dynamic>>?> _query(
    List<String> queries,
  ) async {
    final uri = Uri.parse(
      '${AppwriteService.endpoint}'
      '/databases/'
      '${AppwriteConstants.databaseId}'
      '/collections/'
      '${AppwriteConstants.bannersCollectionId}'
      '/documents',
    ).replace(queryParameters: {'queries[]': queries});

    final response = await http
        .get(uri, headers: _headers)
        .timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) {
      debugPrint(
        '⚠️ Banners fetch HTTP ${response.statusCode} '
        '(collection/attributes shayad tayyar nahi)',
      );
      return null;
    }
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    return (body['documents'] as List? ?? [])
        .whereType<Map<String, dynamic>>()
        .toList();
  }
}
