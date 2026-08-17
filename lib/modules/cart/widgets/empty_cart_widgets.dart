// import 'package:flutter/material.dart';

// class EmptyCartWidget
//     extends StatelessWidget {

//   const EmptyCartWidget({
//     super.key,
//   });

//   @override
//   Widget build(BuildContext context) {

//     return Center(

//       child: Column(

//         mainAxisAlignment:
//             MainAxisAlignment.center,

//         children: [

//           const Icon(
//             Icons.shopping_cart_outlined,
//             size: 120,
//             color: Colors.grey,
//           ),

//           const SizedBox(height: 20),

//           const Text(

//             "Your cart is empty",

//             style: TextStyle(
//               fontSize: 24,
//               fontWeight: FontWeight.bold,
//             ),
//           ),

//           const SizedBox(height: 10),

//           Text(

//             "Add products to continue",

//             style: TextStyle(
//               color: Colors.grey.shade600,
//             ),
//           ),

//         ],
//       ),
//     );
//   }
// }



import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/shared/widgets/app_text.dart';

class EmptyCartWidget extends StatelessWidget {
  const EmptyCartWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.shopping_cart_outlined,
            size: 120,
            color: Colors.grey,
          ),
          const SizedBox(height: 20),
          AppText(
            'cart_empty'.tr,
            isHeading: true,
            color: theme.colorScheme.onSurface,
          ),
          const SizedBox(height: 10),
          AppText(
            'cart_empty_sub'.tr,
            isBody: true,
            color: Colors.grey.shade600,
          ),
        ],
      ),
    );
  }
}