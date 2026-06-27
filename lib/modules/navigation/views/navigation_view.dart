// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/controllers/cart_controller.dart';
// import 'package:grocery_app/modules/cart/views/cart_view.dart';

// import '../../../controllers/navigation_controller.dart';

// import '../../home/views/home_view.dart';

// class NavigationView extends StatelessWidget {
//   NavigationView({super.key});

//   final NavigationController controller =
//       Get.put(NavigationController());
//       final CartController cartController =
//     Get.find<CartController>();

//   final List<Widget> pages = [

//     const HomeView(),

//     // const Center(
//     //   child: Text("Categories"),
//     // ),

//      CartView(),

//     const Center(
//       child: Text("Favorites"),
//     ),

//     const Center(
//       child: Text("Profile"),
//     ),
//   ];

//   @override
//   Widget build(BuildContext context) {

//     return GetBuilder<NavigationController>(
//   builder: (_) {

//       return Scaffold(

//         extendBody: true,

//         body: pages[
//             controller.currentIndex],

//         bottomNavigationBar: Container(

//           margin:  EdgeInsets.only(top: 20, right: 20, left: 20, bottom: 8),

//           decoration: BoxDecoration(

//             color: Colors.white,

//             borderRadius:
//                 BorderRadius.circular(30),

//             boxShadow: [

//               BoxShadow(
//                 color:
//                     Colors.black.withOpacity(0.08),

//                 blurRadius: 20,
//               ),
//             ],
//           ),

//           child: ClipRRect(

//             borderRadius:
//                 BorderRadius.circular(30),

//             child: BottomNavigationBar(

//               currentIndex:
//                   controller.currentIndex,

//               onTap: controller.changeIndex,

//               type: BottomNavigationBarType.fixed,

//               backgroundColor: Colors.white,

//               selectedItemColor: Colors.green,

//               unselectedItemColor: Colors.grey,

//               elevation: 0,

//               items:  [

//                 BottomNavigationBarItem(
//                   icon: Icon(Icons.home),
//                   label: "Home",
//                 ),

//                 // BottomNavigationBarItem(
//                 //   icon: Icon(Icons.grid_view),
//                 //   label: "Categories",
//                 // ),

//                 BottomNavigationBarItem(

//   icon: Stack(

//     clipBehavior: Clip.none,

//     children: [

//        Icon(
//         Icons.shopping_cart,
//       ),

//       if (cartController.totalItems > 0)

//         Positioned(

//           right: -8,
//           top: -8,

//           child: Container(

//             padding:
//                  EdgeInsets.all(4),

//             decoration:
//                 const BoxDecoration(

//               color: Colors.red,

//               shape: BoxShape.circle,
//             ),

//             constraints:
//                 const BoxConstraints(

//               minWidth: 18,
//               minHeight: 18,
//             ),

//             child: Text(

//               cartController.totalItems
//                   .toString(),

//               textAlign: TextAlign.center,

//               style: const TextStyle(

//                 color: Colors.white,

//                 fontSize: 10,

//                 fontWeight:
//                     FontWeight.bold,
//               ),
//             ),
//           ),
//         ),

//     ],
//   ),

//   label: "Cart",
// ),

//                 BottomNavigationBarItem(
//                   icon: Icon(Icons.favorite),
//                   label: "Favorites",
//                 ),

//                 BottomNavigationBarItem(
//                   icon: Icon(Icons.person),
//                   label: "Profile",
//                 ),

//               ],
//             ),
//           ),
//         ),
//       );
//     });
//   }
// }



import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/favourate_controller.dart';
import 'package:grocery_app/controllers/product_controller.dart';
import 'package:grocery_app/controllers/profile_controllers.dart';
import 'package:grocery_app/core/services/connectivity_service.dart';
import 'package:grocery_app/modules/favourites/view/favourite_view.dart';
import 'package:grocery_app/modules/profile/views/profile_view.dart';

import '../../../controllers/navigation_controller.dart';
import '../../../controllers/cart_controller.dart';

import '../../home/views/home_view.dart';
import '../../cart/views/cart_view.dart';

class NavigationView extends StatelessWidget {
  NavigationView({super.key});

  final NavigationController navController = Get.put(NavigationController());
  final CartController cartController = Get.find<CartController>();

  // ✅ No pages list here anymore

 // lib/modules/navigation/views/navigation_view.dart
@override
Widget build(BuildContext context) {
  return Obx(() {
    final index = navController.currentIndex.value;
    return PopScope(
      canPop: false, // we handle all pops ourselves
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (index == 0) {
          // On home tab → show exit dialog
          final shouldExit = await showDialog<bool>(
            context: context,
            builder: (_) => AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const Text(
                'Exit App?',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
              ),
              content: const Text(
                'Are you sure you want to exit?',
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('Cancel',
                      style: TextStyle(color: Colors.grey)),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text(
                    'Exit',
                    style: TextStyle(
                      color: Color(0xFFE53935),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          );
          if (shouldExit == true) SystemNavigator.pop();
        } else {
          // On any other tab → go back to home
          navController.changeIndex(0);
        }
      },
      child: Scaffold(
        extendBody: true,
        body: IndexedStack(
          index: index,
          children: const [
            HomeView(),
            CartView(),
            FavouritesView(),
            ProfileView(),
          ],
        ),
        bottomNavigationBar: _buildBottomNav(),
      ),
    );
  });
}

 Widget _buildBottomNav() {
  return Container(
    margin: const EdgeInsets.only(
      top: 20,
      right: 20,
      left: 20,
      bottom: 8,
    ),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(30),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.08),
          blurRadius: 20,
        ),
      ],
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: Obx(() {
        final index = navController.currentIndex.value;

        return BottomNavigationBar(
          currentIndex: index,
          onTap: (tappedIndex) async {
  if (tappedIndex == 0) {
    navController.changeIndex(0);
    return;
  }

  final ok = await Get.find<ConnectivityService>().checkAndAlert(
    message: tappedIndex == 1
        ? 'Connect to internet to view your cart'
        : tappedIndex == 2
            ? 'Connect to internet to view favourites'
            : 'Connect to internet to view your profile',
  );
  if (!ok) return;

  navController.changeIndex(tappedIndex);
},
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: Colors.green,
          unselectedItemColor: Colors.grey,
          elevation: 0,
          items: [
            const BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              
      icon: GetBuilder<CartController>(  
        builder: (cart) => Stack(
          clipBehavior: Clip.none,
          children: [
            const Icon(Icons.shopping_cart),
            if (cart.totalItems > 0)
              Positioned(
                right: -8, top: -8,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 18, minHeight: 18,
                  ),
                  child: Text(
                    '${cart.totalItems}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
              label: 'Cart',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.favorite),
              label: 'Favourites',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        );
      }),
    ),
  );
}
}