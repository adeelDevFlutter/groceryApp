import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/language_controller.dart';
import 'package:grocery_app/controllers/profile_controllers.dart';
import 'package:grocery_app/controllers/theme_controller.dart';
import 'package:grocery_app/core/constants/app_colors.dart';
import 'package:grocery_app/core/constants/app_dialogues.dart';
import 'package:grocery_app/core/constants/widgetHelpers.dart';
import 'package:grocery_app/core/routes/app_routes.dart';
import 'package:grocery_app/core/services/guest_mode_service.dart';
import 'package:grocery_app/core/theme/app_bar_extension.dart';
import 'package:grocery_app/core/theme/app_colors.dart';
import 'package:grocery_app/shared/widgets/app_text.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver  {
  late final AnimationController _fadeCtrl;
  late final Animation<double> _fadeAnim;
  final languageController = Get.find<LanguageController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _fadeCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 400));
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _fadeCtrl.forward();
  }

  @override
  void dispose() {
      WidgetsBinding.instance.removeObserver(this);
    _fadeCtrl.dispose();
    super.dispose();
  }

  @override
void didChangeAppLifecycleState(
  AppLifecycleState state,
) {
  if (state == AppLifecycleState.resumed) {
    final controller =
        Get.find<ProfileController>();

    controller.refreshNotificationPermission();
  }
}

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        forceMaterialTransparency: true,
        elevation: 0,
        systemOverlayStyle: context.statusBarStyle,
        title: AppText(
          'profile'.tr,
          isTitle: true,
          color: theme.colorScheme.onSurface,
        ),
        centerTitle: true,
        actions: [
          GestureDetector(
            onTap: () {
              if (Get.find<GuestService>().isGuest) {
                AppDialogs.showLoginRequired(
                  action: 'edit your profile',
                );
                return;
              }
              Get.toNamed(AppRoutes.editProfile);
            },
            child: Container(
              margin: const EdgeInsets.all(8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: AppText(
                'edit'.tr,
                isCaption: true,
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnim,
        child: GetBuilder<ProfileController>(
          builder: (ctrl) => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              children: [
                _buildHeader(context, ctrl),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: SafeArea(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── ACCOUNT ──
                        _sectionTitle(context, 'account'.tr),
                        const SizedBox(height: 12),
                        _menuCard(context, [
                          _tile(
                            context,
                            icon: Icons.miscellaneous_services_outlined,
                            label: 'Everyday Services'.tr,
                            iconBg: const Color(0xFFE3F2FD),
                            iconColor: const Color(0xFF1E88E5),
                            onTap: () {
                              Fluttertoast.showToast(
                                  msg: 'coming_soon'.tr,
                                  toastLength: Toast.LENGTH_SHORT,
                                  gravity: ToastGravity.CENTER,
                                  backgroundColor: Theme.of(context).colorScheme.onSurface,
                                  textColor: theme.colorScheme.surface,
                                  fontSize: 14.0);
                            },
                          ),
                          _tile(
                            context,
                            icon: Icons.receipt_long_outlined,
                            label: 'order_history'.tr,
                            iconBg: const Color(0xFFF3E5F5),
                            iconColor: const Color(0xFF9C27B0),
                            onTap: () => Get.toNamed(AppRoutes.orders),
                          ),
                          _tile(
  context,
  icon: Icons.support_agent_outlined,
  label: 'contact_us'.tr,
  iconBg: const Color(0xFFE0F7FA),
  iconColor: const Color(0xFF00ACC1),
  onTap: () {
    if (Get.find<GuestService>().isGuest) {
      AppDialogs.showLoginRequired(action: 'contact us');
      return;
    }
    Get.toNamed(AppRoutes.contactUs);
  },
),
                        ]),
                        const SizedBox(height: 24),

                        // ── PREFERENCES ──
                        _sectionTitle(context, 'preferences'.tr),
                        const SizedBox(height: 12),
                        _menuCard(context, [
                          _tile(
                            context,
                            icon: Icons.notifications_outlined,
                            label: 'notifications'.tr,
                            iconBg: const Color(0xFFFFF3E0),
                            iconColor: const Color(0xFFFF9800),
                            onTap: () {},
                            trailing: _toggle(ctrl.notificationsEnabled,
                                ctrl.toggleNotifications),
                          ),
                        _tile(
  context,
  icon: Icons.brightness_6_outlined,
  label: 'Theme',
  iconBg: const Color(0xFFEEEEEE),
  iconColor: const Color(0xFF1A1A2E),
  onTap: () {
    _showThemeSelector(context);
  },
  trailing: const Icon(
    Icons.chevron_right,
  ),
),
                          _tile(
                            context,
                            icon: Icons.language_outlined,
                            label: 'language'.tr,
                            iconBg: const Color(0xFFE3F2FD),
                            iconColor: const Color(0xFF1E88E5),
                            onTap: () {},
                            trailing: Obx(() {
                              final lang = Get.find<LanguageController>();
                              return DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: lang.isUrdu.value ? 'ur_PK' : 'en_US',
                                  isDense: true,
                                  icon: const Icon(Icons.keyboard_arrow_down),
                                  items: const [
                                    DropdownMenuItem(
                                        value: 'en_US', child: Text('English')),
                                    DropdownMenuItem(
                                        value: 'ur_PK', child: Text('اردو')),
                                  ],
                                  onChanged: (value) {
                                    if (value == 'ur_PK') {
                                      lang.setUrdu();
                                    } else {
                                      lang.setEnglish();
                                    }
                                  },
                                ),
                              );
                            }),
                          ),
                        ]),
                        const SizedBox(height: 30),

                        // ── LOGOUT ──
                        _logoutButton(context, ctrl),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  
  // ── HEADER ────────────────────────────────────────────
  Widget _buildHeader(BuildContext context, ProfileController ctrl) {
  final name    = ctrl.name.trim();
  final email   = ctrl.email.trim();
  final phone   = ctrl.phone.trim();
  final address = ctrl.address.trim();

  final hasEmail   = email.isNotEmpty;
  final hasPhone   = phone.isNotEmpty;
  final hasAddress = address.isNotEmpty;
  final hasInfo    = hasEmail || hasPhone || hasAddress;

  return Container(
    width: double.infinity,
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: [AppColors.primary, AppColors.success],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: const BorderRadius.only(
        bottomLeft: Radius.circular(32),
        bottomRight: Radius.circular(32),
      ),
    ),
    padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // ── AVATAR ─────────────────────────────────────
        Container(
          width: 92,
          height: 92,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
            color: Colors.white.withOpacity(0.2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.12),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipOval(
            child: ctrl.avatarUrl.isNotEmpty
                ? (() {
                    try {
                      final bytes = base64Decode(ctrl.avatarUrl);
                      return Image.memory(
                        bytes,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            _avatarFallback(ctrl.name),
                      );
                    } catch (_) {
                      return Image.network(
                        ctrl.avatarUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            _avatarFallback(ctrl.name),
                      );
                    }
                  })()
                : _avatarFallback(ctrl.name),
          ),
        ),

        const SizedBox(height: 14),

        // ── NAME ──────────────────────────────────────
        AppText(
          name.isNotEmpty ? name : '—',
          isHeading: true,
          color: Colors.white,
        ),

        // ── INFO BLOCK ────────────────────────────────
        if (hasInfo) ...[
          const SizedBox(height: 16),
          ConstrainedBox(
            // SAME max width for every row → icons align vertically
            constraints: const BoxConstraints(maxWidth: 280),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (hasEmail)
                  _infoRow(
                    icon: Icons.mail_outline_rounded,
                    text: email,
                  ),

                if (hasEmail && hasPhone)
                  const SizedBox(height: 8),

                if (hasPhone)
                  _infoRow(
                    icon: Icons.phone_outlined,
                    text: phone,
                  ),

                if ((hasEmail || hasPhone) && hasAddress)
                  const SizedBox(height: 8),

                if (hasAddress)
                  _infoRow(
                    icon: Icons.location_on_rounded,
                    text: address,
                    maxLines: 3,
                  ),
              ],
            ),
          ),
        ],
      ],
    ),
  );
}

// ── REUSABLE INFO ROW ────────────────────────────────
Widget _infoRow({
  required IconData icon,
  required String text,
  int maxLines = 1,
}) {
  return Row(
    crossAxisAlignment: maxLines > 1
        ? CrossAxisAlignment.start
        : CrossAxisAlignment.center,
    children: [
      // Fixed-width icon slot → perfect vertical alignment
      SizedBox(
        width: 22,
        child: Padding(
          padding: EdgeInsets.only(top: maxLines > 1 ? 2 : 0),
          child: Icon(
            icon,
            size: 16,
            color: Colors.white.withOpacity(0.9),
          ),
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Text(
          text,
          textAlign: TextAlign.start,
          maxLines: maxLines,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,          // ← SAME for all rows
            fontWeight: FontWeight.w500,
            height: 1.35,
            letterSpacing: 0.1,
          ),
        ),
      ),
    ],
  );
}

  Widget _avatarFallback(String name) {
    return Container(
      color: Colors.white.withOpacity(0.3),
      child: Center(
        child: Text(
          name.isNotEmpty ? name[0].toUpperCase() : 'U',
          style: const TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  // ── SECTION TITLE ─────────────────────────────────────
  Widget _sectionTitle(BuildContext context, String title) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: AppText(
        title,
        isBody: true,
        fontWeight: FontWeight.w800,
        color: theme.colorScheme.onSurface,
      ),
    );
  }

  // ── MENU CARD ─────────────────────────────────────────
  Widget _menuCard(BuildContext context, List<_TileData> tiles) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: tiles.map((tile) => _buildTile(context, tile)).toList(),
      ),
    );
  }

  Widget _buildTile(BuildContext context, _TileData t) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: t.onTap,
      child: Container(
        color: Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: t.iconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(t.icon, color: t.iconColor, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: AppText(
                t.label,
                isBody: true,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              ),
            ),
            if (t.trailing != null) t.trailing!,
            if (t.value != null)
              AppText(
                t.value!,
                isCaption: true,
                color: Colors.grey.shade500,
                fontWeight: FontWeight.w500,
              ),
            if (t.trailing == null && t.value == null)
              Icon(
                Icons.chevron_right_rounded,
                color: Colors.grey[400],
                size: 22,
              ),
          ],
        ),
      ),
    );
  }

  _TileData _tile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color iconBg,
    required Color iconColor,
    required VoidCallback onTap,
    Widget? trailing,
    String? value,
  }) =>
      _TileData(
        icon: icon,
        label: label,
        iconBg: iconBg,
        iconColor: iconColor,
        onTap: onTap,
        trailing: trailing,
        value: value,
      );

  Widget _toggle(
  bool value,
  Future<void> Function(bool) onChanged,
) {
  return Transform.scale(
    scale: 0.85,
    child: Switch(
      value: value,
      onChanged: (newValue) {
        onChanged(newValue);
      },
      activeColor: AppColors.primary,
      materialTapTargetSize:
          MaterialTapTargetSize.shrinkWrap,
    ),
  );
}

  // ── LOGOUT ────────────────────────────────────────────
  Widget _logoutButton(BuildContext context, ProfileController ctrl) {
    return GestureDetector(
      onTap: () => AppDialogs.showLogoutDialog(),
      child: Container(
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          color: AppColors.error.withOpacity(0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.error.withOpacity(0.2),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.logout_rounded,
              color: AppColors.error,
              size: 22,
            ),
            const SizedBox(width: 12),
            AppText(
              'logout'.tr,
              isButton: true,
              color: AppColors.error,
            ),
          ],
        ),
      ),
    );
  }

  void _showThemeSelector(BuildContext context) {
  final ThemeController themeController =
      Get.find<ThemeController>();

  Get.bottomSheet(
    SafeArea(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(24),
          ),
        ),
        child: Obx(
          () => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Choose Theme',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
      
              const SizedBox(height: 20),
      
              RadioListTile<AppThemeMode>(
                value: AppThemeMode.system,
                groupValue: themeController.themeMode.value,
                title: const Text('System default'),
                secondary: const Icon(
                  Icons.brightness_auto_outlined,
                ),
                onChanged: (value) {
                  if (value != null) {
                    themeController.setTheme(value);
                    Get.back();
                  }
                },
              ),
      
              RadioListTile<AppThemeMode>(
                value: AppThemeMode.light,
                groupValue: themeController.themeMode.value,
                title: const Text('Light'),
                secondary: const Icon(
                  Icons.light_mode_outlined,
                ),
                onChanged: (value) {
                  if (value != null) {
                    themeController.setTheme(value);
                    Get.back();
                  }
                },
              ),
      
              RadioListTile<AppThemeMode>(
                value: AppThemeMode.dark,
                groupValue: themeController.themeMode.value,
                title: const Text('Dark'),
                secondary: const Icon(
                  Icons.dark_mode_outlined,
                ),
                onChanged: (value) {
                  if (value != null) {
                    themeController.setTheme(value);
                    Get.back();
                  }
                },
              ),
      
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    ),
  );
}
}

class _TileData {
  final IconData icon;
  final String label;
  final Color iconBg;
  final Color iconColor;
  final VoidCallback onTap;
  final Widget? trailing;
  final String? value;

  const _TileData({
    required this.icon,
    required this.label,
    required this.iconBg,
    required this.iconColor,
    required this.onTap,
    this.trailing,
    this.value,
  });
}
