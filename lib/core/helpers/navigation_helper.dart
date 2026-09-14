import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/core/constants/service_category_ids.dart';
import 'package:grocery_app/core/constants/widgetHelpers.dart';
import 'package:grocery_app/core/services/cylinder_order_sheet.dart';
import 'package:grocery_app/core/services/photocopy_order_sheet.dart';
import 'package:grocery_app/data/models/category_model.dart';
import 'package:grocery_app/data/models/product_model.dart';
import 'package:grocery_app/modules/product/views/product_view.dart';


class NavigationHelper {
  NavigationHelper._();

  static void _openCylinderSheet(BuildContext context, String categoryId) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => CylinderOrderSheet(categoryId: categoryId),
  );
}

static void _openPhotocopySheet(BuildContext context, String categoryId) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => PhotocopyOrderSheet(categoryId: categoryId),
  );
}

static bool handleCategoryTap({
  required BuildContext context,
  required String categoryId,
}) {
  if (ServiceCategories.isCylinder(categoryId)) {
    _openCylinderSheet(context, categoryId);
    return true;
  }
  if (ServiceCategories.isPhotocopy(categoryId)) {
    _openPhotocopySheet(context, categoryId);
    return true;
  }
  return false;
}

static void openProduct(ProductModel product) {
  Get.to(
    () => ProductView(product: product),
  );
}
}