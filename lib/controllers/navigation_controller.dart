// import 'package:get/get.dart';

// class NavigationController extends GetxController {

//   RxInt currentIndex = 0.obs;

//    final RxInt scrollToTopTrigger = 0.obs;

//   void changeIndex(int index) {
//     if (index == 0 && currentIndex.value == 0) {
//       // Already on Home, tapped again → signal scroll to top
//       scrollToTopTrigger.value++;
//     } else {
//       currentIndex.value = index;
//     }
//   }

// }



import 'package:get/get.dart';

class NavigationController extends GetxController {

  RxInt currentIndex = 0.obs;

  final RxInt scrollToTopTrigger = 0.obs;

  // NEW: real, measured height of the custom bottom nav bar (incl. system inset).
  // Default value is just a safe placeholder before the first layout pass.
  final RxDouble bottomBarHeight = 90.0.obs;

  void changeIndex(int index) {
    if (index == 0 && currentIndex.value == 0) {
      // Already on Home, tapped again → signal scroll to top
      scrollToTopTrigger.value++;
    } else {
      currentIndex.value = index;
    }
  }

}



// import 'package:get/get.dart';

// class NavigationController
//     extends GetxController {

//   int currentIndex = 0;

//   void changeIndex(int index) {

//     currentIndex = index;

//     update();
//   }
// }