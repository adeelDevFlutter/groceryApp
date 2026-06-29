// // lib/core/services/rate_app_service.dart
// import 'package:in_app_review/in_app_review.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:url_launcher/url_launcher.dart';

// class RateAppService {
//   static final InAppReview _inAppReview = InAppReview.instance;

//   // ── Keys for tracking prompt logic ──────────────────────
//   static const _keyAppOpenCount = 'rate_app_open_count';
//   static const _keyHasRated = 'rate_app_has_rated';
//   static const _keyLastPromptDate = 'rate_app_last_prompt_date';
//   static const _keyDontAskAgain = 'rate_app_dont_ask_again';

//   // ── Tune these to your liking ───────────────────────────
//   static const int _minAppOpensBeforePrompt = 3;
//   static const int _minDaysBetweenPrompts = 14;

//   /// Call this once on every app launch (e.g. in main() after first frame,
//   /// or in your splash/navigation init) to track usage.
//   static Future<void> recordAppOpen() async {
//     final prefs = await SharedPreferences.getInstance();
//     final count = prefs.getInt(_keyAppOpenCount) ?? 0;
//     await prefs.setInt(_keyAppOpenCount, count + 1);
//   }

//   /// Call this after a positive moment in the user's journey —
//   /// e.g. after a successful order, not right after opening the app.
//   /// Decides internally whether it's actually appropriate to prompt.
//   static Future<void> maybePromptForReview() async {
//     final prefs = await SharedPreferences.getInstance();

//     final hasRated = prefs.getBool(_keyHasRated) ?? false;
//     final dontAskAgain = prefs.getBool(_keyDontAskAgain) ?? false;
//     if (hasRated || dontAskAgain) return;

//     final openCount = prefs.getInt(_keyAppOpenCount) ?? 0;
//     if (openCount < _minAppOpensBeforePrompt) return;

//     final lastPromptMillis = prefs.getInt(_keyLastPromptDate);
//     if (lastPromptMillis != null) {
//       final lastPrompt = DateTime.fromMillisecondsSinceEpoch(lastPromptMillis);
//       final daysSince = DateTime.now().difference(lastPrompt).inDays;
//       if (daysSince < _minDaysBetweenPrompts) return;
//     }

//     final isAvailable = await _inAppReview.isAvailable();
//     if (!isAvailable) return;

//     await _inAppReview.requestReview();

//     // Record that we prompted — note: the native API gives no callback
//     // for whether the user actually rated, by design (prevents gaming it)
//     await prefs.setInt(_keyLastPromptDate, DateTime.now().millisecondsSinceEpoch);
//   }

//   /// Call this from a "Rate Us" button in Profile/Settings — always
//   /// attempts the native prompt, falling back to opening the store
//   /// listing directly if the in-app prompt isn't available.
//   static Future<void> requestReviewManually() async {
//     final isAvailable = await _inAppReview.isAvailable();
//     if (isAvailable) {
//       await _inAppReview.requestReview();
//     } else {
//       await openStoreListing();
//     }

//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setBool(_keyHasRated, true); // assume manual tap = satisfied with flow
//   }

//   /// Opens the app's store page directly — use as fallback or as the
//   /// "Write a Review" deep-link if you want users to land directly on
//   /// the review-writing screen instead of the generic native popup.
//   static Future<void> openStoreListing() async {
//     await _inAppReview.openStoreListing(
//       appStoreId: 'YOUR_APPLE_APP_STORE_ID', // numeric ID from App Store Connect
//       // microsoftStoreId is also supported if you ship to Windows Store
//     );
//   }

//   /// Call if the user explicitly says "Don't ask again" in a custom dialog
//   static Future<void> setDontAskAgain() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setBool(_keyDontAskAgain, true);
//   }

//   static Future<void> markAsRated() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setBool(_keyHasRated, true);
//   }
// }