// // lib/modules/pages/rate_us_view.dart
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';

// class RateUsView extends StatefulWidget {
//   const RateUsView({super.key});

//   @override
//   State<RateUsView> createState() => _RateUsViewState();
// }

// class _RateUsViewState extends State<RateUsView>
//     with TickerProviderStateMixin {
//   int    _rating        = 0;
//   int    _hoveredStar   = 0;
//   final  _reviewCtrl    = TextEditingController();
//   bool   _submitted     = false;
//   bool   _submitting    = false;

//   late final AnimationController _scaleCtrl;
//   late final Animation<double>   _scaleAnim;
//   late final AnimationController _successCtrl;
//   late final Animation<double>   _successAnim;

//   @override
//   void initState() {
//     super.initState();
//     _scaleCtrl = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 300),
//     );
//     _scaleAnim = CurvedAnimation(
//         parent: _scaleCtrl, curve: Curves.elasticOut);

//     _successCtrl = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 600),
//     );
//     _successAnim = CurvedAnimation(
//         parent: _successCtrl, curve: Curves.elasticOut);
//   }

//   @override
//   void dispose() {
//     _scaleCtrl.dispose();
//     _successCtrl.dispose();
//     _reviewCtrl.dispose();
//     super.dispose();
//   }

//   String get _ratingLabel {
//     switch (_rating) {
//       case 1: return 'Poor 😞';
//       case 2: return 'Fair 😐';
//       case 3: return 'Good 🙂';
//       case 4: return 'Great 😊';
//       case 5: return 'Excellent! 🤩';
//       default: return 'Tap a star to rate';
//     }
//   }

//   Color get _ratingColor {
//     switch (_rating) {
//       case 1: return const Color(0xFFE53935);
//       case 2: return const Color(0xFFFF9800);
//       case 3: return const Color(0xFF2196F3);
//       case 4: return const Color(0xFF4CAF50);
//       case 5: return const Color(0xFF2E7D32);
//       default: return Colors.grey;
//     }
//   }

//   Future<void> _submit() async {
//   if (_rating == 0) {
//     Get.snackbar(
//       'Please Rate Us',
//       'Tap a star to give your rating',
//       backgroundColor: const Color(0xFFFF9800),
//       colorText: Colors.white,
//       snackPosition: SnackPosition.BOTTOM,
//       margin: const EdgeInsets.all(16),
//       borderRadius: 12,
//     );
//     return;
//   }

//   setState(() => _submitting = true);

//   try {
//     // ── Save to Firestore ─────────────────────────
//     final user = FirebaseAuth.instance.currentUser;

//     await FirebaseFirestore.instance
//         .collection('reviews')
//         .add({
//       'rating':    _rating,
//       'review':    _reviewCtrl.text.trim(),
//       'chips':     _selectedChips.toList(),
//       'userId':    user?.uid ?? 'guest',
//       'userEmail': user?.email ?? 'Guest User',
//       'userName':  user?.displayName ?? '',
//       'createdAt': FieldValue.serverTimestamp(),
//       'appVersion': '1.0.0',
//     });

//     setState(() {
//       _submitting = false;
//       _submitted  = true;
//     });
//     _successCtrl.forward();

//   } catch (e) {
//     setState(() => _submitting = false);
//     Get.snackbar(
//       'Error',
//       'Failed to submit review. Please try again.',
//       backgroundColor: const Color(0xFFE53935),
//       colorText: Colors.white,
//       snackPosition: SnackPosition.BOTTOM,
//       margin: const EdgeInsets.all(16),
//       borderRadius: 12,
//     );
//   }
// }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF2F5F0),
//       appBar: AppBar(
//         backgroundColor: Colors.transparent,
//         forceMaterialTransparency: true,
//         elevation: 0,
//         leading: GestureDetector(
//           onTap: () => Get.back(),
//           child: Container(
//             margin: const EdgeInsets.all(8),
//             decoration: const BoxDecoration(
//               color: Colors.white,
//               shape: BoxShape.circle,
//             ),
//             child: const Icon(Icons.arrow_back_ios_new,
//                 size: 18, color: Color(0xFF1A1A2E)),
//           ),
//         ),
//         title: const Text('Rate Our App',
//             style: TextStyle(
//                 fontSize: 18,
//                 fontWeight: FontWeight.w800,
//                 color: Color(0xFF1A1A2E))),
//         centerTitle: true,
//       ),
//       body: _submitted ? _buildSuccess() : _buildForm(),
//     );
//   }

//   // ── FORM ──────────────────────────────────────────────
//   Widget _buildForm() {
//     return SingleChildScrollView(
//       padding: const EdgeInsets.all(24),
//       child: Column(
//         children: [
//           const SizedBox(height: 12),

//           // App icon
//           Container(
//             width: 90,
//             height: 90,
//             decoration: BoxDecoration(
//               gradient: const LinearGradient(
//                 colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)],
//                 begin: Alignment.topLeft,
//                 end: Alignment.bottomRight,
//               ),
//               borderRadius: BorderRadius.circular(22),
//               boxShadow: [
//                 BoxShadow(
//                   color: const Color(0xFF4CAF50).withOpacity(0.35),
//                   blurRadius: 20,
//                   offset: const Offset(0, 8),
//                 ),
//               ],
//             ),
//             child: const Center(
//               child: Text('🛒',
//                   style: TextStyle(fontSize: 42)),
//             ),
//           ),
//           const SizedBox(height: 20),

//           const Text('Enjoying Grocery App?',
//               style: TextStyle(
//                   fontSize: 22,
//                   fontWeight: FontWeight.w800,
//                   color: Color(0xFF1A1A2E))),
//           const SizedBox(height: 8),
//           Text(
//             'Your feedback helps us improve.\nTell us what you think!',
//             textAlign: TextAlign.center,
//             style: TextStyle(
//                 fontSize: 14,
//                 color: Colors.grey[500],
//                 height: 1.5),
//           ),
//           const SizedBox(height: 36),

//           // ── Stars ─────────────────────────────────────
//           Container(
//             padding: const EdgeInsets.all(2),
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(20),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withOpacity(0.05),
//                   blurRadius: 12,
//                 ),
//               ],
//             ),
//             child: Column(
//               children: [
//                 const Text('How would you rate us?',
//                     style: TextStyle(
//                         fontSize: 15,
//                         fontWeight: FontWeight.w700,
//                         color: Color(0xFF1A1A2E))),
//                 const SizedBox(height: 20),

//                 // Star row
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: List.generate(5, (i) {
//                     final star     = i + 1;
//                     final filled   = star <= (_hoveredStar > 0
//                         ? _hoveredStar
//                         : _rating);
//                     return GestureDetector(
//                       onTap: () {
//                         setState(() => _rating = star);
//                         _scaleCtrl.forward(from: 0);
//                       },
//                       child: MouseRegion(
//                         onEnter: (_) =>
//                             setState(() => _hoveredStar = star),
//                         onExit: (_) =>
//                             setState(() => _hoveredStar = 0),
//                         child: AnimatedContainer(
//                           duration:
//                               const Duration(milliseconds: 150),
//                           padding: const EdgeInsets.all(6),
//                           child: Icon(
//                             filled
//                                 ? Icons.star_rounded
//                                 : Icons.star_outline_rounded,
//                             color: filled
//                                 ? const Color(0xFFFFC107)
//                                 : Colors.grey[300],
//                             size: filled ? 48 : 44,
//                           ),
//                         ),
//                       ),
//                     );
//                   }),
//                 ),
//                 const SizedBox(height: 12),

//                 // Rating label
//                 AnimatedDefaultTextStyle(
//                   duration: const Duration(milliseconds: 200),
//                   style: TextStyle(
//                     fontSize: _rating > 0 ? 16 : 14,
//                     fontWeight: _rating > 0
//                         ? FontWeight.w700
//                         : FontWeight.w400,
//                     color: _ratingColor,
//                   ),
//                   child: Text(_ratingLabel),
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(height: 20),

//           // ── Review text ────────────────────────────────
//           Container(
//             padding: const EdgeInsets.all(20),
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(20),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withOpacity(0.05),
//                   blurRadius: 12,
//                 ),
//               ],
//             ),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const Text('Write a Review (Optional)',
//                     style: TextStyle(
//                         fontSize: 14,
//                         fontWeight: FontWeight.w700,
//                         color: Color(0xFF1A1A2E))),
//                 const SizedBox(height: 12),
//                 TextField(
//                   controller: _reviewCtrl,
//                   maxLines: 4,
//                   maxLength: 300,
//                   textCapitalization:
//                       TextCapitalization.sentences,
//                   decoration: InputDecoration(
//                     hintText:
//                         'Share your experience with us...',
//                     hintStyle: TextStyle(
//                         color: Colors.grey[400],
//                         fontSize: 14),
//                     filled: true,
//                     fillColor: const Color(0xFFF8F8F8),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(12),
//                       borderSide: const BorderSide(
//                           color: Color(0xFFE0E0E0)),
//                     ),
//                     enabledBorder: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(12),
//                       borderSide: const BorderSide(
//                           color: Color(0xFFE0E0E0)),
//                     ),
//                     focusedBorder: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(12),
//                       borderSide: const BorderSide(
//                           color: Color(0xFF4CAF50),
//                           width: 1.5),
//                     ),
//                     contentPadding: const EdgeInsets.all(14),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(height: 28),

//           // ── Quick feedback chips ───────────────────────
//           if (_rating > 0) ...[
//             const Align(
//               alignment: Alignment.centerLeft,
//               child: Text('What did you like?',
//                   style: TextStyle(
//                       fontSize: 14,
//                       fontWeight: FontWeight.w700,
//                       color: Color(0xFF1A1A2E))),
//             ),
//             const SizedBox(height: 12),
//             _buildChips(),
//             const SizedBox(height: 28),
//           ],

//           // ── Submit button ──────────────────────────────
//           SizedBox(
//             width: double.infinity,
//             height: 56,
//             child: ElevatedButton(
//               onPressed: _submitting ? null : _submit,
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: const Color(0xFF4CAF50),
//                 foregroundColor: Colors.white,
//                 shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(16)),
//                 elevation: 0,
//               ),
//               child: _submitting
//                   ? const SizedBox(
//                       width: 22, height: 22,
//                       child: CircularProgressIndicator(
//                           color: Colors.white,
//                           strokeWidth: 2.5))
//                   : const Text('Submit Review',
//                       style: TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.w700)),
//             ),
//           ),
//           const SizedBox(height: 12),

//           // Skip
//           TextButton(
//             onPressed: () => Get.back(),
//             child: Text('Maybe Later',
//                 style: TextStyle(
//                     color: Colors.grey[500], fontSize: 14)),
//           ),
//         ],
//       ),
//     );
//   }

//   // ── QUICK FEEDBACK CHIPS ──────────────────────────────
//   final Set<String> _selectedChips = {};
//   final List<String> _positiveChips = [
//     '🚀 Fast Delivery', '🛒 Easy to Use',
//     '🥦 Fresh Products', '💰 Good Prices',
//     '📦 Great Selection', '⭐ Excellent Service',
//   ];
//   final List<String> _negativeChips = [
//     '🐌 Slow Delivery', '😕 Hard to Navigate',
//     '📦 Limited Products', '💸 Expensive',
//     '🔧 Needs Improvement', '📱 App Crashes',
//   ];

//   Widget _buildChips() {
//     final chips = _rating >= 4
//         ? _positiveChips
//         : _negativeChips;
//     return Wrap(
//       spacing: 8,
//       runSpacing: 8,
//       children: chips.map((chip) {
//         final selected = _selectedChips.contains(chip);
//         return GestureDetector(
//           onTap: () => setState(() {
//             selected
//                 ? _selectedChips.remove(chip)
//                 : _selectedChips.add(chip);
//           }),
//           child: AnimatedContainer(
//             duration: const Duration(milliseconds: 200),
//             padding: const EdgeInsets.symmetric(
//                 horizontal: 14, vertical: 8),
//             decoration: BoxDecoration(
//               color: selected
//                   ? const Color(0xFF4CAF50)
//                   : Colors.white,
//               borderRadius: BorderRadius.circular(20),
//               border: Border.all(
//                 color: selected
//                     ? const Color(0xFF4CAF50)
//                     : const Color(0xFFE0E0E0),
//               ),
//             ),
//             child: Text(chip,
//                 style: TextStyle(
//                     fontSize: 12,
//                     fontWeight: FontWeight.w600,
//                     color:
//                         selected ? Colors.white : Colors.grey[700])),
//           ),
//         );
//       }).toList(),
//     );
//   }

//   // ── SUCCESS STATE ─────────────────────────────────────
//   Widget _buildSuccess() {
//     return Center(
//       child: Padding(
//         padding: const EdgeInsets.all(32),
//         child: ScaleTransition(
//           scale: _successAnim,
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Container(
//                 width: 100, height: 100,
//                 decoration: BoxDecoration(
//                   color: const Color(0xFFE8F5E9),
//                   shape: BoxShape.circle,
//                 ),
//                 child: const Center(
//                   child: Text('🎉',
//                       style: TextStyle(fontSize: 50)),
//                 ),
//               ),
//               const SizedBox(height: 24),
//               const Text('Thank You! 💚',
//                   style: TextStyle(
//                       fontSize: 26,
//                       fontWeight: FontWeight.w800,
//                       color: Color(0xFF1A1A2E))),
//               const SizedBox(height: 12),
//               Text(
//                 'Your feedback means the world to us.\nWe\'re always working to make\nGrocery App better for you!',
//                 textAlign: TextAlign.center,
//                 style: TextStyle(
//                     fontSize: 14,
//                     color: Colors.grey[500],
//                     height: 1.6),
//               ),
//               const SizedBox(height: 32),

//               // Stars display
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: List.generate(
//                   5,
//                   (i) => Icon(
//                     i < _rating
//                         ? Icons.star_rounded
//                         : Icons.star_outline_rounded,
//                     color: i < _rating
//                         ? const Color(0xFFFFC107)
//                         : Colors.grey[300],
//                     size: 36,
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 36),

//               SizedBox(
//                 width: double.infinity,
//                 height: 54,
//                 child: ElevatedButton(
//                   onPressed: () => Get.back(),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: const Color(0xFF4CAF50),
//                     foregroundColor: Colors.white,
//                     shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(16)),
//                     elevation: 0,
//                   ),
//                   child: const Text('Back to Home',
//                       style: TextStyle(
//                           fontSize: 15,
//                           fontWeight: FontWeight.w700)),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }



// lib/modules/pages/rate_us_view.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/core/constants/app_colors.dart';
import 'package:grocery_app/core/theme/app_bar_extension.dart';
import 'package:grocery_app/core/theme/app_colors.dart';
import 'package:grocery_app/shared/widgets/app_text.dart';

class RateUsView extends StatefulWidget {
  const RateUsView({super.key});

  @override
  State<RateUsView> createState() => _RateUsViewState();
}

class _RateUsViewState extends State<RateUsView>
    with TickerProviderStateMixin {
  int _rating = 0;
  int _hoveredStar = 0;
  final _reviewCtrl = TextEditingController();
  bool _submitted = false;
  bool _submitting = false;

  late final AnimationController _scaleCtrl;
  late final Animation<double> _scaleAnim;
  late final AnimationController _successCtrl;
  late final Animation<double> _successAnim;

  @override
  void initState() {
    super.initState();
    _scaleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _scaleAnim = CurvedAnimation(
        parent: _scaleCtrl, curve: Curves.elasticOut);

    _successCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _successAnim = CurvedAnimation(
        parent: _successCtrl, curve: Curves.elasticOut);
  }

  @override
  void dispose() {
    _scaleCtrl.dispose();
    _successCtrl.dispose();
    _reviewCtrl.dispose();
    super.dispose();
  }

  String get _ratingLabel {
    switch (_rating) {
      case 1:
        return 'rate_poor'.tr;
      case 2:
        return 'rate_fair'.tr;
      case 3:
        return 'rate_good'.tr;
      case 4:
        return 'rate_great'.tr;
      case 5:
        return 'rate_excellent'.tr;
      default:
        return 'rate_tap_star'.tr;
    }
  }

  Color get _ratingColor {
    switch (_rating) {
      case 1:
        return AppColors.error;
      case 2:
        return AppColors.warning;
      case 3:
        return const Color(0xFF2196F3);
      case 4:
        return AppColors.primary;
      case 5:
        return AppColors.success;
      default:
        return Colors.grey;
    }
  }

  Future<void> _submit() async {
    if (_rating == 0) {
      Get.snackbar(
        'rate_please_rate'.tr,
        'rate_tap_star_message'.tr,
        backgroundColor: AppColors.warning,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
      return;
    }

    setState(() => _submitting = true);

    try {
      final user = FirebaseAuth.instance.currentUser;

      await FirebaseFirestore.instance
          .collection('reviews')
          .add({
        'rating': _rating,
        'review': _reviewCtrl.text.trim(),
        'chips': _selectedChips.toList(),
        'userId': user?.uid ?? 'guest',
        'userEmail': user?.email ?? 'Guest User',
        'userName': user?.displayName ?? '',
        'createdAt': FieldValue.serverTimestamp(),
        'appVersion': '1.0.0',
      });

      setState(() {
        _submitting = false;
        _submitted = true;
      });
      _successCtrl.forward();
    } catch (e) {
      setState(() => _submitting = false);
      Get.snackbar(
        'error'.tr,
        'rate_submit_error'.tr,
        backgroundColor: AppColors.error,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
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
        leading: GestureDetector(
          onTap: () => Get.back(),
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: theme.cardColor,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.arrow_back_ios_new,
              size: 18,
              color: theme.colorScheme.onSurface,
            ),
          ),
        ),
        title: AppText(
          'rate_us'.tr,
          isTitle: true,
          color: theme.colorScheme.onSurface,
        ),
        centerTitle: true,
      ),
      body: _submitted ? _buildSuccess(context) : _buildForm(context),
    );
  }

  // ── FORM ──────────────────────────────────────────────
  Widget _buildForm(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 12),

          // App icon
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.success],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.35),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Center(
              child: Text('🛒', style: TextStyle(fontSize: 42)),
            ),
          ),
          const SizedBox(height: 20),

          AppText(
            'rate_title'.tr,
            isHeading: true,
            color: theme.colorScheme.onSurface,
          ),
          const SizedBox(height: 8),
          AppText(
            'rate_sub'.tr,
            isBody: true,
            color: Colors.grey.shade500,
            textAlign: TextAlign.center,
            height: 1.5,
          ),
          const SizedBox(height: 36),

          // ── Stars ─────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 12,
                ),
              ],
            ),
            child: Column(
              children: [
                AppText(
                  'rate_question'.tr,
                  isBody: true,
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurface,
                ),
                const SizedBox(height: 20),

                // Star row
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (i) {
                    final star = i + 1;
                    final filled = star <= (_hoveredStar > 0
                        ? _hoveredStar
                        : _rating);
                    return GestureDetector(
                      onTap: () {
                        setState(() => _rating = star);
                        _scaleCtrl.forward(from: 0);
                      },
                      child: MouseRegion(
                        onEnter: (_) =>
                            setState(() => _hoveredStar = star),
                        onExit: (_) =>
                            setState(() => _hoveredStar = 0),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          padding: const EdgeInsets.all(6),
                          child: Icon(
                            filled
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            color: filled
                                ? const Color(0xFFFFC107)
                                : Colors.grey[300],
                            size: filled ? 48 : 44,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 12),

                // Rating label
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 200),
                  style: TextStyle(
                    fontSize: _rating > 0 ? 16 : 14,
                    fontWeight: _rating > 0
                        ? FontWeight.w700
                        : FontWeight.w400,
                    color: _ratingColor,
                  ),
                  child: Text(_ratingLabel),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // ── Review text ────────────────────────────────
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 12,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  'rate_write_review'.tr,
                  isBody: true,
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurface,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _reviewCtrl,
                  maxLines: 4,
                  maxLength: 300,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText: 'rate_review_hint'.tr,
                    hintStyle: TextStyle(
                        color: Colors.grey[400],
                        fontSize: 14),
                    filled: true,
                    fillColor: theme.scaffoldBackgroundColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                          color: Color(0xFFE0E0E0)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                          color: Color(0xFFE0E0E0)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                          color: AppColors.primary,
                          width: 1.5),
                    ),
                    contentPadding: const EdgeInsets.all(14),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          // ── Quick feedback chips ───────────────────────
          if (_rating > 0) ...[
            Align(
              alignment: Alignment.centerLeft,
              child: AppText(
                'rate_what_did_you_like'.tr,
                isBody: true,
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 12),
            _buildChips(context),
            const SizedBox(height: 28),
          ],

          // ── Submit button ──────────────────────────────
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _submitting ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
              child: _submitting
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5))
                  : AppText(
                      'rate_submit_review'.tr,
                      isButton: true,
                      color: Colors.white,
                    ),
            ),
          ),
          const SizedBox(height: 12),

          // Skip
          TextButton(
            onPressed: () => Get.back(),
            child: AppText(
              'rate_maybe_later'.tr,
              isButton: true,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  // ── QUICK FEEDBACK CHIPS ──────────────────────────────
  final Set<String> _selectedChips = {};
  
  List<String> get _positiveChips => [
    'rate_chip_fast_delivery'.tr,
    'rate_chip_easy_to_use'.tr,
    'rate_chip_fresh_products'.tr,
    'rate_chip_good_prices'.tr,
    'rate_chip_great_selection'.tr,
    'rate_chip_excellent_service'.tr,
  ];
  
  List<String> get _negativeChips => [
    'rate_chip_slow_delivery'.tr,
    'rate_chip_hard_to_navigate'.tr,
    'rate_chip_limited_products'.tr,
    'rate_chip_expensive'.tr,
    'rate_chip_needs_improvement'.tr,
    'rate_chip_app_crashes'.tr,
  ];

  Widget _buildChips(BuildContext context) {
    final chips = _rating >= 4 ? _positiveChips : _negativeChips;
    final theme = Theme.of(context);

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: chips.map((chip) {
        final selected = _selectedChips.contains(chip);
        return GestureDetector(
          onTap: () => setState(() {
            selected
                ? _selectedChips.remove(chip)
                : _selectedChips.add(chip);
          }),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(
                horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: selected
                  ? AppColors.primary
                  : theme.cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: selected
                    ? AppColors.primary
                    : Colors.grey.shade300,
              ),
            ),
            child: AppText(
              chip,
              isCaption: true,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : Colors.grey.shade700,
            ),
          ),
        );
      }).toList(),
    );
  }

  // ── SUCCESS STATE ─────────────────────────────────────
  Widget _buildSuccess(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: ScaleTransition(
          scale: _successAnim,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Text('🎉', style: TextStyle(fontSize: 50)),
                ),
              ),
              const SizedBox(height: 24),
              AppText(
                'rate_thank_you'.tr,
                isHeading: true,
                color: theme.colorScheme.onSurface,
              ),
              const SizedBox(height: 12),
              AppText(
                'rate_feedback_noted'.tr,
                isBody: true,
                color: Colors.grey.shade500,
                textAlign: TextAlign.center,
                height: 1.6,
              ),
              const SizedBox(height: 32),

              // Stars display
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  5,
                  (i) => Icon(
                    i < _rating
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    color: i < _rating
                        ? const Color(0xFFFFC107)
                        : Colors.grey[300],
                    size: 36,
                  ),
                ),
              ),
              const SizedBox(height: 36),

              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: () => Get.back(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  child: AppText(
                    'rate_back_to_home'.tr,
                    isButton: true,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}