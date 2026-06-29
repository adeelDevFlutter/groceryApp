import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/product_controller.dart';
import 'package:grocery_app/modules/home/widgets/local_categories.dart';
import 'package:grocery_app/data/models/category_model.dart';

class AllCategoriesView extends StatelessWidget {
  const AllCategoriesView({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<ProductController>();

    return Scaffold(
      backgroundColor: const Color(0xFFF2F5F0),
      appBar: AppBar(
       backgroundColor: Colors.transparent,
        forceMaterialTransparency: true,
        elevation: 0,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,),
       
        leading: GestureDetector(
          onTap: () => Get.back(),
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.arrow_back_ios_new,
                size: 18, color: Color(0xFF1A1A2E)),
          ),
        ),
        title: const Row(
          children: [
            Text('🗂️', style: TextStyle(fontSize: 20)),
            SizedBox(width: 8),
            Text(
              'All Categories',
              style: TextStyle(
                color: Color(0xFF1A1A2E),
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: Colors.grey[100]),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Count
            // Text(
            //   '${LocalCategories.all.length} categories available',
            //   style: TextStyle(
            //       fontSize: 13,
            //       color: Colors.grey[600],
            //       fontWeight: FontWeight.w500),
            // ),
            // const SizedBox(height: 16),

            // Categories grid
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 1.1,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
              ),
              itemCount: LocalCategories.all.length,
              itemBuilder: (_, i) {
                final cat = LocalCategories.all[i];
                // Count products in this category
                final count = ctrl.allProducts
                    .where((p) => p.categoryId == cat.id)
                    .length;
                return _CategoryGridCard(
                  category: cat,
                  productCount: count,
                  onTap: () => Get.toNamed(
                    '/category-items',
                    arguments: cat,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryGridCard extends StatelessWidget {
  final CategoryModel category;
  final int productCount;
  final VoidCallback onTap;

  const _CategoryGridCard({
    required this.category,
    required this.productCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Emoji circle
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: category.bgColor,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  category.emoji,
                  style: const TextStyle(fontSize: 30),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Name
            Text(
              category.name,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 14,
                color: Color(0xFF1A1A2E),
              ),
            ),
            const SizedBox(height: 4),

            // Product count badge
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: category.bgColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '$productCount item${productCount != 1 ? 's' : ''}',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: category.textColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}