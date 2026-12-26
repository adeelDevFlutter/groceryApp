// lib/core/constants/appwrite_constants.dart
// lib/core/constants/appwrite_constants.dart
class AppwriteConstants {
  static const String databaseId             = '6a14c8ec001f0b6a8a86';
  static const String productsCollectionId   = 'products';
  static const String categoriesCollectionId = 'categories';
  static const String ordersCollectionId     = 'orders';       // ← add
  static const String bannersCollectionId    = 'banners';
  // FCM token alag chhoti collection mein (orders row size
  // limit poori hai, wahan attribute nahi ban sakta).
  // Document ID = Appwrite user ID, aik user aik document.
  static const String userTokensCollectionId = 'user_tokens';
  static const String bucketId              = 'product_images';

  // REVIEWS + DELIVERY SLOT (muse branch, Dec 2026):
  // Reviews collection Aadi ne console se banayi — Collection ID
  // auto-generated hai (`6b1b1532001b80545b89`), is liye yahan
  // wahi ID hai, `reviews` nahi. Collection na ho to app chalta
  // hai — repository 404 par khaali list deta hai.
  // `deliverySlot` / `statusHistory` orders ke attributes hain —
  // na hon to OrderRepository slot bheje baghair order karta hai
  // (400 par retry).
  static const String reviewsCollectionId    = '6b1b1532001b80545b89';

  // FIX 37 (muse branch): Appwrite Function jo account delete par
  // Appwrite USER record server-side delete karti hai
  // (functions/delete-appwrite-user — Node.js).
  // Function ID Appwrite console se milti hai (Functions ->
  // delete-appwrite-user -> Settings -> Function ID). Jab tak ye
  // placeholder hai, app Function call skip kar deta hai aur
  // delete phir bhi hota hai (Firebase + session) — lekin Appwrite
  // user record reh jata hai. Console steps PR #1 ki body mein
  // (Fix 37) aur functions/delete-appwrite-user/README.md mein
  // dekhein.
  static const String deleteAccountFunctionId =
      '6b18387f0029120a6c2b';

  // ORDER NOTIFICATIONS: Appwrite Function
  // (functions/send-order-notification) jo customer ko
  // "order mil gaya" / "raaste mein hai" notification bhejti
  // hai. Function console mein banane ke baad us ki ID yahan
  // dalni hai — khaali ho to app call skip kar deti hai,
  // order par koi asar nahi.
  static const String orderNotificationFunctionId =
      '6b3026ce0021770d8277';
}