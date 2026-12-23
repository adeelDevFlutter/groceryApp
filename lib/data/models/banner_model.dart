// lib/data/models/banner_model.dart
//
// PUBLICITY BANNER (muse branch, Dec 2026 — Aadi approved
// 2026-12-23). Admin panel se control hota hai: picture,
// on/off (isActive), tartib (sortOrder) aur tap action.
// App update ki zaroorat nahi — banner Appwrite `banners`
// collection se aata hai, picture product_images bucket se.
//
// actionType: 'assistant' (Grocery Assistant khule),
// 'whatsapp' (shop WhatsApp khule), 'category'
// (actionValue = category ID), 'none' (tap par kuch nahi).

import 'package:grocery_app/core/helpers/appwrite_helper.dart';

class BannerModel {
  final String id;
  final String imageId;
  final String title;
  final bool isActive;
  final int sortOrder;
  final String actionType;
  final String actionValue;

  const BannerModel({
    required this.id,
    required this.imageId,
    this.title = '',
    this.isActive = true,
    this.sortOrder = 0,
    this.actionType = 'none',
    this.actionValue = '',
  });

  String get imageUrl => AppwriteHelper.getImageUrl(imageId);

  factory BannerModel.fromMap(Map<String, dynamic> map) {
    return BannerModel(
      id: (map['\$id'] ?? map['id'] ?? '').toString(),
      imageId: (map['imageId'] ?? '').toString(),
      title: (map['title'] ?? '').toString(),
      // Attribute abhi console mein na bana ho to banner ko
      // active samjho — purani/adhuri entry chhupana nahi.
      isActive: map['isActive'] == null ? true : map['isActive'] == true,
      sortOrder: (map['sortOrder'] as num?)?.toInt() ?? 0,
      actionType: (map['actionType'] ?? 'none').toString(),
      actionValue: (map['actionValue'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toMap() => {
        '\$id': id,
        'imageId': imageId,
        'title': title,
        'isActive': isActive,
        'sortOrder': sortOrder,
        'actionType': actionType,
        'actionValue': actionValue,
      };
}
