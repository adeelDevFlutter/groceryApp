// import 'package:flutter/material.dart';

// class QuantitySelector extends StatefulWidget {
//   const QuantitySelector({super.key});

//   @override
//   State<QuantitySelector> createState() =>
//       _QuantitySelectorState();
// }

// class _QuantitySelectorState
//     extends State<QuantitySelector> {

//   int quantity = 1;

//   @override
//   Widget build(BuildContext context) {

//     return Container(

//       padding: const EdgeInsets.symmetric(
//         horizontal: 12,
//         vertical: 8,
//       ),

//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(18),
//       ),

//       child: Row(
//         mainAxisSize: MainAxisSize.min,

//         children: [

//           GestureDetector(
//             onTap: () {

//               if (quantity > 1) {

//                 setState(() {
//                   quantity--;
//                 });
//               }
//             },

//             child: const Icon(Icons.remove),
//           ),

//           Padding(
//             padding: const EdgeInsets.symmetric(
//               horizontal: 18,
//             ),

//             child: Text(
//               quantity.toString(),
//               style: const TextStyle(
//                 fontSize: 18,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//           ),

//           GestureDetector(
//             onTap: () {

//               setState(() {
//                 quantity++;
//               });
//             },

//             child: const Icon(Icons.add),
//           ),

//         ],
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../controllers/product_controller.dart';

class QuantitySelector extends StatelessWidget {
  QuantitySelector({super.key});

  final ProductController controller =
      Get.find<ProductController>();

  @override
  Widget build(BuildContext context) {

    return Container(

      padding: const EdgeInsets.symmetric(
        horizontal: 5,
      ),

      child: Row(

        mainAxisAlignment:
            MainAxisAlignment.spaceBetween,

        children: [

          const Text(

            "Quantity",

            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          Container(

            decoration: BoxDecoration(

              color: Colors.white,

              borderRadius:
                  BorderRadius.circular(20),
            ),

            child: Row(

              children: [

                IconButton(

                  onPressed:
                      controller.decreaseQuantity,

                  icon: const Icon(
                    Icons.remove,
                  ),
                ),

                Text(

                  controller.quantity.toString(),

                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                IconButton(

                  onPressed:
                      controller.increaseQuantity,

                  icon: const Icon(
                    Icons.add,
                  ),
                ),

              ],
            ),
          ),

        ],
      ),
    );
  }
}