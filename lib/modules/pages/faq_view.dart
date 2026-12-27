import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:grocery_app/core/constants/app_colors.dart';
import 'package:grocery_app/core/theme/app_bar_extension.dart';
import 'package:grocery_app/core/theme/app_colors.dart';
import 'package:grocery_app/shared/widgets/app_text.dart';
import 'package:grocery_app/widgets/appBackButton.dart';

class FaqsView extends StatelessWidget {
  const FaqsView({super.key});

  // Get FAQ data from translation keys
  List<Map<String, String>> get _faqs => [
    {
      'q': 'faq_q1'.tr,
      'a': 'faq_a1'.tr,
    },
    {
      'q': 'faq_q2'.tr,
      'a': 'faq_a2'.tr,
    },
    {
      'q': 'faq_q3'.tr,
      'a': 'faq_a3'.tr,
    },
    {
      'q': 'faq_q4'.tr,
      'a': 'faq_a4'.tr,
    },
    {
      'q': 'faq_q5'.tr,
      'a': 'faq_a5'.tr,
    },
    {
      'q': 'faq_q6'.tr,
      'a': 'faq_a6'.tr,
    },
    {
      'q': 'faq_q7'.tr,
      'a': 'faq_a7'.tr,
    },
    {
      'q': 'faq_q8'.tr,
      'a': 'faq_a8'.tr,
    },
    {
      'q': 'faq_q9'.tr,
      'a': 'faq_a9'.tr,
    },
    {
      'q': 'faq_q10'.tr,
      'a': 'faq_a10'.tr,
    },
    {
      'q': 'faq_q11'.tr,
      'a': 'faq_a11'.tr,
    },
    {
      'q': 'faq_q12'.tr,
      'a': 'faq_a12'.tr,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final faqs = _faqs;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        forceMaterialTransparency: true,
        elevation: 0,
        systemOverlayStyle: context.statusBarStyle,
        title: AppText(
          'faqs_title'.tr,
          isTitle: true,
          color: theme.colorScheme.onSurface,
        ),
        leading: const AppBackButton(),
        centerTitle: true,
      ),
      body: SafeArea(
        top: false,
        child: ListView.separated(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        itemCount: faqs.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, i) => _FaqTile(
          question: faqs[i]['q']!,
          answer: faqs[i]['a']!,
        ),
      ),
      ),
    );
  }
}

class _FaqTile extends StatefulWidget {
  final String question;
  final String answer;

  const _FaqTile({required this.question, required this.answer});

  @override
  State<_FaqTile> createState() => _FaqTileState();
}

class _FaqTileState extends State<_FaqTile> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ExpansionTile(
        onExpansionChanged: (v) => setState(() => _expanded = v),
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        collapsedShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: _expanded ? AppColors.primary : AppColors.primary.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: AppText(
              'faq_q_label'.tr,
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: _expanded ? Colors.white : AppColors.primary,
            ),
          ),
        ),
        title: AppText(
          widget.question,
          isCaption: true,
          fontWeight: FontWeight.w700,
          color: theme.colorScheme.onSurface,
        ),
        iconColor: AppColors.primary,
        collapsedIconColor: Colors.grey.shade400,
        children: [
          AppText(
            widget.answer,
            isBody: true,
            color: Colors.grey.shade600,
            height: 1.6,
          ),
        ],
      ),
    );
  }
}