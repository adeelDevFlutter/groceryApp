// lib/data/repositories/order_repository.dart
import 'dart:convert';
import 'package:appwrite/appwrite.dart';
// FIX 34: `HttpMethod` SDK ki public `appwrite.dart` se export
// nahi hota — `Client.call` ke liye seedha `src/enums.dart` se
// lo (SDK pinned 24.2.0, pubspec.lock).
import 'package:appwrite/src/enums.dart';
import 'package:flutter/foundation.dart';
import 'package:grocery_app/core/constants/appwrite_constants.dart';
import 'package:grocery_app/core/services/appwrite_service.dart';
import 'package:grocery_app/core/services/notification_service.dart';
import 'package:grocery_app/data/models/cart_model.dart';
import 'package:grocery_app/data/models/order_model.dart';

// ============================================================
// ORDERS — SECURITY NOTES (zaroor padhein, merge se pehle)
// ============================================================
// 1. Har order sirf us user ka hota hai jisne order kiya ho:
//    document permissions `read("user:<Appwrite user ID>")` /
//    `write("user:<Appwrite user ID>")` lagti hain. `read("any")` /
//    `write("any")` wapas MAT lao — us se koi bhi shakhs kisi ka
//    bhi order dekh / badal sakta tha.
// 2. `userId` yahan Appwrite user ID hai (AppwriteAuthService.
//    currentUserId), Firebase UID NAHI. Appwrite `user:`
//    permission sirf apni user ID se match karta hai, is liye
//    Firebase UID bhejne par order 401 par fail hota tha.
// 3. Is file ki calls Appwrite SDK ke `Databases` client se jati
//    hain, raw HTTP se NAHI — SDK current session ka header khud
//    bhejta hai. Raw HTTP mein sirf X-Appwrite-Project header
//    jata tha, koi session nahi, is liye Appwrite request ko
//    unauthenticated guest samajh kar user: permission par 401
//    deta tha ("Permissions must be one of: (any, guests)").
// 4. Ye permissions tabhi asal mein enforce hongi jab Appwrite
//    console mein `orders` collection par **Document Security ON**
//    ho. ORDER: pehle ye code merge + naya build, PHIR console
//    mein Document Security ON karna — pehle ON kiya to purana
//    build (bina session ke) fail hoga.
// 5. ADMIN: orders dekhne ke liye admin ko app ka "any" istemal
//    nahi karna — Appwrite console se ya API key wale server call
//    se orders parhe jayenge. Console mein `orders` collection ki
//    permissions mein admin role / API key ko read dena hoga.
// 6. GUEST: guest checkout pehle se band hai — OrderController.
//    placeOrder() mein Firebase user null ho to order nahi banta
//    aur "Login Required" dikhaya jata hai. Is liye guest ke liye
//    koi "any" permission nahi chahiye.
// 7. PURANE ORDERS: jo orders pehle `read("any")` / `write("any")`
//    se bane the, unki permissions khud-ba-khud theek NAHI hongi.
//    Wo purane orders sab ko nazar aate rahenge jab tak admin
//    console se unki permissions na badle ya wo delete na hon.
// 8. Appwrite mein transaction nahi hota — stock decrement
//    best-effort hai (decrementProductStock dekhein).
// 9. FIX 34 — SDK `Document` MODEL TOOTA HUA HAI (asal wajah,
//    history blank ki): appwrite Dart SDK 24.2.0 ka
//    `Document.fromMap` attributes SIRF nested `map["data"]` se
//    parhta hai (`data: Map.from(map["data"] ?? {})`), lekin
//    Appwrite server (2.7.2) documents FLAT deta hai —
//    `{"userId":...,"totalAmount":...,"items":"[...]", "\$id":...}`
//    (live REST se verify kiya, `X-Appwrite-Response-Format:
//    1.9.5` header ke saath bhi flat hi aata hai, nested `data`
//    key hoti hi nahi). Nateeja: `doc.data` HAMESHA `{}` hota
//    hai — `OrderModel.fromMap` ko userId/totalAmount/items
//    kabhi milte hi nahi (items=0, total=0.0, userId=''), sirf
//    order number/date dikhte hain (wo `doc.$id` / `doc.$createdAt`
//    se aate hain, `data` se nahi). Yehi wajah hai ke Fix 17
//    (raw HTTP -> SDK) ke baad se history blank hai — products
//    theek hain kyunke ProductRepository ab bhi raw HTTP + flat
//    map se parhta hai. Isi bug se `fetchProductStock` hamesha
//    null deta tha (fresh stock check bekaar) aur stock decrement
//    kabhi nahi hota tha ("Stock deduct failed" logs).
//    FIX: SDK ka `Databases` service istemal NA karo — wahi
//    session/cookies wala `AppwriteService.client.call` istemal
//    karo aur RAW flat JSON (`res.data`) ko seedha
//    `OrderModel.fromMap` ko do (ProductRepository wala tareeqa).
//    `databases.*` par WAPAS MAT JAO jab tak SDK ka `Document`
//    model flat documents theek se na parhne lage.
// ============================================================

class OrderRepository {
  Future<OrderModel?> placeOrder({
    required String userId,
    required String userEmail,
    required String phone,
    required List<CartModel> items,
    required double totalAmount,
    required String address,
    String? serviceDataJson,
    String note = '',
    // DELIVERY SLOT (muse branch): stored value 'ASAP' ya
    // 'YYYY-MM-DD|HH:MM-HH:MM'. Khali ho to ASAP.
    String deliverySlot = '',
  }) async {
    // NOTE: `serviceDataJson` pehle bhi bheja jata tha lekin data
    // mein shamil NAHI hota tha (purana raw-HTTP code bhi isay
    // ignore karta tha) — is liye yahan bhi waisa hi rakha hai,
    // taaki `service_data` attribute ke honay ka andaza lagaye
    // baghair koi order 400 par fail na ho. Alag fix mein pehle
    // attribute check karke phir shamil karna chahiye.
    // DISCOUNT (muse branch): order item ki `price` hamesha
    // DISCOUNTED (effective) unit price hoti hai — taaki baad
    // mein discount badalne se purana order na badle. Asal price
    // `originalPrice` mein SIRF tab save hoti hai jab discount
    // laga ho (warna purana items format waisa hi rehta hai).
    // Cart total bhi CartModel.totalPrice (discounted) se banta
    // hai, is liye totalAmount se match karta hai.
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
        'price':       e.product.discountedPrice,
        if (e.product.hasDiscount)
          'originalPrice': e.product.price,
        'quantity':    e.quantity,
      }).toList(),
    );

    // DELIVERY SLOT + TRACKING (muse branch): slot + pehla
    // statusHistory event ("placed") order ke saath save hota
    // hai. Format EXACT yehi — admin panel status update par
    // aise hi event append karta hai:
    //   [{"status":"placed","at":"<ISO8601 UTC>"}]
    final slotValue = deliverySlot.trim().isEmpty
        ? 'ASAP'
        : deliverySlot.trim();
    final statusHistoryJson = jsonEncode([
      {
        'status': 'placed',
        'at': DateTime.now().toUtc().toIso8601String(),
      },
    ]);

    Future<Map<String, dynamic>?> createWithData(
      Map<String, dynamic> data,
    ) async {
      final res = await AppwriteService.client.call(
        HttpMethod.post,
        path:
            '/databases/${AppwriteConstants.databaseId}/collections/${AppwriteConstants.ordersCollectionId}/documents',
        params: {
          'documentId': ID.unique(),
          'data': data,
          // Sirf order karne wala user — koi aur is order ko dekh
          // ya badal nahi sakta. userId yahan Appwrite user ID
          // hai (OrderController AppwriteAuthService se lata hai).
          // "any" wapas mat lao.
          'permissions': [
            Permission.read(Role.user(userId)),
            Permission.write(Role.user(userId)),
          ],
        },
        headers: {'content-type': 'application/json'},
      );
      return Map<String, dynamic>.from(res.data as Map);
    }

    try {
      // FIX 34: `AppwriteService.databases.createDocument` ka
      // `doc.data` hamesha `{}` hota hai (SDK `Document.fromMap`
      // sirf nested `map["data"]` parhta hai, server flat deta
      // hai) — is liye `Client.call` se raw flat JSON lo.
      // Transport wahi SDK ka hai (session/cookies khud handle
      // hote hain), sirf response parsing raw hai.
      final baseData = <String, dynamic>{
        'userId': userId,
        'userEmail': userEmail,
        'phone': phone,
        'totalAmount': totalAmount,
        'status': 'pending',
        'address': address,
        'note': note,
        'items': itemsJson,
      };

      Map<String, dynamic>? created;

      // Pehle slot + history ke saath try karo. Attribute
      // Appwrite mein abhi bana hi nahi (Aadi console step
      // baqi hai) to server 400 deta hai — tab slot/history
      // ke baghair dobara try karo, taaki order SLOT KI WAJAH
      // SE KABHI NA RUKE. 400 kisi aur wajah se ho to dobara
      // bhi 400 aayega aur order null hoga (pehle jaisa).
      // FCM token order ke saath — Function isi par customer
      // ko notification bhejti hai. Attribute console mein na
      // bana ho to 400 par neeche wala retry token ke baghair
      // order kar dega, order kabhi nahi rukega.
      final fcmToken = await NotificationService.currentToken();
      try {
        created = await createWithData({
          ...baseData,
          'deliverySlot': slotValue,
          'statusHistory': statusHistoryJson,
          if (fcmToken != null && fcmToken.isNotEmpty)
            'fcmToken': fcmToken,
        });
      } on AppwriteException catch (e) {
        if (e.code != 400) rethrow;
        debugPrint(
          '⚠️ Place order with slot failed (400) — retrying '
          'without deliverySlot/statusHistory (attributes '
          'shayad console mein bane nahi): ${e.message}',
        );
        created = await createWithData(baseData);
      }

      print('Place order status: 201');
      if (created == null) return null;
      return OrderModel.fromMap(
        created,
        created['\$id']?.toString() ?? '',
      );
    } on AppwriteException catch (e) {
      print('Place order status: ${e.code}');
      print('Place order body: ${e.message}');
      return null;
    }
  }

/// USER CANCEL (muse branch, Dec 2026) — ADMIN CONTRACT:
/// user apna PENDING order cancel kar sakta hai (confirmed ke
/// baad nahi — order_note dekhein). Status 'cancelled' + 
/// statusHistory mein 'cancelled' event APPEND hota hai (EXACT
/// format, admin jaisa):
///   [{"status":"placed","at":"..."}, {"status":"cancelled","at":"..."}]
/// Purani history mehfooz rehti hai (raw strings — 'placed'
/// 'placed' hi rehta hai), same status dobara ho to duplicate
/// nahi. Attribute na ho (400) to SIRF status update karo —
/// cancel kabhi attribute ki wajah se nahi rukta.
Future<bool> cancelOrder(OrderModel order) async {
  // Purani history raw JSON se lo (strings waisi ki waisi).
  final List<dynamic> history = [];
  final rawHistory = order.statusHistoryJson;
  if (rawHistory != null && rawHistory.trim().isNotEmpty) {
    try {
      final decoded = jsonDecode(rawHistory);
      if (decoded is List) history.addAll(decoded);
    } catch (_) {
      // Ghalat JSON — nayi history sirf cancelled se shuru.
    }
  }
  final alreadyCancelled = history.any(
    (e) =>
        e is Map &&
        e['status']?.toString().toLowerCase() == 'cancelled',
  );
  if (!alreadyCancelled) {
    history.add({
      'status': 'cancelled',
      'at': DateTime.now().toUtc().toIso8601String(),
    });
  }
  final historyJson = jsonEncode(history);

  Future<bool> updateWith(Map<String, dynamic> data) async {
    await AppwriteService.client.call(
      HttpMethod.patch,
      path:
          '/databases/${AppwriteConstants.databaseId}/collections/${AppwriteConstants.ordersCollectionId}/documents/${order.id}',
      params: {'data': data},
      headers: {'content-type': 'application/json'},
    );
    return true;
  }

  try {
    try {
      return await updateWith({
        'status': 'cancelled',
        'statusHistory': historyJson,
      });
    } on AppwriteException catch (e) {
      if (e.code != 400) rethrow;
      debugPrint(
        '⚠️ Cancel with statusHistory failed (400) — retrying '
        'status only (attribute shayad console mein bana nahi)',
      );
      return await updateWith({'status': 'cancelled'});
    }
  } on AppwriteException catch (e) {
    print('❌ Cancel order ${e.code}: ${e.message}');
    return false;
  } catch (e) {
    print('❌ Cancel order error: $e');
    return false;
  }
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
  print('📦 Fetching orders for $userId (limit $limit, offset $offset)');

  try {
    // FIX 34: `databases.listDocuments` ka `Document.data`
    // hamesha `{}` hota hai (SDK bug — header note 9 dekhein).
    // `Client.call` se raw flat JSON lo — transport wahi SDK ka
    // hai (session/cookies), sirf parsing raw hai.
    final res = await AppwriteService.client.call(
      HttpMethod.get,
      path:
          '/databases/${AppwriteConstants.databaseId}/collections/${AppwriteConstants.ordersCollectionId}/documents',
      params: {
        'queries': [
          Query.equal('userId', [userId]),
          Query.orderDesc('\$createdAt'),
          Query.limit(limit),
          Query.offset(offset),
        ],
      },
    );

    final body = Map<String, dynamic>.from(res.data as Map);
    final docs = (body['documents'] as List? ?? [])
        .whereType<Map>()
        .map((d) => Map<String, dynamic>.from(d))
        .toList();

    // Flat JSON mein `$createdAt` pehle se maujood hai — alag se
    // merge karne ki zaroorat nahi (SDK `Document` mein wo alag
    // field tha, is liye pehle merge karna parta tha).
    final orders = docs
        .map((d) => OrderModel.fromMap(
              d,
              d['\$id']?.toString() ?? '',
            ))
        .toList();

    // FIX 24: agar koi order parse hone ke baad bhi 0 items /
    // Rs 0 dikhe to log mein likho — aage se wajah foran pata
    // chalegi (pehle chup-chaap khaali dikhta tha).
    for (final o in orders) {
      if (o.items.isEmpty || o.totalAmount <= 0) {
        print(
          '⚠️ Order ${o.id} parsed empty: '
          'items=${o.items.length}, total=${o.totalAmount}, '
          'userId=${o.userId}',
        );
      }
    }

    return orders;
  } on AppwriteException catch (e) {
    print('❌ Orders error: ${e.code} ${e.message}');
    return [];
  }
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
  try {
    // FIX 34: `databases.getDocument` ka `doc.data` hamesha `{}`
    // hota hai (SDK bug — header note 9) — is liye `stock` hamesha
    // null milta tha aur fresh stock check bekaar tha. Raw flat
    // JSON se parho.
    final res = await AppwriteService.client.call(
      HttpMethod.get,
      path:
          '/databases/${AppwriteConstants.databaseId}/collections/${AppwriteConstants.productsCollectionId}/documents/$productId',
    );
    final body = Map<String, dynamic>.from(res.data as Map);
    return (body['stock'] as num?)?.toInt();
  } on AppwriteException catch (e) {
    print('❌ fetchProductStock $productId: ${e.code} ${e.message}');
  } catch (e) {
    print('❌ fetchProductStock error $productId: $e');
  }
  return null;
}

/// Fresh stock se quantity minus karke Appwrite mein update karo.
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

  try {
    // FIX 34: raw flat JSON se parho (`doc.data` hamesha `{}` —
    // header note 9). Isi bug se pehle `stock` hamesha null milta
    // tha aur decrement kabhi nahi hota tha.
    final res = await AppwriteService.client.call(
      HttpMethod.patch,
      path:
          '/databases/${AppwriteConstants.databaseId}/collections/${AppwriteConstants.productsCollectionId}/documents/$productId',
      params: {
        'data': {'stock': newStock},
      },
      headers: {'content-type': 'application/json'},
    );
    final body = Map<String, dynamic>.from(res.data as Map);
    print('📦 Stock deducted: $productId $current → $newStock');
    return (body['stock'] as num?)?.toInt() ?? newStock;
  } on AppwriteException catch (e) {
    print(
      '❌ decrementProductStock $productId: ${e.code} ${e.message}',
    );
  } catch (e) {
    print('❌ decrementProductStock error $productId: $e');
  }
  return null;
}
}
