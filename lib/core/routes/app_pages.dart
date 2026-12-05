import 'package:get/get.dart';
import 'package:grocery_app/data/models/product_model.dart';
import 'package:grocery_app/modules/auth/bindings/auth_binding.dart';
import 'package:grocery_app/modules/auth/views/login_view.dart';
import 'package:grocery_app/modules/auth/views/reset_password_view.dart';
import 'package:grocery_app/modules/auth/views/signup_view.dart';
import 'package:grocery_app/modules/cart/binding/cart_binding.dart';
import 'package:grocery_app/modules/cart/views/cart_view.dart';
import 'package:grocery_app/modules/category/view/all_category_view.dart';
import 'package:grocery_app/modules/category/view/category_view.dart';
import 'package:grocery_app/modules/favourites/view/favourite_view.dart';
import 'package:grocery_app/modules/home/binding/home_binding.dart';
import 'package:grocery_app/modules/navigation/bindings/navigation_binding.dart';
import 'package:grocery_app/modules/navigation/views/navigation_view.dart';
import 'package:grocery_app/modules/orders/binding/order_binding.dart';
import 'package:grocery_app/modules/orders/view/order_view.dart';
import 'package:grocery_app/modules/pages/about_view.dart';
import 'package:grocery_app/modules/pages/faq_view.dart';
import 'package:grocery_app/modules/pages/help_support_view.dart';
import 'package:grocery_app/modules/pages/privacy_view.dart';
import 'package:grocery_app/modules/pages/rate_us_view.dart';
import 'package:grocery_app/modules/pages/terms_view.dart';
import 'package:grocery_app/modules/product/views/all_product_view.dart';
import 'package:grocery_app/modules/product/views/featured_products_view.dart';
import 'package:grocery_app/modules/product/views/product_view.dart';
import 'package:grocery_app/modules/profile/binding/profile_binding.dart';
import 'package:grocery_app/modules/profile/views/change_password_view.dart';
import 'package:grocery_app/modules/profile/views/contact_us_view.dart';
import 'package:grocery_app/modules/profile/views/edit_profile_view.dart';
import 'package:grocery_app/modules/profile/views/profile_view.dart';
import 'package:grocery_app/modules/search/search_view.dart';

import '../../modules/splash/views/splash_view.dart';
import '../../modules/onboarding/views/onboarding_view.dart';
import '../../modules/home/views/home_view.dart';

import 'app_routes.dart';

class AppPages {
  static const initial = AppRoutes.splash;

  static final routes = [
    
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashView(),
    ),

     GetPage(
      name: AppRoutes.orders,
      page: () => const OrdersView(),
      binding: OrderBinding(),
    ),

    GetPage(
      name: AppRoutes.onboarding,
      page: () => const OnboardingView(),
    ),

    GetPage(
      name: AppRoutes.home,
      page: () => const HomeView(),
    ),
    GetPage(
      name: AppRoutes.login,
      page: () =>  LoginView(),
      binding: AuthBinding(),
    ),

GetPage(
  name: AppRoutes.signup,
  page: () => SignupView(),
),

GetPage(
      name: AppRoutes.navigation,
      page: () => NavigationView(),
      binding: NavigationBinding(),
    ),

    GetPage(
      name: AppRoutes.productView,
      page: () => ProductView(
        product: Get.arguments['product'] as ProductModel,
      ),
    ),

    GetPage(
      name: AppRoutes.cart,
      page: () => CartView(),
      binding: CartBinding(),
    ),

GetPage(
  name: AppRoutes.categoryItems,
  page: () => const CategoryItemsView(),
),

GetPage(
  name: AppRoutes.favourite,
  page: () => FavouritesView(),
),
GetPage(
      name: AppRoutes.profile,
      page: () => const ProfileView(),
      binding: ProfileBinding(),
    ),
    GetPage(name: AppRoutes.about,   page: () => const AboutView()),
GetPage(name: AppRoutes.terms,   page: () => const TermsView()),
GetPage(name: AppRoutes.privacy, page: () => const PrivacyView()),
GetPage(name: AppRoutes.faqs,    page: () => const FaqsView()),
GetPage(name: AppRoutes.helpSupport, page: () => const HelpSupportView()),
GetPage(name: '/rate-us', page: () => const RateUsView()),
GetPage(name: '/search', page: () => const SearchView()),
GetPage(name: AppRoutes.featuredProducts, page: () => const FeaturedProductsView()),
GetPage(name: AppRoutes.allProducts,      page: () => const AllProductsView()),
GetPage(name: AppRoutes.allCategories,    page: () => const AllCategoriesView()),
GetPage(name: AppRoutes.editProfile, page: () => const EditProfileView()),
GetPage(name: AppRoutes.changePassword, page: () => const ChangePasswordView()),
GetPage(name: AppRoutes.resetPassword, page: () => const ResetPasswordView()),
GetPage(name: AppRoutes.contactUs, page: () => const ContactUsView(),),


  ];
}