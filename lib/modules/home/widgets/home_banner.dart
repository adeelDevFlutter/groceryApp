// lib/modules/home/widgets/home_banner.dart
//
// PUBLICITY BANNER (muse branch, Dec 2026 — Aadi approved
// 2026-12-23). Pehle ye widget hardcoded imgur pictures
// ke saath tha aur kahin istemal nahi hota tha — ab ye
// admin panel se control honay wala asal banner hai:
// picture, on/off, tartib aur tap action sab panel se.
//
// Home par search ke neeche dikhta hai. Active banner na
// ho to ye hissa bilkul gayab (SizedBox.shrink) aur
// featured products auto-slide karte hain. Banner ho to
// banner 5.5 second mein ahista slide hota hai aur
// featured ruka rehta hai (HomeView BannerController.
// hasBanners dekh kar featured ka autoPlay band karta
// hai) — screen par hamesha sirf aik cheez hilti hai.
//
// Tap actions (panel se choose hote hain):
//   assistant → Grocery Assistant (bol kar order)
//   whatsapp  → shop WhatsApp (parchi ki photo)
//   category  → actionValue wali category khule
//   none      → kuch nahi (maslan cash on delivery)

import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:grocery_app/controllers/banner_controller.dart';
import 'package:grocery_app/core/theme/app_colors.dart';
import 'package:grocery_app/data/models/banner_model.dart';
import 'package:grocery_app/modules/home/views/chat_agnet_view.dart';
import 'package:grocery_app/modules/home/widgets/local_categories.dart';

class BannerSlider extends StatefulWidget {
  const BannerSlider({super.key});

  @override
  State<BannerSlider> createState() => _BannerSliderState();
}

class _BannerSliderState extends State<BannerSlider> {
  int _current = 0;

  Future<void> _onTap(BannerModel banner) async {
    switch (banner.actionType) {
      case 'assistant':
        Get.to(
          () => const VoiceAgentView(),
          transition: Transition.downToUp,
          duration: const Duration(milliseconds: 300),
        );
        break;
      case 'whatsapp':
        // Shop ka asal WhatsApp number — cart/help wala
        // hi number, purana 0300 wala kahin nahi.
        const phone = '923331727772';
        final message = 'banner_whatsapp_message'.tr;
        final uri = Uri.parse(
          'https://wa.me/$phone?text=${Uri.encodeComponent(message)}',
        );
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        break;
      case 'category':
        final category = LocalCategories.getById(banner.actionValue);
        if (category != null) {
          Get.toNamed('/category-items', arguments: category);
        }
        break;
      default:
        // 'none' — sirf maloomati banner, tap par kuch nahi.
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<BannerController>();
    return Obx(() {
      final banners = ctrl.banners;
      if (banners.isEmpty) return const SizedBox.shrink();
      if (_current >= banners.length) _current = 0;

      return Column(
        children: [
          CarouselSlider.builder(
            itemCount: banners.length,
            itemBuilder: (context, index, realIndex) {
              final banner = banners[index];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: GestureDetector(
                  onTap: () => _onTap(banner),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: CachedNetworkImage(
                      imageUrl: banner.imageUrl,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      placeholder: (context, url) => Container(
                        color: AppColors.primary.withOpacity(0.08),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: AppColors.primary.withOpacity(0.08),
                        child: const Icon(
                          Icons.image_not_supported_outlined,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
            options: CarouselOptions(
              height: 150,
              viewportFraction: 1.0,
              // Aik hi banner ho to slide ka koi matlab nahi.
              autoPlay: banners.length > 1,
              autoPlayInterval: const Duration(milliseconds: 5500),
              autoPlayAnimationDuration:
                  const Duration(milliseconds: 700),
              enableInfiniteScroll: banners.length > 1,
              onPageChanged: (index, reason) {
                setState(() => _current = index);
              },
            ),
          ),
          if (banners.length > 1) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(banners.length, (i) {
                final active = i == _current;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: active ? 18 : 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: active
                        ? AppColors.primary
                        : Colors.grey.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(4),
                  ),
                );
              }),
            ),
          ],
        ],
      );
    });
  }
}
