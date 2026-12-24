import 'dart:async';
import 'dart:io';
import 'package:carousel_slider/carousel_options.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/banner_controller.dart';
import 'package:grocery_app/controllers/navigation_controller.dart';
import 'package:grocery_app/controllers/product_controller.dart';
import 'package:grocery_app/controllers/profile_controllers.dart';
import 'package:grocery_app/core/constants/app_colors.dart';
import 'package:grocery_app/core/helpers/category_localization.dart';
import 'package:grocery_app/core/helpers/navigation_helper.dart';
import 'package:grocery_app/core/services/connectivity_service.dart';
import 'package:grocery_app/core/theme/app_bar_extension.dart';
import 'package:grocery_app/core/theme/app_colors.dart';
import 'package:grocery_app/core/theme/app_responsive.dart';
import 'package:grocery_app/data/models/category_model.dart';
import 'package:grocery_app/data/models/product_model.dart';
import 'package:grocery_app/modules/home/views/chat_agnet_view.dart';
import 'package:grocery_app/modules/home/widgets/home_banner.dart';
import 'package:grocery_app/modules/home/widgets/local_categories.dart';
import 'package:grocery_app/modules/home/widgets/service_card.dart';
import 'package:grocery_app/shared/widgets/app_drawer.dart';
import 'package:grocery_app/shared/widgets/app_text.dart';
import 'package:grocery_app/shared/widgets/app_text_style.dart';
import 'package:grocery_app/widgets/app_search_bar.dart';
import 'package:grocery_app/widgets/product_card.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> with TickerProviderStateMixin {
  late final AnimationController _fadeCtrl;
  late final Animation<double> _fadeAnim;
  late final ScrollController _scrollCtrl;
  late final ProductController _productCtrl;
  StreamSubscription<int>? _scrollTopSub;

  // ── SEARCH STATE ──────────────────────────────────
  final TextEditingController _searchTextCtrl = TextEditingController();
  List<ProductModel> _searchResults = [];
  bool _isSearching = false;
  bool _searchLoading = false;

  // FIX (muse branch, search Fix 2): every search gets a new id.
  // A slow earlier search must never overwrite a newer search's
  // results (race condition). _clearSearch also bumps this id so
  // an in-flight search cannot repopulate cleared results.
  int _homeSearchRequestId = 0;
  bool _servicesExpanded = false;

  @override
  void initState() {
    super.initState();
    _productCtrl = Get.find<ProductController>();

    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _fadeCtrl.forward();

    _scrollCtrl = ScrollController();
    _scrollCtrl.addListener(_onScroll);
    _scrollTopSub =
        Get.find<NavigationController>().scrollToTopTrigger.listen((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          0,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _onScroll() {
    if (_scrollCtrl.position.pixels >=
        _scrollCtrl.position.maxScrollExtent * 0.8) {
      _productCtrl.loadMore();
    }
  }

  String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) {
      return "good_morning".tr;
    } else if (hour >= 12 && hour < 17) {
      return "good_afternoon".tr;
    } else if (hour >= 17 && hour < 21) {
      return "good_evening".tr;
    } else {
      return "good_night".tr;
    }
  }

  String getGreetingMessage() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) {
      return 'greeting_morning_message'.tr;
    } else if (hour >= 12 && hour < 17) {
      return 'greeting_afternoon_message'.tr;
    } else if (hour >= 17 && hour < 21) {
      return 'greeting_evening_message'.tr;
    } else {
      return 'greeting_night_message'.tr;
    }
  }

  Future<void> _onSearchChanged(String query) async {
    final q = query.trim();

    // Every call gets a new id; only the latest search may update
    // the UI. The 300ms debounce already happened in AppSearchBar
    // (Fix 1), so no second debounce timer is added here.
    final requestId = ++_homeSearchRequestId;

    if (q.isEmpty) {
      if (!mounted) return;
      setState(() {
        _isSearching = false;
        _searchResults = [];
        _searchLoading = false;
      });
      return;
    }

    // FIX (muse branch, search start rule): search starts at 2
    // letters. 1 letter searches nothing — no cache search, no
    // Appwrite call. The results section still shows so the UI
    // can display the "type 3 letters" hint (see
    // _buildSearchResults).
    if (q.length < 2) {
      if (!mounted) return;
      setState(() {
        _isSearching = true;
        _searchResults = [];
        _searchLoading = false;
      });
      return;
    }

    setState(() {
      _isSearching = true;
      _searchLoading = true;
      _searchResults = [];
    });

    try {
      List<ProductModel> results;

      if (Get.find<ConnectivityService>().isOnline.value) {
        results = await _productCtrl.searchFromAppwrite(q);
      } else {
        final lower = q.toLowerCase();
        results = _productCtrl.allProducts.where((p) =>
            p.name.toLowerCase().contains(lower) ||
            p.nameUr.contains(q) ||
            p.description.toLowerCase().contains(lower) ||
            p.descriptionUr.contains(q)).toList();
      }

      // Stale result from an older search — discard it.
      if (requestId != _homeSearchRequestId || !mounted) return;

      final lower = q.toLowerCase();
      results.sort((a, b) {
        final aName = a.name.toLowerCase();
        final bName = b.name.toLowerCase();
        if (aName == lower && bName != lower) return -1;
        if (bName == lower && aName != lower) return 1;
        if (aName.startsWith(lower) && !bName.startsWith(lower)) return -1;
        if (bName.startsWith(lower) && !aName.startsWith(lower)) return 1;
        return aName.compareTo(bName);
      });

      setState(() {
        _searchResults = results;
        _searchLoading = false;
      });
    } catch (e) {
      // Stale error from an older search — ignore it too.
      if (requestId != _homeSearchRequestId || !mounted) return;
      setState(() => _searchLoading = false);
    }
  }

  void _clearSearch() {
    // Invalidate any in-flight search so its late result cannot
    // repopulate the results after the user cleared the field.
    _homeSearchRequestId++;
    _searchTextCtrl.clear();
    setState(() {
      _isSearching = false;
      _searchResults = [];
    });
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    _scrollCtrl.dispose();
    _searchTextCtrl.dispose();
    _scrollTopSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        forceMaterialTransparency: true,
        elevation: 0,
        systemOverlayStyle: context.statusBarStyle,
        title: Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'assets/images/App_logo.png',
                height: 30,
                width: 30,
              ),
              
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: 'rocery',
                      style: AppTextStyles.large.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                    TextSpan(
                      text: 'Ghar',
                      style: AppTextStyles.large.copyWith(
                        color: AppColors.secondary,
                      ),
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
        centerTitle: true,
      ),
      drawer: const AppDrawer(),
      onDrawerChanged: (isOpened) {
        if (isOpened) {
          FocusManager.instance.primaryFocus?.unfocus();
        }
      },
      body: Column(
        children: [
          _buildOfflineBanner(),
          Expanded(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: RefreshIndicator(
                color: AppColors.primary,
                onRefresh: () async {
                  await Future.wait([
                    _productCtrl.refreshHome(),
                    Get.find<BannerController>().refreshBanners(),
                  ]);
                },
                child: SingleChildScrollView(
                  controller: _scrollCtrl,
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(),
                      const SizedBox(height: 20),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: AppSearchBar(
                          hintText: 'search_hint'.tr,
                          controller: _searchTextCtrl,
                          onChanged: _onSearchChanged,
                        ),
                      ),
                      const SizedBox(height: 20),
                      // PUBLICITY BANNER: search ke neeche.
                      // Active banner na ho to hissa gayab.
                      if (!_isSearching) ...[
                        const BannerSlider(),
                        Obx(
                          () => Get.find<BannerController>().hasBanners
                              ? const SizedBox(height: 20)
                              : const SizedBox.shrink(),
                        ),
                      ],
                      if (_isSearching)
                        _buildSearchResults()
                      else
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _sectionContent(
                                  child: _buildSectionHeader(
                                    'categories'.tr,
                                    'see_all'.tr,
                                    () => Get.toNamed('/all-categories'),
                                  ),
                                ),
                                const SizedBox(height: 16),
                              ],
                            ),
 _buildCategoryList(),


const SizedBox(height: 28),

_sectionContent(
  child: _buildSectionHeader(
    'popular_products'.tr,
    'see_all'.tr,
    () => Get.toNamed('/featured-products'),
  ),
),
                            const SizedBox(height: 16),
                            _buildPopularProducts(),
                            const SizedBox(height: 28),
                            _sectionContent(
                              child: _buildSectionHeader(
                                'all_products'.tr,
                                'see_all'.tr,
                                () => Get.toNamed('/all-products'),
                              ),
                            ),
                            const SizedBox(height: 16),
                            _buildAllProductsGrid(),
                            _buildLoadMoreIndicator(),
                          ],
                        ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: Obx(() {
  final navHeight = Get.find<NavigationController>().bottomBarHeight.value;
  const gap = -15.0; // desired visual gap above the nav bar

  return Padding(
    padding: EdgeInsets.only(bottom: navHeight + gap),
    child: FloatingActionButton(
      onPressed: () => Get.to(
        () => const VoiceAgentView(),
        transition: Transition.downToUp,
        duration: const Duration(milliseconds: 300),
      ),
      // Grocery Assistant button: tokri (grocery) + chhota mic
      // badge (bol kar order) — emoji ki jagah asal icon, har
      // phone par aik jaisa aur parhne na aane wale ko bhi saaf.
      backgroundColor: Colors.transparent,
      elevation: 6,
      child: Container(
        width: 56,
        height: 56,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF66BB6A), Color(0xFF2E7D32)],
          ),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            const Icon(
              Icons.shopping_basket_rounded,
              color: Colors.white,
              size: 28,
            ),
            Positioned(
              top: 6,
              right: 6,
              child: Container(
                width: 19,
                height: 19,
                decoration: BoxDecoration(
                  color: const Color(0xFFFF9800),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Icon(
                  Icons.mic_rounded,
                  color: Colors.white,
                  size: 10,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}),
      
    );
  }

  Widget _buildSearchResults() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: _searchLoading
                      ? Row(
                          children: [
                            const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(width: 8),
                           AppText(
  'searching_all_products'.tr,
  isCaption: true,
),
],
)
: AppText(
  _searchResults.length == 1
      ? '${_searchResults.length} ${'search_result_singular'.tr} "${_searchTextCtrl.text.trim()}"'
      : '${_searchResults.length} ${'search_result_plural'.tr} "${_searchTextCtrl.text.trim()}"',
  isCaption: true,
  fontWeight: FontWeight.w600,
),
                ),
                GestureDetector(
                  onTap: _clearSearch,
                  child: Container(
                    margin: const EdgeInsets.only(left: 8),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFEBEE),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.close_rounded,
                          size: 12,
                          color: Color(0xFFE53935),
                        ),
                        const SizedBox(width: 4),
                        AppText(
                          'clear'.tr,
                          isCaption: true,
                          color: const Color(0xFFE53935),
                          fontWeight: FontWeight.w600,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_searchLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: CircularProgressIndicator(
                  color: AppColors.primary,
                ),
              ),
            )
          else if (_searchResults.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 30),
              child: Center(
                child: Column(
                  children: [
                    const Text('😔', style: TextStyle(fontSize: 48)),
                    const SizedBox(height: 12),
                    // FIX (muse branch, search start rule): for a
                    // 1-2 letter query the cache may simply have
                    // nothing — show a light hint, not an error.
                    // Appwrite is only queried at 3+ letters.
                    if (_searchTextCtrl.text.trim().length < 3)
                      AppText(
                        'search_min_chars'.tr,
                        isBody: true,
                        color: Colors.grey,
                        textAlign: TextAlign.center,
                      )
                    else
                      AppText(
                        'No products found for "${_searchTextCtrl.text.trim()}"',
                        isBody: true,
                        color: Colors.grey,
                        textAlign: TextAlign.center,
                      ),
                  ],
                ),
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: AppResponsive.gridColumns(context),
                childAspectRatio: AppResponsive.gridAspectRatio(context),
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
              ),
              itemCount: _searchResults.length,
              itemBuilder: (_, i) =>
                  VerticalProductCard(product: _searchResults[i]),
            ),
        ],
      ),
    );
  }

  Widget _buildOfflineBanner() {
    return Obx(() {
      final online = Get.find<ConnectivityService>().isOnline.value;
      if (online) return const SizedBox.shrink();
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 10),
        color: const Color(0xFFFF9800),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // FIX 27: orange par safed text/icon 2.16:1 tha —
            // gehra text/icon (AppColors.textOnOrange, ~6.7:1).
            const Icon(
              Icons.wifi_off,
              color: AppColors.textOnOrange,
              size: 16,
            ),
            const SizedBox(width: 8),
            AppText(
              'offline_cached'.tr,
              isCaption: true,
              color: AppColors.textOnOrange,
              fontWeight: FontWeight.w600,
            ),
          ],
        ),
      );
    });
  }

  Widget _buildLoadMoreIndicator() {
    return GetBuilder<ProductController>(
      builder: (ctrl) {
        if (ctrl.isLoadingMore) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Column(
              children: [
                const SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(
                    color: AppColors.primary,
                    strokeWidth: 2.5,
                  ),
                ),
                const SizedBox(height: 10),
                AppText(
                  "loading_more_products".tr,
                  isCaption: true,
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ],
            ),
          );
        }

        // Footer count removed (Dec 2026): the "N products
        // loaded" footer at the bottom of the home list is gone.
        // The list simply ends now.
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildCategoryList() {
    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(left: 20),
        physics: const BouncingScrollPhysics(),
        itemCount: LocalCategories.all.length,
        itemBuilder: (context, index) {
          final cat = LocalCategories.all[index];
          return _CategoryChip(
  category: cat,
  isSelected: false,
  onTap: () {
    final handled = NavigationHelper.handleCategoryTap(
      context: context,
      categoryId: cat.id,
    );

    if (handled) return; 

    // Existing functionality
    Get.toNamed(
      '/category-items',
      arguments: cat,
    );
  },
);
        },
      ),
    );
  }

  Widget _buildAllProductsGrid() {
    return GetBuilder<ProductController>(
      builder: (ctrl) {
        if (ctrl.isLoading && ctrl.allProducts.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(40),
              child: CircularProgressIndicator(
                color: AppColors.primary,
              ),
            ),
          );
        }

        if (ctrl.displayProducts.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(40),
              child: Column(
                children: [
                  const Text('😔', style: TextStyle(fontSize: 48)),
                  const SizedBox(height: 12),
                  AppText(
                    "no_products".tr,
                    isBody: true,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: _productCtrl.loadInitial,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: AppText(
                        'retry'.tr,
                        isButton: true,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: AppResponsive.gridColumns(context),
              childAspectRatio: AppResponsive.gridAspectRatio(context),
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
            ),
            itemCount: ctrl.displayProducts.length,
            itemBuilder: (_, i) =>
                VerticalProductCard(product: ctrl.displayProducts[i]),
          ),
        );
      },
    );
  }

  Widget _buildPopularProducts() {
  return SizedBox(
    height: 260,
    child: Obx(() {
      // hasBanners yahin parho taaki Obx banner ki
      // tabdeeli par featured ko dobara banaye aur
      // autoPlay foran band/chal ho.
      final bannerActive = Get.find<BannerController>().bannerSlides;
      return GetBuilder<ProductController>(
      builder: (ctrl) {
        final featured = ctrl.allFeaturedProducts.isNotEmpty
            ? ctrl.allFeaturedProducts
            : ctrl.allProducts.where((p) => p.isFeatured).toList();

        if (featured.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(
              color: AppColors.primary,
            ),
          );
        }

        // PUBLICITY BANNER usool: banner ho to featured
        // auto-slide BAND (user ungli se slide kare),
        // banner na ho to featured khud slide kare —
        // screen par hamesha sirf aik cheez hile.
        return CarouselSlider.builder(
          // Key badalne se carousel dobara banta hai, warna
          // autoPlay ki tabdeeli purane timer par asar
          // nahi karti.
          key: ValueKey('featured-banner-$bannerActive'),
          itemCount: featured.length,
          itemBuilder: (context, index, realIndex) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: ProductCard(
                product: featured[index],
              ),
            );
          },
          options: CarouselOptions(
            height: 260,
            autoPlay: !bannerActive,
           
            autoPlayInterval: const Duration(seconds: 3),
            autoPlayAnimationDuration:
                const Duration(milliseconds: 800),
            enlargeCenterPage: false,

            // Slightly wider card than current implementation
            viewportFraction: 0.60,

            // Important
            padEnds: true,

            enableInfiniteScroll: true,
          ),
        );
      },
      );
    }),
  );
}

  Widget _buildHeader() {
  final profileCtrl = Get.find<ProfileController>();
  
  return Padding(
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                getGreeting(),
                isHeading: true,
                color: Theme.of(context).colorScheme.onSurface,
              ),
              const SizedBox(height: 4),
              AppText(
                getGreetingMessage(),
                isCaption: true,
                color: Colors.grey[600],
              ),
            ],
          ),
        ),
        // 🔔 NEW: Interactive Notification Icon
        GetBuilder<ProfileController>(
          builder: (controller) {
            final isEnabled = controller.notificationsEnabled;
            return GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                controller.toggleNotifications(!isEnabled);
              },
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: isEnabled 
                      ? AppColors.primary.withOpacity(0.1) 
                      : Theme.of(context).cardColor,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(
                  isEnabled 
                      ? Icons.notifications_active 
                      : Icons.notifications_off_outlined,
                  color: isEnabled 
                      ? AppColors.primary 
                      : Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                  size: 22,
                ),
              ),
            );
          },
        ),
      ],
    ),
  );
}

  Widget _sectionContent({
  required Widget child,
}) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: child,
  );
}

  Widget _buildSectionHeader(
      String title, String actionLabel, VoidCallback onAction) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        AppText(
          title,
          isTitle: true,
          color: Theme.of(context).colorScheme.onSurface,
        ),
        GestureDetector(
          onTap: onAction,
          child: AppText(
            actionLabel,
            isButton: true,
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }

}

// ── CATEGORY CHIP ───────────────────────────────────────────────
class _CategoryChip extends StatelessWidget {
  final CategoryModel category;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: category.bgColor,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  category.emoji,
                  style: const TextStyle(fontSize: 20),
                ),
              ),
            ),
            const SizedBox(height: 6),
            AppText(
              CategoryLocalization.getName(category.id),isCaption: true,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ],
        ),
      ),
    );
  }
}