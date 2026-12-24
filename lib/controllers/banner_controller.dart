// lib/controllers/banner_controller.dart
//
// PUBLICITY BANNER (muse branch, Dec 2026 — Aadi approved
// 2026-12-23).
//
// Home ka usool: screen par hamesha sirf AIK cheez hile.
//   - Active banner ho → banner ahista auto-slide,
//     featured products ka auto-slide BAND.
//   - Banner na ho → banner hissa gayab, featured
//     auto-slide waisa hi jaisa pehle tha.
// HomeView featured ke autoPlay ke liye [hasBanners]
// parhta hai (Obx), is liye banner aate/jaate hi featured
// khud ruk/chal jata hai — user ko kuch nahi karna.

import 'package:get/get.dart';

import 'package:grocery_app/data/models/banner_model.dart';
import 'package:grocery_app/data/reposetories/banner_repository.dart';

class BannerController extends GetxController {
  final BannerRepository _repo = BannerRepository();

  final RxList<BannerModel> banners = <BannerModel>[].obs;

  bool get hasBanners => banners.isNotEmpty;
  // Sirf 1 banner ho to wo slide nahi kar sakta, is liye
  // featured ka auto-slide band sirf 2+ banners par.
  bool get bannerSlides => banners.length > 1;

  @override
  void onInit() {
    super.onInit();
    // Pehle cache foran dikhao (home khulte hi banner
    // nazar aaye, layout jump na ho), phir zaroorat ho
    // to background mein taza karo.
    banners.assignAll(_repo.cachedBanners());
    loadBanners();
  }

  Future<void> loadBanners() async {
    final fresh = await _repo.getActiveBanners();
    banners.assignAll(fresh);
  }

  /// Pull-to-refresh par — cache ko nazar-andaz karke
  /// panel ki taza setting lao (banner on/off foran
  /// nazar aaye).
  Future<void> refreshBanners() async {
    final fresh = await _repo.getActiveBanners(forceRefresh: true);
    banners.assignAll(fresh);
  }
}
