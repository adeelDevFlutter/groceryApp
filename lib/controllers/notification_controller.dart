// import 'package:get/get.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:grocery_app/core/services/notification_service.dart';
// import 'package:hive/hive.dart';
// import 'package:grocery_app/core/helpers/appwrite_helper.dart';

// class NotificationController extends GetxController {
//   final RxInt unreadCount = 0.obs;
//   final Rx<NotificationPrefs> prefs = NotificationPrefs().obs;
//   final RxList<AppNotification> notifications = <AppNotification>[].obs;

//   late Box _prefsBox;

//   @override
//   void onInit() {
//     super.onInit();
//     _initLocal();
//     _initFcm();
//     loadNotifications();
//   }

//   Future<void> _initLocal() async {
//     _prefsBox = await Hive.openBox('notification_prefs');
//     final cached = _prefsBox.get('prefs');
//     if (cached != null) {
//       prefs.value = NotificationPrefs.fromMap(Map<String, dynamic>.from(cached));
//     }
//   }

//   Future<void> _initFcm() async {
//     final fcm = FirebaseMessaging.instance;
//     await fcm.requestPermission();
//     final token = await fcm.getToken();
//     if (token != null) {
//       // Save token to the user's Appwrite doc so your backend/function
//       // knows where to send pushes for this user
//       await AppwriteHelper.saveFcmToken(token);
//     }

//     // Foreground push → bump badge + add to list
//     FirebaseMessaging.onMessage.listen((message) {
//       unreadCount.value++;
//       loadNotifications(); // refetch from Appwrite to get the persisted copy
//     });
//   }

//   Future<void> loadNotifications() async {
//     final results = await AppwriteHelper.getNotifications();
//     notifications.assignAll(results);
//     unreadCount.value = results.where((n) => !n.isRead).length;
//   }

//   Future<void> markAllRead() async {
//     await AppwriteHelper.markAllNotificationsRead();
//     unreadCount.value = 0;
//     loadNotifications();
//   }

//   Future<void> updatePref({
//     bool? orderUpdates,
//     bool? promotions,
//     bool? backInStock,
//     bool? cartReminders,
//   }) async {
//     prefs.value = NotificationPrefs(
//       orderUpdates: orderUpdates ?? prefs.value.orderUpdates,
//       promotions: promotions ?? prefs.value.promotions,
//       backInStock: backInStock ?? prefs.value.backInStock,
//       cartReminders: cartReminders ?? prefs.value.cartReminders,
//     );
//     await _prefsBox.put('prefs', prefs.value.toMap());
//     await AppwriteHelper.saveNotificationPrefs(prefs.value.toMap());

//     // Unsubscribe from FCM topics for things the user turned off
//     // (only relevant if you're using topic-based broadcast for promos)
//     if (promotions == false) {
//       await FirebaseMessaging.instance.unsubscribeFromTopic('promotions');
//     } else if (promotions == true) {
//       await FirebaseMessaging.instance.subscribeToTopic('promotions');
//     }
//   }
// }