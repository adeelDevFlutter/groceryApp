import 'package:flutter/material.dart';

class RelatedProductsSection
    extends StatelessWidget {

  const RelatedProductsSection({
    super.key,
  });

  @override
  Widget build(BuildContext context) {

    return Padding(

      padding: const EdgeInsets.all(24),

      child: Column(

        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [

          const Text(

            "Related Products",

            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 20),

          SizedBox(

            height: 120,

            child: ListView.builder(

              scrollDirection:
                  Axis.horizontal,

              itemCount: 5,

              itemBuilder:
                  (context, index) {

                return Container(

                  width: 100,

                  margin:
                      const EdgeInsets.only(
                    right: 16,
                  ),

                  decoration: BoxDecoration(

                    color: Colors.white,

                    borderRadius:
                        BorderRadius.circular(
                      24,
                    ),
                  ),
                );
              },
            ),
          ),

        ],
      ),
    );
  }
}