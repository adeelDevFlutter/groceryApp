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