// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/widgets/appBackButton.dart';

// class FaqsView extends StatelessWidget {
//   const FaqsView({super.key});

//   static const _faqs = [
//     (
//       q: 'How do I place an order?',
//       a: 'Browse products on the home screen, tap any product to view details, '
//           'add it to your cart, then proceed to checkout. Enter your delivery '
//           'address and confirm your order.',
//     ),
//     (
//       q: 'What areas do you deliver to?',
//       a: 'We are currently delivering within selected areas. We are expanding '
//           'rapidly — check the app for the latest delivery coverage in your area.',
//     ),
//     (
//       q: 'How long does delivery take?',
//       a: 'Standard delivery typically takes 1–3 hours depending on your location '
//           'and order volume. You will receive updates on your order status through '
//           'the app.',
//     ),
//     (
//       q: 'What payment methods are accepted?',
//       a: 'We currently accept Cash on Delivery (COD). Online payment options '
//           'are coming soon.',
//     ),
//     (
//       q: 'Can I cancel or modify my order?',
//       a: 'You can cancel your order before it is dispatched. Once dispatched, '
//           'cancellation is not possible. To modify an order, please contact our '
//           'support team as soon as possible.',
//     ),
//     (
//       q: 'What if I receive a wrong or damaged item?',
//       a: 'We sincerely apologise for any inconvenience. Please contact us within '
//           '24 hours of delivery with a photo of the item. We will arrange a '
//           'replacement or refund promptly.',
//     ),
//     (
//       q: 'Are the products fresh?',
//       a: 'Yes. We source our products from trusted suppliers and conduct quality '
//           'checks before dispatch. Freshness and quality are our top priority.',
//     ),
//     (
//      q: 'Is there a minimum order value?',
//      a: 'Yes. The minimum order value is Rs. 1,000. This helps us maintain efficient delivery and ensure the best service for all customers.',
//     ),
//     (
//       q: 'How do I track my order?',
//       a: 'You can view your order status in the Order History section of the app. '
//           'We are working on live tracking — coming soon.',
//     ),
//     (
//       q: 'How do I contact customer support?',
//       a: 'You can reach us via email at groceryGhar.team@gmail.com or call us at '
//           '+92 333 1727772. We are available 7 days a week.',
//     ),
//   ];

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF2F5F0),
//       appBar: AppBar(
//          backgroundColor: Colors.transparent,
//         forceMaterialTransparency: true,
//         elevation: 0,
//         systemOverlayStyle: const SystemUiOverlayStyle(
//           statusBarColor: Colors.transparent,
//           statusBarIconBrightness: Brightness.dark,
//         ),
//         title: const Text('FAQs'),
//         leading: AppBackButton(),
//       ),
//       body: ListView.separated(
//         physics: const BouncingScrollPhysics(),
//         padding: const EdgeInsets.all(20),
//         itemCount: _faqs.length,
//         separatorBuilder: (_, __) => const SizedBox(height: 10),
//         itemBuilder: (_, i) => _FaqTile(
//           question: _faqs[i].q,
//           answer: _faqs[i].a,
//         ),
//       ),
//     );
//   }
// }

// class _FaqTile extends StatefulWidget {
//   final String question;
//   final String answer;

//   const _FaqTile({required this.question, required this.answer});

//   @override
//   State<_FaqTile> createState() => _FaqTileState();
// }

// class _FaqTileState extends State<_FaqTile> {
//   bool _expanded = false;

//   @override
//   Widget build(BuildContext context) {
//     return AnimatedContainer(
//       duration: const Duration(milliseconds: 250),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.04),
//             blurRadius: 8,
//             offset: const Offset(0, 3),
//           ),
//         ],
//       ),
//       child: ExpansionTile(
//         onExpansionChanged: (v) => setState(() => _expanded = v),
//         tilePadding:
//             const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
//         childrenPadding:
//             const EdgeInsets.fromLTRB(16, 0, 16, 16),
//         shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(16)),
//         collapsedShape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(16)),
//         leading: Container(
//           width: 32,
//           height: 32,
//           decoration: BoxDecoration(
//             color: _expanded
//                 ? const Color(0xFF4CAF50)
//                 : const Color(0xFFE8F5E9),
//             shape: BoxShape.circle,
//           ),
//           child: Center(
//             child: Text(
//               'Q',
//               style: TextStyle(
//                 fontSize: 13,
//                 fontWeight: FontWeight.w800,
//                 color: _expanded
//                     ? Colors.white
//                     : const Color(0xFF4CAF50),
//               ),
//             ),
//           ),
//         ),
//         title: Text(
//           widget.question,
//           style: const TextStyle(
//             fontSize: 13,
//             fontWeight: FontWeight.w700,
//             color: Color(0xFF1A1A2E),
//           ),
//         ),
//         iconColor: const Color(0xFF4CAF50),
//         collapsedIconColor: Colors.grey,
//         children: [
//           Text(
//             widget.answer,
//             style: TextStyle(
//               fontSize: 13,
//               color: Colors.grey[600],
//               height: 1.6,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }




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
      body: ListView.separated(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        itemCount: faqs.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, i) => _FaqTile(
          question: faqs[i]['q']!,
          answer: faqs[i]['a']!,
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