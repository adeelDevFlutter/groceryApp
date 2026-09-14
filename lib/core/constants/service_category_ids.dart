// lib/core/constants/service_category_ids.dart
class ServiceCategories {
  static const String cylinder  = '6a8da13c001b5ac6bb83';
  static const String photocopy = '6a8da1530029f123725c';

  static bool isCylinder(String id)  => id == cylinder;
  static bool isPhotocopy(String id) => id == photocopy;
}