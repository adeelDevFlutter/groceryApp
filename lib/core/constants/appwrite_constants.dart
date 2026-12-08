// lib/core/constants/appwrite_constants.dart
// lib/core/constants/appwrite_constants.dart
class AppwriteConstants {
  static const String databaseId             = '6a14c8ec001f0b6a8a86';
  static const String productsCollectionId   = 'products';
  static const String categoriesCollectionId = 'categories';
  static const String ordersCollectionId     = 'orders';       // ← add
  static const String bannersCollectionId    = 'banners';
  static const String bucketId              = 'product_images';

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
      'REPLACE_WITH_FUNCTION_ID';
}