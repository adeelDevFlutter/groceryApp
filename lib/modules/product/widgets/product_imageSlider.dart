// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/data/models/product_model.dart';

// import '../../../controllers/product_controller.dart';


// class ProductImageSlider extends StatelessWidget {

//   final ProductModel product;

//   const ProductImageSlider({
//     super.key,
//     required this.product,
//   });

//   @override
//   Widget build(BuildContext context) {

//     final ProductController controller =
//         Get.find<ProductController>();

//     return SizedBox(

//       height: 420,

//       child: Stack(

//         children: [

//           PageView.builder(

//             itemCount: product.imageId.length,

//             onPageChanged:
//                 controller.changeImage,

//             itemBuilder: (context, index) {

//               return Hero(

//                 tag: product.id,

//                 child: Container(

//                   decoration: BoxDecoration(

//                     image: DecorationImage(

//                       image: NetworkImage(
//                         product.imageId[index],
//                       ),

//                       fit: BoxFit.cover,
//                     ),
//                   ),
//                 ),
//               );
//             },
//           ),

//           /// TOP BUTTONS
//           Positioned(

//             top: 60,
//             left: 20,
//             right: 20,

//             child: Row(

//               mainAxisAlignment:
//                   MainAxisAlignment
//                       .spaceBetween,

//               children: [

//                 circleButton(
//                   icon: Icons.arrow_back,
//                   onTap: () {
//                     Get.back();
//                   },
//                 ),

//                 circleButton(
//                   icon: Icons.favorite_border,
//                   onTap: () {},
//                 ),

//               ],
//             ),
//           ),

//           /// DOTS
//           Positioned(

//             bottom: 20,
//             left: 0,
//             right: 0,

//             child: Row(

//               mainAxisAlignment:
//                   MainAxisAlignment.center,

//               children: List.generate(

//                 product.imageId.length,

//                 (index) {

//                   final isActive =
//                       controller.currentImage ==
//                           index;

//                   return AnimatedContainer(

//                     duration:
//                         const Duration(
//                       milliseconds: 300,
//                     ),

//                     margin:
//                         const EdgeInsets.symmetric(
//                       horizontal: 4,
//                     ),

//                     height: 8,

//                     width:
//                         isActive ? 24 : 8,

//                     decoration: BoxDecoration(

//                       color: isActive
//                           ? Colors.white
//                           : Colors.white54,

//                       borderRadius:
//                           BorderRadius.circular(
//                         20,
//                       ),
//                     ),
//                   );
//                 },
//               ),
//             ),
//           ),

//         ],
//       ),
//     );
//   }

//   Widget circleButton({

//     required IconData icon,
//     required VoidCallback onTap,

//   }) {

//     return GestureDetector(

//       onTap: onTap,

//       child: Container(

//         padding: const EdgeInsets.all(12),

//         decoration: BoxDecoration(

//           color: Colors.white,

//           borderRadius:
//               BorderRadius.circular(18),
//         ),

//         child: Icon(icon),
//       ),
//     );
//   }
// }



// lib/shared/widgets/product_image_slider.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/favourate_controller.dart';
import 'package:grocery_app/core/constants/app_colors.dart';
import 'package:grocery_app/core/helpers/appwrite_helper.dart';
import 'package:grocery_app/data/models/product_model.dart';
import '../../../controllers/product_controller.dart';


class ProductImageSlider extends StatelessWidget {
  final ProductModel product;

  const ProductImageSlider({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final ProductController controller = Get.find<ProductController>();

    // A product has one imageId; wrap it so PageView still works
    // (easy to extend later if you support multiple images)
    final images = [product.imageId];

    return SizedBox(
      height: 420,
      child: Stack(
        children: [
          PageView.builder(
  itemCount: 1,  // single image for now
  onPageChanged: controller.changeImage,
  itemBuilder: (context, index) {
    return Hero(
      tag: 'card_${product.id}',  // ← must match ProductCard exactly
      child: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: NetworkImage(
              AppwriteHelper.getImageUrl(product.imageId),  // ← build real URL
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
                circleButton(icon: Icons.arrow_back, onTap: () => Get.back()),
                // Favourite button — reactive
                GetBuilder<FavouritesController>(
  builder: (favCtrl) {
    final isFav = favCtrl.isFavourite(product.id);
    return circleButton(
      icon: isFav
          ? Icons.favorite
          : Icons.favorite_border,
      iconColor: isFav
          ? Colors.red        // ✅ red when favourited
          : AppColors.black,  // ✅ black when not (was transparent)
      onTap: () {
        favCtrl.toggleFavourite(product);
        Get.snackbar(
          isFav ? '💔 Removed' : '❤️ Added',
          isFav
              ? '${product.name} removed from favourites'
              : '${product.name} added to favourites',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF1A1A2E),  // ✅ fixed, was transparent
          colorText: Colors.white,                    // ✅ fixed, was transparent
          borderRadius: 20,
          margin: const EdgeInsets.all(16),
          duration: const Duration(seconds: 2),
        );
      },
    );
  },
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

  Widget circleButton({required IconData icon, required VoidCallback onTap, Color? iconColor}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Icon(icon, color: iconColor),
      ),
    );
  }
}