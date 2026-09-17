// lib/data/repositories/order_repository.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:grocery_app/core/constants/appwrite_constants.dart';
import 'package:grocery_app/core/services/appwrite_service.dart';
import 'package:grocery_app/data/models/cart_model.dart';
import 'package:grocery_app/data/models/order_model.dart';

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
  'permissions': [
    'read("any")',   // ✅ valid
    'write("any")',  // ✅ valid — covers create + update + delete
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

// Future<List<OrderModel>> getOrdersByUser(String userId) async {
//   // Try Appwrite 1.9.5 JSON array format
//   final baseUrl =
//     '${AppwriteService.endpoint}'
//     '/databases/${AppwriteConstants.databaseId}'
//     '/collections/${AppwriteConstants.ordersCollectionId}'
//     '/documents';

// final uri = Uri.parse(baseUrl).replace(
//   queryParameters: {
//     'queries[]': 'equal("userId","$userId")',
//   },
// );

// print(uri.toString());

// final request = http.Request('GET', uri);
// request.headers.addAll(_headers);


//   final streamedResponse = await request.send();
//   final response = await http.Response.fromStream(streamedResponse);

//   print('Get orders ${response.statusCode}: ${response.body}');

//   if (response.statusCode == 200) {
//     final json = jsonDecode(response.body) as Map<String, dynamic>;
//     final docs = json['documents'] as List<dynamic>;
//     final orders = docs
//         .map((d) => OrderModel.fromMap(
//               d as Map<String, dynamic>,
//               d['\$id'] as String,
//             ))
//         .toList();
//     orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
//     return orders;
//   }

//   // If still failing, fall back to fetching all and filtering client-side
//   print('Query failed, falling back to client-side filter');
//   return await _getAllOrdersAndFilter(userId);
// }


Future<List<OrderModel>> getOrdersByUser(String userId) async {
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
      jsonEncode({'method': 'limit',    'values': [50]}),
    ],
  });

  print('📦 Fetching orders for $userId');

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

// DELETE _getAllOrdersAndFilter entirely — security risk

// Fallback — fetch all orders and filter by userId in Dart
Future<List<OrderModel>> _getAllOrdersAndFilter(String userId) async {
  final rawUrl =
      '${AppwriteService.endpoint}'
      '/databases/${AppwriteConstants.databaseId}'
      '/collections/${AppwriteConstants.ordersCollectionId}'
      '/documents';

  final request = http.Request('GET', Uri.parse(Uri.encodeFull(rawUrl)));
  request.headers.addAll(_headers);

  final streamedResponse = await request.send();
  final response = await http.Response.fromStream(streamedResponse);

  print('Fallback orders ${response.statusCode}');

  if (response.statusCode == 200) {
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final docs = json['documents'] as List<dynamic>;

    final orders = docs
        .where((d) => (d as Map<String, dynamic>)['userId'] == userId)
        .map((d) => OrderModel.fromMap(
              d as Map<String, dynamic>,
              d['\$id'] as String,
            ))
        .toList();

    orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    print('Fallback found ${orders.length} orders for $userId');
    return orders;
  }
  return [];
}
}