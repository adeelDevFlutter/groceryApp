// lib/data/repositories/order_repository.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:grocery_app/core/constants/appwrite_constants.dart';
import 'package:grocery_app/core/services/appwrite_service.dart';
import 'package:grocery_app/data/models/cart_model.dart';
import 'package:grocery_app/data/models/order_model.dart';

// ============================================================
// ORDERS — SECURITY NOTES (zaroor padhein, merge se pehle)
// ============================================================
// 1. Har order sirf us user ka hota hai jisne order kiya ho:
//    document permissions `read("user:<firebaseUid>")` /
//    `write("user:<firebaseUid>")` lagti hain. `read("any")` /
//    `write("any")` wapas MAT lao — us se koi bhi shakhs kisi ka
//    bhi order dekh / badal sakta tha.
// 2. Ye permissions tabhi asal mein enforce hongi jab Appwrite
//    console mein `orders` collection par **Document Security ON**
//    ho. Admin ko console mein ja kar ye karna hoga (neeche #4).
// 3. Aik aur zaroori baat: is file ki HTTP calls mein sirf
//    `X-Appwrite-Project` header jata hai, Appwrite session nahi.
//    Document Security ON hone ke baad user-scoped document ko
//    sirf usi user ka authenticated request padh sakega, is liye
//    agla step ye hai ke in calls ke saath Appwrite session bheja
//    jaye (Appwrite SDK ka Databases client, ya session cookie).
//    Jab tak ye na ho, user-scoped permissions likhi to jayengi
//    lekin unauthenticated read par Appwrite 401 de sakta hai —
//    ye is fix ki maloom limitation hai, agle step mein theek hogi.
// 4. ADMIN: orders dekhne ke liye admin ko app ka "any" istemal
//    nahi karna — Appwrite console se ya API key wale server call
//    se orders parhe jayenge. Console mein `orders` collection ki
//    permissions mein admin role / API key ko read dena hoga.
// 5. GUEST: guest checkout pehle se band hai — OrderController.
//    placeOrder() mein `_user == null` ho to order nahi banta aur
//    "Login Required" dikhaya jata hai. Is liye guest ke liye koi
//    "any" permission nahi chahiye.
// 6. Appwrite mein transaction nahi hota — stock decrement
//    best-effort hai (decrementProductStock dekhein).
// ============================================================

class OrderRepository {
  Map<String, String> get _headers => {
    'X-Appwrite-Project': AppwriteService.projectId,
    'Content-Type': 'application/json',
  };

  Future<OrderModel?> placeOrder({
    required String userId,
    required String userEmail,
    required String phone,
    required List<CartModel> items,
    required double totalAmount,
    required String address,
    String? serviceDataJson,
    String note = '',
  }) async {
    final uri = Uri.parse(
      '${AppwriteService.endpoint}'
      '/databases/${AppwriteConstants.databaseId}'
      '/collections/${AppwriteConstants.ordersCollectionId}'
      '/documents',
    );

    final itemsJson = jsonEncode(
      items.map((e) => {
        'productId':   e.product.id,
        'productName': e.product.name,
        // Urdu naam + unit bhi bhejo taaki order history mein
        // Urdu naam/unit dikhe (OrderItemModel.toMap mein ye
        // fields maujood hain, pehle yahan nahi bheje jate the).
        'productNameUr': e.product.nameUr,
        'unit':          e.product.unit,
        'imageId':     e.product.imageId,
        'price':       e.product.price,
        'quantity':    e.quantity,
      }).toList(),
    );

    final body = jsonEncode({
  'documentId': 'unique()',
  'data': {
    'userId':      userId,
    'userEmail':   userEmail,
    'phone':       phone,
    'totalAmount': totalAmount,
    'status':      'pending',
    'address':     address,
    'note':        note,
    'items':       itemsJson,
  },
  // Sirf order karne wala user — koi aur is order ko dekh ya
  // badal nahi sakta. userId yahan Firebase UID hai (OrderController
  // _user!.uid bhejta hai). "any" wapas mat lao.
  'permissions': [
    'read("user:$userId")',
    'write("user:$userId")',
  ],
});

    final response = await http.post(uri, headers: _headers, body: body);

    print('Place order status: ${response.statusCode}');
    print('Place order body: ${response.body}');

    if (response.statusCode == 201) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return OrderModel.fromMap(json, json['\$id']);
    }
    return null;
  }

/// Sirf is user ke apne orders — Appwrite par hi filter hota hai
/// (userId + orderDesc $createdAt), saare orders download karke
/// phone par filter karne wala tareeqa DELETE kar diya gaya hai.
///
/// Pagination: pehla page limit 20, agle pages ke liye offset =
/// pehle se load hue orders ki tadad (OrderController.loadMoreOrders).
Future<List<OrderModel>> getOrdersByUser(
  String userId, {
  int limit = 20,
  int offset = 0,
}) async {
  // ✅ Correct Appwrite 1.9.x format
  final uri = Uri.parse(
    '${AppwriteService.endpoint}'
    '/databases/${AppwriteConstants.databaseId}'
    '/collections/${AppwriteConstants.ordersCollectionId}'
    '/documents',
  ).replace(queryParameters: {
    'queries[]': [
      jsonEncode({'method': 'equal',    'attribute': 'userId',      'values': [userId]}),
      jsonEncode({'method': 'orderDesc','attribute': '\$createdAt'}),
      jsonEncode({'method': 'limit',    'values': [limit]}),
      jsonEncode({'method': 'offset',   'values': [offset]}),
    ],
  });

  print('📦 Fetching orders for $userId (limit $limit, offset $offset)');

  final response = await http.get(uri, headers: _headers);
  print('Orders status: ${response.statusCode}');

  if (response.statusCode == 200) {
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final docs = body['documents'] as List;
    return docs
        .map((d) => OrderModel.fromMap(d, d['\$id']))
        .toList();
  }

  print('❌ Orders error: ${response.body}');
  return [];
}

// NOTE: _getAllOrdersAndFilter() DELETE kar diya gaya hai.
// Wo method saare orders download karke client-side filter karta
// tha — code mein khud likha tha "security risk — delete".
// Ab getOrdersByUser() hi istemal hota hai, jo Appwrite par hi
// userId se filter karta hai, is liye koi caller purana method
// istemal nahi karta.

// ============================================================
// STOCK — order se pehle fresh check + order ke baad decrement
// ============================================================

/// Appwrite se product ka FRESH stock lao (local cache nahi).
/// Mil na sake (network/server error) to null — caller phir
/// local cached stock se check karega, order roke ga nahi.
Future<int?> fetchProductStock(String productId) async {
  final uri = Uri.parse(
    '${AppwriteService.endpoint}'
    '/databases/${AppwriteConstants.databaseId}'
    '/collections/${AppwriteConstants.productsCollectionId}'
    '/documents/$productId',
  );

  try {
    final response = await http.get(uri, headers: _headers);
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return (json['stock'] as num?)?.toInt();
    }
    print('❌ fetchProductStock $productId: ${response.statusCode}');
  } catch (e) {
    print('❌ fetchProductStock error $productId: $e');
  }
  return null;
}

/// Fresh stock se quantity minus karke Appwrite mein PATCH karo.
/// Kamyabi par naya stock return karta hai, warna null.
///
/// NOTE: Appwrite mein transaction nahi hota — do orders aik hi
/// waqt par aayein to dono ko purana stock dikh sakta hai. Ye
/// best-effort hai; poori tarah safe tareeqa Appwrite Function
/// (server-side) hoga. Service products (cylinder/photocopy) ka
/// stock nahi hota, caller unhein pehle hi skip karta hai.
Future<int?> decrementProductStock(
  String productId,
  int quantity,
) async {
  final current = await fetchProductStock(productId);
  if (current == null) return null;
  if (current < quantity) return null;

  final newStock = current - quantity;

  final uri = Uri.parse(
    '${AppwriteService.endpoint}'
    '/databases/${AppwriteConstants.databaseId}'
    '/collections/${AppwriteConstants.productsCollectionId}'
    '/documents/$productId',
  );

  try {
    final response = await http.patch(
      uri,
      headers: _headers,
      body: jsonEncode({'data': {'stock': newStock}}),
    );
    if (response.statusCode == 200) {
      print('📦 Stock deducted: $productId $current → $newStock');
      return newStock;
    }
    print('❌ decrementProductStock $productId: ${response.statusCode}');
  } catch (e) {
    print('❌ decrementProductStock error $productId: $e');
  }
  return null;
}
}
