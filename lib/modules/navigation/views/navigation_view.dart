import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/favourate_controller.dart';
import 'package:grocery_app/controllers/product_controller.dart';
import 'package:grocery_app/controllers/profile_controllers.dart';
import 'package:grocery_app/core/constants/app_colors.dart';
import 'package:grocery_app/core/constants/app_dialogues.dart';
import 'package:grocery_app/core/services/connectivity_service.dart';
import 'package:grocery_app/core/theme/app_colors.dart';
import 'package:grocery_app/modules/favourites/view/favourite_view.dart';
import 'package:grocery_app/modules/profile/views/profile_view.dart';
import 'package:grocery_app/shared/widgets/app_text.dart';

import '../../../controllers/navigation_controller.dart';
import '../../../controllers/cart_controller.dart';
import '../../home/views/home_view.dart';
import '../../cart/views/cart_view.dart';

class NavigationView extends StatelessWidget {
  NavigationView({super.key});

  final NavigationController navController = Get.put(NavigationController());
  final CartController cartController = Get.find<CartController>();

  // NEW: key used to measure the actual rendered height of the nav bar container.
  final GlobalKey _navBarKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Obx(() {
      final index = navController.currentIndex.value;
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) async {
          if (didPop) return;
          if (index == 0) {
            await AppDialogs.showExitDialog(context);
          } else {
            navController.changeIndex(0);
          }
        },
        child: Scaffold(
          extendBody: true,
          backgroundColor: theme.scaffoldBackgroundColor,
          body: IndexedStack(
            index: index,
            children: const [
              HomeView(),
              CartView(),
              FavouritesView(),
              ProfileView(),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: _buildBottomNav(context, theme),
          ),
        ),
      );
    });
  }

  Widget _buildBottomNav(BuildContext context, ThemeData theme) {
    // Measure the nav bar's real height after every layout pass and
    // push it into the controller, so any screen (e.g. HomeView's FAB)
    // can react to the exact, correct value — no guessing pixel offsets.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final renderBox =
          _navBarKey.currentContext?.findRenderObject() as RenderBox?;
      if (renderBox == null || !renderBox.hasSize) return;

      final barHeight = renderBox.size.height;
      final systemInset = MediaQuery.of(context).padding.bottom;
      final total = barHeight + systemInset;

      if (navController.bottomBarHeight.value != total) {
        navController.bottomBarHeight.value = total;
      }
    });

    return Container(
      key: _navBarKey,
      margin: const EdgeInsets.only(
        top: 20,
        right: 20,
        left: 20,
        bottom: 8,
      ),
      decoration: BoxDecoration(
        color: theme.cardColor,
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
            backgroundColor: Colors.transparent,
            selectedItemColor: AppColors.primary,
            unselectedItemColor: Colors.grey.shade500,
            elevation: 0,
            selectedLabelStyle: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
            unselectedLabelStyle: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
            items: [
              BottomNavigationBarItem(
                icon: Icon(Icons.home),
                label: 'home'.tr,
              ),
              BottomNavigationBarItem(
                icon: GetBuilder<CartController>(
                  builder: (cart) => Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const Icon(Icons.shopping_cart),
                      if (cart.totalItems > 0)
                        Positioned(
                          right: -8,
                          top: -8,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: AppColors.error,
                              shape: BoxShape.circle,
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 18,
                              minHeight: 18,
                            ),
                            child: AppText(
                              '${cart.totalItems}',
                              textAlign: TextAlign.center,
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                label: 'cart'.tr,
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.favorite),
                label: 'favourites'.tr,
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person),
                label: 'profile'.tr,
              ),
            ],
          );
        }),
      ),
    );
  }
}