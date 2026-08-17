



// // lib/shared/widgets/product_image_slider.dart
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/controllers/favourate_controller.dart';
// import 'package:grocery_app/core/constants/app_colors.dart';
// import 'package:grocery_app/core/helpers/appwrite_helper.dart';
// import 'package:grocery_app/core/theme/app_colors.dart';
// import 'package:grocery_app/data/models/product_model.dart';
// import 'package:grocery_app/modules/product/widgets/facourite_button.dart';
// import '../../../controllers/product_controller.dart';


// class ProductImageSlider extends StatelessWidget {
//   final ProductModel product;

//   const ProductImageSlider({super.key, required this.product});

//   @override
//   Widget build(BuildContext context) {
//     final ProductController controller = Get.find<ProductController>();

//     // A product has one imageId; wrap it so PageView still works
//     // (easy to extend later if you support multiple images)
//     final images = [product.imageId];

//     return SizedBox(
//       height: 420,
//       child: Stack(
//         children: [
//           PageView.builder(
//   itemCount: 1,  // single image for now
//   onPageChanged: controller.changeImage,
//   itemBuilder: (context, index) {
//     return Hero(
//       tag: 'card_${product.id}',  // ← must match ProductCard exactly
//       child: Container(
//         decoration: BoxDecoration(
//           image: DecorationImage(
//             image: NetworkImage(
//               AppwriteHelper.getImageUrl(product.imageId),  // ← build real URL
//             ),
//             fit: BoxFit.cover,
//           ),
//         ),
//       ),
//     );
//   },
// ),

//           // TOP BUTTONS
//        Positioned(
//   top: 60,
//   left: 20,
//   right: 20,
//   child: Row(
//     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//     children: [
//       circleButton(icon: Icons.arrow_back, onTap: () => Get.back()),

//       FavouriteButton(
//         product: product,
//         // size omitted → uses padding-based sizing, matches circleButton
//         padding: const EdgeInsets.all(12),
//         borderRadius: 18,
//         iconSize: 20,
//         unfavColor: AppColors.surfaceDark,
//       ),
//     ],
//   ),
// ),

//           // DOTS
//           Positioned(
//             bottom: 20,
//             left: 0,
//             right: 0,
//             child: GetBuilder<ProductController>(
//               builder: (ctrl) => Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: List.generate(images.length, (index) {
//                   final isActive = ctrl.currentImage == index;
//                   return AnimatedContainer(
//                     duration: const Duration(milliseconds: 300),
//                     margin: const EdgeInsets.symmetric(horizontal: 4),
//                     height: 8,
//                     width: isActive ? 24 : 8,
//                     decoration: BoxDecoration(
//                       color: isActive ? Colors.white : Colors.white54,
//                       borderRadius: BorderRadius.circular(20),
//                     ),
//                   );
//                 }),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget circleButton({required IconData icon, required VoidCallback onTap, Color? iconColor}) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         padding: const EdgeInsets.all(12),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(18),
//         ),
//         child: Icon(icon, color: iconColor),
//       ),
//     );
//   }
// }



import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/favourate_controller.dart';
import 'package:grocery_app/core/constants/app_colors.dart';
import 'package:grocery_app/core/helpers/appwrite_helper.dart';
import 'package:grocery_app/core/theme/app_bar_extension.dart';
import 'package:grocery_app/data/models/product_model.dart';
import 'package:grocery_app/modules/product/widgets/facourite_button.dart';
import 'package:grocery_app/shared/widgets/app_text.dart';
import '../../../controllers/product_controller.dart';

class ProductImageSlider extends StatelessWidget {
  final ProductModel product;

  const ProductImageSlider({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ProductController controller = Get.find<ProductController>();
    final images = [product.imageId];

    return SizedBox(
      height: 420,
      child: Stack(
        children: [
          PageView.builder(
            itemCount: 1,
            onPageChanged: controller.changeImage,
            itemBuilder: (context, index) {
              return Hero(
                tag: 'card_${product.id}',
                child: Container(
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: NetworkImage(
                        AppwriteHelper.getImageUrl(product.imageId),
                      ),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              );
            },
          ),

          // TOP BUTTONS
          Positioned(
            top: 60,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _circleButton(
                  icon: Icons.arrow_back,
                  onTap: () => Get.back(),
                  backgroundColor: theme.cardColor,
                  iconColor: theme.colorScheme.onSurface,
                ),
                FavouriteButton(
                  product: product,
                  padding: const EdgeInsets.all(12),
                  borderRadius: 18,
                  iconSize: 20,
                  unfavColor: theme.cardColor,
                ),
              ],
            ),
          ),

          // DOTS
          Positioned(
            bottom: 20,
            left: 0,
            right: 0,
            child: GetBuilder<ProductController>(
              builder: (ctrl) => Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(images.length, (index) {
                  final isActive = ctrl.currentImage == index;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    height: 8,
                    width: isActive ? 24 : 8,
                    decoration: BoxDecoration(
                      color: isActive ? Colors.white : Colors.white54,
                      borderRadius: BorderRadius.circular(20),
                    ),
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _circleButton({
    required IconData icon,
    required VoidCallback onTap,
    required Color backgroundColor,
    Color? iconColor,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 10,
            ),
          ],
        ),
        child: Icon(icon, color: iconColor ?? Colors.black),
      ),
    );
  }
}