import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/contact_controller.dart';
import 'package:grocery_app/controllers/profile_controllers.dart';
import 'package:grocery_app/core/constants/app_colors.dart';
import 'package:grocery_app/core/constants/widgetHelpers.dart';
import 'package:grocery_app/core/theme/app_bar_extension.dart';
import 'package:grocery_app/core/theme/app_colors.dart';
import 'package:grocery_app/shared/widgets/app_text.dart';

class ContactUsView extends StatefulWidget {
  const ContactUsView({super.key});

  @override
  State<ContactUsView> createState() => _ContactUsViewState();
}

class _ContactUsViewState extends State<ContactUsView> {
  final _formKey      = GlobalKey<FormState>();
  final _subjectCtrl  = TextEditingController();
  final _messageCtrl  = TextEditingController();

  String _selectedSubject = '';

  final List<String> _subjects = [
    'contact_subject_order',
    'contact_subject_payment',
    'contact_subject_delivery',
    'contact_subject_product',
    'contact_subject_account',
    'contact_subject_other',
  ];

  @override
  void dispose() {
    _subjectCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

 Future<void> _send() async {
   final ctrl = Get.find<ContactController>();
  if (ctrl.isSending) return;   // ✅ hard guard

  if (!_formKey.currentState!.validate()) return;
  FocusScope.of(context).unfocus();

  final result = await ctrl.sendMessage(
    subject: _selectedSubject.isNotEmpty
        ? _selectedSubject.tr
        : _subjectCtrl.text,
    message: _messageCtrl.text,
  );

  if (!mounted) return;

  if (result.ok) {
    // 1. Pop the current route FIRST
    Get.back();

    // 2. THEN show success snackbar on the previous screen
    WidgetHelpers.successSnackbar(
      'success'.tr,
      'message_sent'.tr,
    );
  } else {
    // Failure: stay on this screen, show error
    WidgetHelpers.errorSnackbar(
      'error'.tr,
      result.localizedMessage,
    );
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
          'contact_us'.tr,
          isTitle: true,
          color: theme.colorScheme.onSurface,
        ),
        centerTitle: true,
      ),
      body: GetBuilder<ContactController>(
        builder: (ctrl) => SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── HEADER CARD ───────────────────────
                _headerCard(context),
                const SizedBox(height: 24),

                // ── FROM (read-only) ──────────────────
                _fieldLabel(context, 'contact_from'.tr),
                const SizedBox(height: 8),
                _readOnlyUserCard(context),
                const SizedBox(height: 20),

                // ── SUBJECT ───────────────────────────
                _fieldLabel(context, 'contact_subject'.tr),
                const SizedBox(height: 8),
                _subjectSelector(context),
                const SizedBox(height: 20),

                // ── MESSAGE ───────────────────────────
                _fieldLabel(context, 'contact_message'.tr),
                const SizedBox(height: 8),
                _messageField(context),
                const SizedBox(height: 32),

                // ── SEND BUTTON ───────────────────────
                _sendButton(context, ctrl),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── HEADER ──────────────────────────────────────────
  Widget _headerCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withOpacity(0.12),
            AppColors.success.withOpacity(0.12),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.support_agent_rounded,
              color: AppColors.primary,
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  'contact_how_can_we_help'.tr,
                  isBody: true,
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
                const SizedBox(height: 4),
                AppText(
                  'contact_typically_reply'.tr,
                  isCaption: true,
                  color: Colors.grey.shade600,
                  height: 1.3,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── READ-ONLY USER CARD ─────────────────────────────
  Widget _readOnlyUserCard(BuildContext context) {
    final theme = Theme.of(context);

    return GetBuilder<ProfileController>(
      builder: (profile) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: Colors.grey.shade200,
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            _readOnlyRow(
              context,
              icon: Icons.person_outline_rounded,
              label: 'contact_name'.tr,
              value: profile.name.trim().isNotEmpty
                  ? profile.name
                  : '—',
            ),
            const Divider(height: 20),
            _readOnlyRow(
              context,
              icon: Icons.mail_outline_rounded,
              label: 'contact_email'.tr,
              value: profile.email.trim().isNotEmpty
                  ? profile.email
                  : '—',
            ),
          ],
        ),
      ),
    );
  }

  Widget _readOnlyRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                label,
                isCaption: true,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w600,
              ),
              const SizedBox(height: 2),
              AppText(
                value,
                isBody: true,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── SUBJECT SELECTOR ────────────────────────────────
  Widget _subjectSelector(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.grey.shade200,
          width: 1.5,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedSubject.isEmpty
              ? null
              : _selectedSubject,
          isExpanded: true,
          hint: AppText(
            'contact_select_subject'.tr,
            isBody: true,
            color: Colors.grey.shade500,
          ),
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: AppColors.primary,
          ),
          borderRadius: BorderRadius.circular(14),
          items: _subjects.map((key) {
            return DropdownMenuItem<String>(
              value: key,
              child: AppText(
                key.tr,
                isBody: true,
                color: theme.colorScheme.onSurface,
              ),
            );
          }).toList(),
          onChanged: (value) {
            setState(() => _selectedSubject = value ?? '');
          },
        ),
      ),
    );
  }

  // ── MESSAGE FIELD ───────────────────────────────────
  Widget _messageField(BuildContext context) {
    final theme = Theme.of(context);

    return TextFormField(
      controller: _messageCtrl,
      maxLines: 6,
      minLines: 4,
      maxLength: 1000,
      textCapitalization: TextCapitalization.sentences,
      inputFormatters: [
        LengthLimitingTextInputFormatter(1000),
      ],
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: theme.colorScheme.onSurface,
        height: 1.45,
      ),
      validator: (v) {
        if (v == null || v.trim().isEmpty) {
          return 'contact_message_required'.tr;
        }
        if (v.trim().length < 10) {
          return 'contact_message_too_short'.tr;
        }
        return null;
      },
      decoration: InputDecoration(
        hintText: 'contact_message_hint'.tr,
        hintStyle: TextStyle(
          color: Colors.grey.shade500,
          fontSize: 13,
        ),
        filled: true,
        fillColor: theme.cardColor,
        contentPadding: const EdgeInsets.all(16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: Colors.grey.shade200,
            width: 1.5,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: AppColors.primary,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: AppColors.error,
            width: 1.5,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: AppColors.error,
            width: 2,
          ),
        ),
        counterStyle: TextStyle(
          color: Colors.grey.shade500,
          fontSize: 11,
        ),
      ),
    );
  }

  // ── SEND BUTTON ─────────────────────────────────────
  Widget _sendButton(BuildContext context, ContactController ctrl) {
    final disabled = ctrl.isSending;

    return GestureDetector(
      onTap: disabled ? null : _send,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: disabled
                ? [Colors.grey.shade300, Colors.grey.shade300]
                : [AppColors.primary, AppColors.success],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: disabled
              ? []
              : [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.35),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
        ),
        child: Center(
          child: disabled
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2.5,
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.send_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    AppText(
                      'contact_send'.tr,
                      isButton: true,
                      color: Colors.white,
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  // ── FIELD LABEL ─────────────────────────────────────
  Widget _fieldLabel(BuildContext context, String label) {
    return AppText(
      label,
      isCaption: true,
      fontWeight: FontWeight.w700,
      color: AppColors.primary,
      style: const TextStyle(letterSpacing: 0.5),
    );
  }
}