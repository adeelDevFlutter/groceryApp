// // lib/core/services/voice_agent_service.dart
// import 'package:flutter_tts/flutter_tts.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/controllers/cart_controller.dart';
// import 'package:grocery_app/controllers/order_controller.dart';
// import 'package:grocery_app/controllers/product_controller.dart';
// import 'package:grocery_app/data/models/product_model.dart';

// enum AgentState {
//   idle,
//   collectingAddress,
//   collectingWhatsapp,
//   confirmingOrder,
// }

// class VoiceAgentService extends GetxService {
//   final FlutterTts _tts = FlutterTts();

//   final Rx<AgentState> state = AgentState.idle.obs;
//   final RxBool isSpeaking = false.obs;
//   final RxString agentMessage = ''.obs;
//   final RxString pendingAddress = ''.obs;
//   final RxString pendingWhatsapp = ''.obs;

//   String _pendingAddress = '';
//   String _pendingWhatsapp = '';

//   // ── URDU + ENGLISH ALIASES ────────────────────────────
//   static const Map<String, List<String>> _aliases = {
//     'chicken': ['chicken', 'murgi', 'murghi', 'چکن', 'مرغی', 'chiken'],
//     'mango': ['mango', 'aam', 'aaam', 'آم', 'mangu, aamb, '],
//     'apple': ['apple', 'seb', 'saib', 'سیب', 'appl'],
//     'banana': ['banana', 'kela', 'kaila', 'کیلا', 'banan, kelaa, kele, '],
//     'potato': ['potato', 'aloo', 'alu', 'آلو', 'patato'],
//     'tomato': ['tomato', 'tamatar', 'timatar', 'ٹماٹر', 'tamater'],
//     'onion': ['onion', 'pyaz', 'piaz', 'پیاز', 'onyen'],
//     'milk': ['milk', 'doodh', 'dudh', 'دودھ'],
//     'egg': ['egg', 'anda', 'anday', 'انڈے', 'eggs', 'ande'],
//     'rice': ['rice', 'chawal', 'chaval', 'چاول'],
//     'flour': ['flour', 'atta', 'aata', 'آٹا'],
//     'oil': ['oil', 'tel', 'تیل'],
//     'sugar': ['sugar', 'cheeni', 'chini', 'چینی'],
//     'salt': ['salt', 'namak', 'نمک'],
//     'ladyfinger': ['ladyfinger', 'bhindi', 'بھنڈی', 'lady finger'],
//     'carrot': ['carrot', 'gajar', 'گاجر'],
//     'spinach': ['spinach', 'palak', 'پالک'],
//     'garlic': ['garlic', 'lehsan', 'لہسن'],
//     'ginger': ['ginger', 'adrak', 'ادرک'],
//     'beef': ['beef', 'گائے', 'bakra beef'],
//     'mutton': ['mutton', 'bakra', 'بکرا', 'gosht', 'گوشت'],
//     'fish': ['fish', 'machli', 'مچھلی'],
//     'bread': ['bread', 'double roti', 'ڈبل روٹی'],
//     'butter': ['butter', 'makhan', 'مکھن'],
//     'yogurt': ['yogurt', 'dahi', 'دہی', 'curd'],
//     'lemon': ['lemon', 'nimbu', 'لیموں'],
//     'cucumber': ['cucumber', 'kheera', 'کھیرا'],
//     'cabbage': ['cabbage', 'bandgobhi', 'بند گوبھی'],
//     'peas': ['peas', 'matar', 'مٹر'],
//     'corn': ['corn', 'makkai', 'مکئی'],
//     'watermelon': ['watermelon', 'tarbooz', 'تربوز'],
//     'orange': ['orange', 'narangi', 'نارنگی', 'santra'],
//     'grape': ['grape', 'angoor', 'انگور'],
//     'pomegranate': ['pomegranate', 'anar', 'انار'],
//     'guava': ['guava', 'amrood', 'امرود'],
//     'papaya': ['papaya', 'papita', 'پپیتا'],
//     'pampers': ['pampers', 'پیمپرز, pamper, '],
//     'Ladyfinger': ['ladyfinger', 'bhindi', 'بھنڈی', 'lady finger'],
//     'careBabyDiapers': ['care baby diapers', 'care baby diaper', 'care baby', 'care diaper', 'care diapers', 'care baby diaper pack', 'care baby diaper pack', 'care baby diaper packs', 'care baby diaper packs', 'care baby diaper pack', 'care baby diaper packs', 'care baby diaper pack', 'care baby diaper packs'],
//     'molfix': ['molfix', 'مولفکس', 'molfix diaper', 'molfix diapers', 'molfix diaper pack', 'molfix diaper packs', 'molfix diaper pack', 'molfix diaper packs', 'molfix diaper pack', 'molfix diaper packs'],
//     'apricot': ['apricot', 'zardalu', 'زردالو, khubani, khumani'],
//     'meat': ['meat', 'gosht', 'گوشت'],
//   };


//   // ── NUMBER WORDS ──────────────────────────────────────
//   static const Map<String, int> _numWords = {
//     'one': 1,
//     'ek': 1,
//     'aik': 1,
//     'aek': 1,
//     'ایک': 1,
//     'two': 2,
//     'do': 2,
//     'dou': 2,
//     'دو': 2,
//     'three': 3,
//     'teen': 3,
//     'tin': 3,
//     'تین': 3,
//     'four': 4,
//     'char': 4,
//     'chaar': 4,
//     'چار': 4,
//     'five': 5,
//     'paanch': 5,
//     'panch': 5,
//     'پانچ': 5,
//     'six': 6,
//     'chhe': 6,
//     'chay': 6,
//     'چھ': 6,
//     'seven': 7,
//     'saat': 7,
//     'sat': 7,
//     'سات': 7,
//     'eight': 8,
//     'aath': 8,
//     'ath': 8,
//     'آٹھ': 8,
//     'nine': 9,
//     'nau': 9,
//     'نو': 9,
//     'ten': 10,
//     'das': 10,
//     'دس': 10,
//     'half': 1,
//     'adha': 1,
//     'آدھا': 1,
//   };

//   // ── UNIT MAP ──────────────────────────────────────────
//   static const Map<String, String> _unitMap = {
//     'kg': 'kg',
//     'kilo': 'kg',
//     'kilogram': 'kg',
//     'kgs': 'kg',
//     'killo': 'kg',
//     'gram': 'g',
//     'grams': 'g',
//     'gr': 'g',
//     'litre': 'l',
//     'liter': 'l',
//     'ltr': 'l',
//     'dozen': 'dozen',
//     'darjan': 'dozen',
//     'درجن': 'dozen',
//     'piece': 'pcs',
//     'pieces': 'pcs',
//     'pcs': 'pcs',
//     'packet': 'pkt',
//     'pack': 'pkt',
//     'half': 'half',
//     'adha': 'half',
//   };

//   // ── CONFIRM / CANCEL / REMOVE ─────────────────────────
//   static const List<String> _confirmWords = [
//     'yes',
//     'ok',
//     'okay',
//     'confirm',
//     'proceed',
//     'haan',
//     'ha',
//     'theek hai',
//     'theek',
//     'bilkul',
//     'correct',
//     'sahi',
//     'done',
//     'order kar do',
//     'order karo',
//     'place',
//     'ho jay',
//     'bhej do',
//     'kar do',
//     'finalize',
//     'complete',
//     'confirm karo',
//     'confirm kar do',
//   ];

//   static const List<String> _cancelWords = [
//     'cancel',
//     'no',
//     'nahi',
//     'band karo',
//     'stop',
//     'rokh do',
//     'mat karo',
//     'nah',
//     'nahin',
//     'exit',
//     'close',
//     'chodo',
//     'cancel karo',
//     'cancel kar do',
//     'mansookh',
//     'منسوخ',
//   ];

//   static const List<String> _removeWords = [
//     'remove',
//     'hatao',
//     'nikalo',
//     'nahi chahiye',
//     'wapas karo',
//     'hata do',
//     'delete',
//     'remove karo',
//   ];

//   static const List<String> _increaseWords = [
//     'increase',
//     'zyada',
//     'badao',
//     'add more',
//     'aur',
//     'ek aur',
//     'more',
//     'badha do',
//     'increase karo',
//   ];

//   static const List<String> _decreaseWords = [
//     'decrease',
//     'kam karo',
//     'reduce',
//     'kam',
//     'minus',
//     'ek kam',
//     'less',
//     'ghata do',
//     'decrease karo',
//   ];

//   static const List<String> _clearWords = [
//     'clear cart',
//     'sab hatao',
//     'empty cart',
//     'cart khali karo',
//     'sab kuch hatao',
//     'sari cart khali karo',
//   ];

//   @override
//   Future<void> onInit() async {
//     super.onInit();
//     await _initTts();
//   }

//   Future<void> _initTts() async {
//     try {
//       await _tts.setLanguage('ur-PK');
//       await _tts.setSpeechRate(0.45);
//       await _tts.setVolume(1.0);
//       await _tts.setPitch(1.0);
//       _tts.setStartHandler(() => isSpeaking.value = true);
//       _tts.setCompletionHandler(() {
//         isSpeaking.value = false;
//       });
//       _tts.setErrorHandler((_) => isSpeaking.value = false);
//     } catch (e) {
//       print('TTS initialization error: $e');
//     }
//   }

//   Future<void> speak(String text) async {
//     agentMessage.value = text;
//     isSpeaking.value = true;
//     try {
//       await _tts.stop();
//       await _tts.speak(text);
//     } catch (e) {
//       print('Speak error: $e');
//       isSpeaking.value = false;
//     }
//   }

//   Future<void> stopSpeaking() async {
//     try {
//       await _tts.stop();
//       isSpeaking.value = false;
//     } catch (e) {
//       print('Stop speaking error: $e');
//     }
//   }

//   Future<void> greet() async {
//     await speak (
//       'السلام علیکم! 👋\n'
//       'میں آپ کا آرڈر لینے کے لیے حاضر ہوں۔\n\n'
//       'مائیک کا بٹن دبائیں اور بولیں:\n'
//        '"مثلاً چکن ایک کلو، آم دو کلو"\n\n'
     
//     );
    
    
//     // (
//     //   'السلام علیکم! '
//     //   'آپ بولیں، مثلاً چکن ایک کلو آم دو کلو۔ '
//     //   'میں آپ کا آرڈر لے لوں گا',
//     // );
//   }

//   // ════════════════════════════════════════════════════
//   // MAIN PROCESS — called for every voice input
//   // ════════════════════════════════════════════════════
//   Future<AgentResponse> processInput(String input) async {
//     final raw = input.trim();
//     final lower = raw.toLowerCase();

//     print('🎤 Input: "$raw" | state: ${state.value}');

//     // ── STATE: collecting address ──────────────────────
//     if (state.value == AgentState.collectingAddress) {
//       // Try to extract address
//       final address = _extractAddress(raw);
//       if (address.isNotEmpty && address.length > 3) {
//         _pendingAddress = address;
//         pendingAddress.value = address;
//         state.value = AgentState.collectingWhatsapp;
//         return _res(AgentAction.addressCollected,
//             'شکریہ۔ پتہ محفوظ ہو گیا۔ اب اپنا واٹس ایپ نمبر بتائیں');
//       } else {
//         return _res(AgentAction.askAgain,
//             'براہ کرم مکمل پتہ بتائیں۔ جیسے: "ہاؤس نمبر ۱۲، اسٹریٹ ۵، گلی، شہر"');
//       }
//     }

//     // ── STATE: collecting whatsapp ─────────────────────
//     if (state.value == AgentState.collectingWhatsapp) {
//       final num = _extractPhone(raw);
//       if (num.length >= 10) {
//         _pendingWhatsapp = num;
//         pendingWhatsapp.value = num;
//         state.value = AgentState.confirmingOrder;
//         final summary = _cartSummary();
//         return _res(AgentAction.whatsappCollected,
//             'نمبر محفوظ ہو گیا۔ $summary آرڈر کنفرم کریں؟ ہاں یا نہیں بولیں');
//       } else {
//         return _res(AgentAction.askAgain,
//             'براہ کرم صحیح واٹس ایپ نمبر بتائیں۔ ۱۰ یا ۱۱ ہندسے');
//       }
//     }

//     // ── STATE: confirming order ────────────────────────
//     if (state.value == AgentState.confirmingOrder) {
//       if (_any(lower, _confirmWords)) {
//         return _res(AgentAction.placeOrder, 'آرڈر دیا جا رہا ہے');
//       }
//       if (_any(lower, _cancelWords)) {
//         state.value = AgentState.idle;
//         return _res(AgentAction.cancelled, 'آرڈر منسوخ کر دیا');
//       }
//       // If they say something else, ask for confirmation again
//       return _res(AgentAction.askAgain,
//           'کیا آپ آرڈر کنفرم کرتے ہیں؟ ہاں یا نہیں بولیں');
//     }

//     // ── CANCEL / CLOSE ─────────────────────────────────
//     if (_any(lower, _cancelWords) && !_any(lower, _removeWords)) {
//       state.value = AgentState.idle;
//       return _res(AgentAction.cancelled, 'ٹھیک ہے۔ خدا حافظ');
//     }

//     // ── CLEAR CART ─────────────────────────────────────
//     if (_any(lower, _clearWords)) {
//       _cartCtrl.clearCart();
//       return _res(AgentAction.clearCart, 'کارٹ خالی کر دی گئی');
//     }

//     // ── SHOW CART ──────────────────────────────────────
//     if (_any(lower, ['cart dikhao', 'kya hai', 'list batao',
//         'kya kya hai', 'show cart', 'meri cart', 'cart me kya hai'])) {
//       final s = _cartSummary();
//       return _res(AgentAction.showCart,
//           s.isEmpty ? 'کارٹ ابھی خالی ہے' : 'آپ کی کارٹ: $s');
//     }

//     // ── INCREASE QUANTITY ──────────────────────────────
//     if (_any(lower, _increaseWords)) {
//       final p = _findProductInCart(lower);
//       if (p != null) {
//         _cartCtrl.increaseQuantity(p.id);
//         final item = _cartCtrl.cartItems
//             .firstWhere((i) => i.product.id == p.id);
//         return _res(AgentAction.quantityChanged,
//             '${p.name} کی تعداد ${item.quantity} ہو گئی');
//       }
//     }

//     // ── DECREASE QUANTITY ──────────────────────────────
//     if (_any(lower, _decreaseWords)) {
//       final p = _findProductInCart(lower);
//       if (p != null) {
//         _cartCtrl.decreaseQuantity(p.id);
//         return _res(AgentAction.quantityChanged,
//             '${p.name} کی تعداد کم کر دی گئی');
//       }
//     }

//     // ── REMOVE ITEM ────────────────────────────────────
//     if (_any(lower, _removeWords)) {
//       final p = _findProductInCart(lower);
//       if (p != null) {
//         _cartCtrl.removeItem(p.id);
//         return _res(AgentAction.itemRemoved,
//             '${p.name} کارٹ سے نکال دیا');
//       }
//       return _res(AgentAction.unknown,
//           'کون سی چیز نکالنی ہے؟ نام بتائیں');
//     }

//     // ── PROCEED TO ORDER ───────────────────────────────
//     if (_any(lower, [
//       'order karna',
//       'order kar',
//       'checkout',
//       'proceed',
//       'address batao',
//       'pata',
//       'delivery karo',
//       'order dena',
//       'order place karo',
//       'order place kar do',
//     ])) {
//       if (_cartCtrl.cartItems.isEmpty) {
//         return _res(AgentAction.cartEmpty,
//             'کارٹ خالی ہے۔ پہلے کچھ چیزیں شامل کریں');
//       }
//       state.value = AgentState.collectingAddress;
//       _pendingAddress = '';
//       _pendingWhatsapp = '';
//       pendingAddress.value = '';
//       pendingWhatsapp.value = '';
//       return _res(AgentAction.askAddress,
//           'براہ کرم اپنا گھر کا مکمل پتہ بتائیں');
//     }

//     // ── PARSE & ADD PRODUCTS ───────────────────────────
//     final parsed = _parseProducts(raw);
//     print('📦 Parsed: ${parsed.map((i) => "${i.name}×${i.qty} ${i.unit}").toList()}');

//     if (parsed.isNotEmpty) {
//       final added = <String>[];
//       final notFound = <String>[];
//       final noStock = <String>[];

//       for (final item in parsed) {
//         final product = _findProduct(item.name);
//         print('🔍 "${item.name}" → ${product?.name ?? "NOT FOUND"}');

//         if (product == null) {
//           notFound.add(item.name);
//         } else if (product.stock <= 0) {
//           noStock.add(product.name);
//         } else {
//           _cartCtrl.addToCart(
//             product: product,
//             quantity: item.qty,
//           );
//           added.add('${product.name} ${item.qty} ${item.unit}');
//         }
//       }

//       final buf = StringBuffer();
//       if (added.isNotEmpty) {
//         buf.write('${added.join("، ")} کارٹ میں شامل کر دیا۔ ');
//       }
//       if (noStock.isNotEmpty) {
//         buf.write('${noStock.join("، ")} اسٹاک میں نہیں۔ ');
//       }
//       if (notFound.isNotEmpty) {
//         buf.write('${notFound.join("، ")} ہمارے پاس نہیں۔ ');
//       }
//       if (added.isNotEmpty) {
//         buf.write('اور کچھ چاہیے؟');
//       } else {
//         buf.write('براہ کرم دوبارہ کوشش کریں');
//       }

//       return AgentResponse(
//         action: AgentAction.itemsAdded,
//         message: buf.toString(),
//         addedItems: added,
//         notFound: [...notFound, ...noStock],
//         speak: true,
//       );
//     }

//     return _res(AgentAction.unknown,
//         'سمجھ نہیں آیا۔ مثلاً "چکن ایک کلو" یا "chicken 1 kg" بولیں');
//   }

//   // ════════════════════════════════════════════════════
//   // PLACE ORDER — calls existing OrderController directly
//   // ════════════════════════════════════════════════════
//   Future<bool> placeOrder() async {
//     final cart = _cartCtrl.cartItems;
//     if (cart.isEmpty || _pendingAddress.isEmpty ||
//         _pendingWhatsapp.isEmpty) {
//       print('❌ Order validation failed: cart=${cart.length}, address=${_pendingAddress.isEmpty}, whatsapp=${_pendingWhatsapp.isEmpty}');
//       return false;
//     }

//     try {
//       print('📦 Placing order: ${cart.length} items, address: $_pendingAddress, whatsapp: $_pendingWhatsapp');
      
//       final success = await _orderCtrl.placeOrder(
//         items: cart,
//         totalAmount: _cartCtrl.totalAmount + 50,
//         address: _pendingAddress,
//         whatsapp: _pendingWhatsapp,
//       );

//       if (success == true) {
//         _cartCtrl.clearCart();
//         state.value = AgentState.idle;
//         _pendingAddress = '';
//         _pendingWhatsapp = '';
//         pendingAddress.value = '';
//         pendingWhatsapp.value = '';
//         print('✅ Order placed successfully');
//         return true;
//       } else {
//         print('❌ Order placement failed');
//         return false;
//       }
//     } catch (e) {
//       print('❌ placeOrder error: $e');
//       return false;
//     }
//   }

//   // ── EXTRACT ADDRESS FROM SPEECH ──────────────────────
//   String _extractAddress(String input) {
//     // Remove common keywords and clean
//     String cleaned = input;
    
//     // Remove common order-related words
//     final removeWords = [
//       'my address', 'address hai', 'address', 'pata', 'pata hai',
//       'mera pata', 'ghar ka pata', 'delivery address', 'please',
//       'plz', 'thank you', 'thanks', 'ok', 'okay'
//     ];
    
//     for (final word in removeWords) {
//       cleaned = cleaned.replaceAll(RegExp(word, caseSensitive: false), '');
//     }
    
//     // Try to extract address pattern (house number, street, area, city)
//     // If the input is less than 3 characters, it's probably not a full address
//     if (cleaned.trim().length < 3) {
//       // If input is short, try to use it anyway (user might just say a simple address)
//       return input.trim();
//     }
    
//     return cleaned.trim();
//   }

//   // ════════════════════════════════════════════════════
//   // PARSE PRODUCTS FROM SPEECH
//   // ════════════════════════════════════════════════════
//   List<_Item> _parseProducts(String input) {
//     final lower = input.toLowerCase();
//     final results = <_Item>[];

//     // Split by separators
//     final segments = lower
//         .split(RegExp(r',|،| aur | and | or |پھر| phir | aur '))
//         .map((s) => s.trim())
//         .where((s) => s.length > 1)
//         .toList();

//     for (final seg in segments) {
//       final item = _parseSegment(seg);
//       if (item != null) results.add(item);
//     }

//     // Fallback: entire input as one item
//     if (results.isEmpty) {
//       final item = _parseSegment(lower);
//       if (item != null) results.add(item);
//     }

//     return results;
//   }

//   _Item? _parseSegment(String seg) {
//     if (seg.trim().isEmpty) return null;

//     final tokens = seg.trim().split(RegExp(r'\s+'));
//     int qty = 1;
//     String unit = 'pcs';
//     bool qtySet = false;
//     final name = <String>[];

//     for (final tok in tokens) {
//       final t = tok.toLowerCase().trim();
//       if (t.isEmpty) continue;

//       // Digit number
//       final d = int.tryParse(t);
//       if (d != null && d > 0 && !qtySet) {
//         qty = d;
//         qtySet = true;
//         continue;
//       }

//       // Word number
//       final w = _numWords[t];
//       if (w != null && !qtySet) {
//         qty = w;
//         qtySet = true;
//         continue;
//       }

//       // Unit
//       if (_unitMap.containsKey(t)) {
//         unit = _unitMap[t]!;
//         continue;
//       }

//       // Filler words
//       if (_isFiller(t)) continue;

//       // Product name part
//       name.add(t);
//     }

//     if (name.isEmpty) return null;
//     final n = name.join(' ').trim();
//     if (n.length < 2) return null;

//     return _Item(name: n, qty: qty, unit: unit);
//   }

//   bool _isFiller(String w) => const [
//     'ka',
//     'ki',
//     'ke',
//     'ko',
//     'mujhe',
//     'chahiye',
//     'dena',
//     'de',
//     'dedo',
//     'lena',
//     'lo',
//     'please',
//     'bhi',
//     'se',
//     'wala',
//     'wali',
//     'mein',
//     'the',
//     'a',
//     'an',
//     'some',
//     'give',
//     'me',
//     'i',
//     'want',
//     'need',
//     'buy',
//     'order',
//     'do',
//     'karo',
//     'hain',
//   ].contains(w);

//   // ════════════════════════════════════════════════════
//   // FIND PRODUCT — 6-step fuzzy match
//   // ════════════════════════════════════════════════════
//   ProductModel? _findProduct(String spoken) {
//     final products = _productCtrl.allProducts;
//     if (products.isEmpty) return null;

//     final s = spoken.toLowerCase().trim();

//     // Step 1: Resolve alias to English key
//     String key = s;
//     for (final entry in _aliases.entries) {
//       if (entry.value.any((a) =>
//           s.contains(a) || a.contains(s) || a == s)) {
//         key = entry.key;
//         break;
//       }
//     }
//     print('🔑 key="$key" for spoken="$s"');

//     // Step 2: Exact match on product name
//     for (final p in products) {
//       if (p.name.toLowerCase() == key ||
//           p.name.toLowerCase() == s) return p;
//     }

//     // Step 3: Product name contains key
//     for (final p in products) {
//       if (p.name.toLowerCase().contains(key)) return p;
//     }

//     // Step 4: Key contains first word of product name
//     for (final p in products) {
//       final first = p.name.toLowerCase().split(' ')[0];
//       if (first.length > 2 &&
//           (key.contains(first) || s.contains(first))) return p;
//     }

//     // Step 5: Match via alias list against product names
//     for (final entry in _aliases.entries) {
//       final matchesAlias = entry.value.any((a) =>
//           s.contains(a) || a.contains(s));
//       if (matchesAlias) {
//         for (final p in products) {
//           final pl = p.name.toLowerCase();
//           if (pl.contains(entry.key) ||
//               entry.key.contains(pl.split(' ')[0])) {
//             return p;
//           }
//         }
//       }
//     }

//     // Step 6: Word-by-word partial match
//     final sWords = s.split(' ').where((w) => w.length > 2).toList();
//     for (final p in products) {
//       final pWords = p.name.toLowerCase().split(' ');
//       for (final sw in sWords) {
//         for (final pw in pWords) {
//           if (pw.contains(sw) || sw.contains(pw)) return p;
//         }
//       }
//     }

//     return null;
//   }

//   // Find product already in cart by name
//   ProductModel? _findProductInCart(String input) {
//     for (final item in _cartCtrl.cartItems) {
//       final n = item.product.name.toLowerCase();
//       if (input.contains(n) ||
//           n.split(' ').any((w) => w.length > 2 && input.contains(w))) {
//         return item.product;
//       }
//     }
//     // Also try alias matching
//     for (final entry in _aliases.entries) {
//       if (entry.value.any((a) => input.contains(a))) {
//         for (final item in _cartCtrl.cartItems) {
//           if (item.product.name.toLowerCase()
//               .contains(entry.key)) {
//             return item.product;
//           }
//         }
//       }
//     }
//     return null;
//   }

//   // ── PHONE NUMBER EXTRACTOR ────────────────────────────
//   String _extractPhone(String input) {
//     // First try: extract digits
//     final digits = input.replaceAll(RegExp(r'[^\d+]'), '');
    
//     // If we have 10+ digits, return them
//     if (digits.length >= 10) return digits;

//     // Second try: parse spoken numbers
//     final buf = StringBuffer();
//     final words = input.split(RegExp(r'\s+'));
    
//     for (final w in words) {
//       final n = int.tryParse(w) ?? _numWords[w.toLowerCase()];
//       if (n != null) {
//         buf.write(n);
//       }
//     }
    
//     final spoken = buf.toString();
//     if (spoken.length >= 10) return spoken;
    
//     // Third try: combine digits and spoken numbers
//     final combined = digits + spoken;
//     if (combined.length >= 10) return combined.substring(0, 10);
    
//     // Return what we have (will be validated in the calling method)
//     return digits.isNotEmpty ? digits : spoken;
//   }

//   // ── CART SUMMARY ──────────────────────────────────────
//   String _cartSummary() {
//     final items = _cartCtrl.cartItems;
//     if (items.isEmpty) return '';
//     final list = items.map((i) =>
//         '${i.product.name} ${i.quantity}').join('، ');
//     final total = _cartCtrl.totalAmount + 50;
//     return '$list۔ کل ${total.toStringAsFixed(0)} روپے۔';
//   }

//   // ── HELPERS ───────────────────────────────────────────
//   CartController get _cartCtrl => Get.find<CartController>();
//   OrderController get _orderCtrl => Get.find<OrderController>();
//   ProductController get _productCtrl => Get.find<ProductController>();

//   bool _any(String text, List<String> kws) =>
//       kws.any((k) => text.contains(k));

//   AgentResponse _res(AgentAction action, String msg) =>
//       AgentResponse(action: action, message: msg, speak: true);

//   @override
//   void onClose() {
//     _tts.stop();
//     super.onClose();
//   }
// }

// // ── DATA ──────────────────────────────────────────────
// class _Item {
//   final String name;
//   final int qty;
//   final String unit;
//   _Item({required this.name, required this.qty, required this.unit});
// }

// enum AgentAction {
//   itemsAdded,
//   itemRemoved,
//   clearCart,
//   showCart,
//   quantityChanged,
//   askAddress,
//   addressCollected,
//   askWhatsapp,
//   whatsappCollected,
//   placeOrder,
//   cancelled,
//   cartEmpty,
//   askAgain,
//   unknown,
// }

// class AgentResponse {
//   final AgentAction action;
//   final String message;
//   final List<String> addedItems;
//   final List<String> notFound;
//   final bool speak;

//   AgentResponse({
//     required this.action,
//     required this.message,
//     this.addedItems = const [],
//     this.notFound = const [],
//     this.speak = true,
//   });
// }








// lib/core/services/voice_agent_service.dart
import 'dart:async';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/cart_controller.dart';
import 'package:grocery_app/controllers/order_controller.dart';
import 'package:grocery_app/controllers/product_controller.dart';
import 'package:grocery_app/data/models/product_model.dart';

enum AgentState {
  idle,
  collectingAddress,
  collectingWhatsapp, // ← STT will switch to en-US in this state
  confirmingOrder,
}

enum AgentAction {
  itemsAdded, itemRemoved, clearCart, showCart,
  quantityChanged,
  askAddress, addressCollected,
  whatsappCollected, confirmOrder,
  placeOrder, cancelled, cartEmpty, askAgain, unknown,
}

class AgentResponse {
  final AgentAction  action;
  final String       message;
  final List<String> addedItems;
  final List<String> notFound;
  final bool         speak;
  /// When true, caller should switch STT locale to en-US
  final bool         useEnglishStt;

  AgentResponse({
    required this.action,
    required this.message,
    this.addedItems    = const [],
    this.notFound      = const [],
    this.speak         = true,
    this.useEnglishStt = false,
  });
}

class VoiceAgentService extends GetxService {
  final FlutterTts _tts = FlutterTts();

  final Rx<AgentState> state        = AgentState.idle.obs;
  final RxBool         isSpeaking   = false.obs;
  final RxString       agentMessage = ''.obs;
  final RxString       pendingAddress  = ''.obs;
  final RxString       pendingWhatsapp = ''.obs;

  String _pendingAddress  = '';
  String _pendingWhatsapp = '';

  // ── TTS SENTENCE QUEUE ────────────────────────────────
  final _ttsQueue     = <String>[];
  bool  _ttsRunning   = false;
  Completer<void>? _speakCompleter;

  // ── PRODUCT ALIASES ────────────────────────────────────
  static const Map<String, List<String>> _aliases = {
    'chicken': ['chicken','murgi','murghi','چکن','مرغی','chiken','murgh'],
    'mango':   ['mango','aam','آم','mangu','aamb','aaam'],
    'apple':   ['apple','seb','saib','سیب','appl'],
    'banana':  ['banana','kela','kaila','کیلا','banan','bnana','kele'],
    'potato':  ['potato','aloo','alu','آلو','patato'],
    'tomato':  ['tomato','tamatar','timatar','ٹماٹر','tamater'],
    'onion':   ['onion','pyaz','piaz','پیاز','onyen'],
    'milk':    ['milk','doodh','dudh','دودھ'],
    'egg':     ['egg','anda','anday','انڈے','eggs','ande'],
    'rice':    ['rice','chawal','chaval','چاول'],
    'flour':   ['flour','atta','aata','آٹا'],
    'oil':     ['oil','tel','تیل'],
    'sugar':   ['sugar','cheeni','chini','چینی'],
    'salt':    ['salt','namak','نمک'],
    'ladyfinger':   ['ladyfinger','bhindi','بھنڈی','lady finger'],
    'carrot':  ['carrot','gajar','گاجر'],
    'spinach': ['spinach','palak','پالک'],
    'garlic':  ['garlic','lehsan','لہسن'],
    'ginger':  ['ginger','adrak','ادرک'],
    'beef':    ['beef','گائے','bakra beef'],
    'mutton':  ['mutton','bakra','بکرا','gosht','گوشت'],
    'fish':    ['fish','machli','مچھلی'],
    'bread':   ['bread','double roti','ڈبل روٹی'],
    'butter':  ['butter','makhan','مکھن'],
    'yogurt':  ['yogurt','dahi','دہی','curd'],
    'lemon':   ['lemon','nimbu','لیموں'],
    'cucumber':['cucumber','kheera','کھیرا'],
    'cabbage': ['cabbage','bandgobhi','بند گوبھی'],
    'peas':    ['peas','matar','مٹر'],
    'watermelon':['watermelon','tarbooz','تربوز'],
    'orange':  ['orange','narangi','نارنگی','santra'],
    'grape':   ['grape','angoor','انگور'],
    'pomegranate':['pomegranate','anar','انار'],
    'guava':   ['guava','amrood','امرود'],
    'papaya':  ['papaya','papita','پپیتا'],
    'meat':    ['meat','gosht','گوشت'],
    'cream':   ['cream','malai','ملائی'],
    'cheese':  ['cheese','پنیر','paneer'],
    'pamper':  ['pamper','pampur','paimper'],
  };

  // ── NUMBER WORDS (Urdu digits spoken by STT) ──────────
  static const Map<String, int> _digitWords = {
    // English
    'zero':0,'one':1,'two':2,'three':3,'four':4,
    'five':5,'six':6,'seven':7,'eight':8,'nine':9,
    'oh':0, 'o':0,
    // Roman Urdu
    'sifar':0,'ek':1,'aik':1,'do':2,'teen':3,'tin':3,
    'char':4,'chaar':4,'paanch':5,'panch':5,'chhe':6,
    'chay':6,'saat':7,'sat':7,'aath':8,'ath':8,'nau':9,'nao':9,
    // Urdu Unicode digits (STT outputs these when locale is ur-PK)
    'صفر':0,'ایک':1,'دو':2,'تین':3,'چار':4,
    'پانچ':5,'چھ':6,'سات':7,'آٹھ':8,'نو':9,
    // Quantity words (not digits)
    // 'ek':1,'aek':1,'دو':2,'تین':3,'چار':4,'پانچ':5,
  };

  // ── QUANTITY NUMBER WORDS (for product parsing) ────────
  static const Map<String, int> _numWords = {
    'one':1,'ek':1,'aik':1,'aek':1,'ایک':1,
    'two':2,'do':2,'dou':2,'دو':2,
    'three':3,'teen':3,'tin':3,'تین':3,
    'four':4,'char':4,'chaar':4,'چار':4,
    'five':5,'paanch':5,'panch':5,'پانچ':5,
    'six':6,'chhe':6,'chay':6,'چھ':6,
    'seven':7,'saat':7,'sat':7,'سات':7,
    'eight':8,'aath':8,'ath':8,'آٹھ':8,
    'nine':9,'nau':9,'نو':9,
    'ten':10,'das':10,'دس':10,
    'half':1,'adha':1,'آدھا':1,
  };

  static const Map<String, String> _unitMap = {
    'kg':'kg','kilo':'kg','kilogram':'kg','kgs':'kg','killo':'kg',
    'gram':'g','grams':'g','gr':'g','grm':'g',
    'litre':'l','liter':'l','ltr':'l','ml':'ml',
    'dozen':'dozen','darjan':'dozen','درجن':'dozen',
    'piece':'pcs','pieces':'pcs','pcs':'pcs',
    'packet':'pkt','pack':'pkt','پیکٹ':'pkt',
    'half':'half','adha':'half',
    'bundle':'bndl',
  };

  static const List<String> _confirmWords = [
    'yes','ok','okay','confirm','proceed',
    'haan','ha','theek hai','theek','bilkul',
    'correct','sahi','done','order kar do','order karo',
    'ho jay','bhej do','kar do','finalize','complete',
    'haan ji','ji haan','zaroor',
  ];

  static const List<String> _cancelWords = [
    'cancel','no','nahi','band karo','stop',
    'rokh do','mat karo','nah','nahin',
    'exit','close','chodo','mansookh','منسوخ','nahi chahiye',
  ];

  static const List<String> _removeWords = [
    'remove','hatao','nikalo','nahi chahiye',
    'wapas karo','hata do','delete','remove karo',
  ];

  static const List<String> _clearWords = [
    'clear cart','sab hatao','empty cart',
    'cart khali karo','sab kuch hatao',
  ];

  @override
  Future<void> onInit() async {
    super.onInit();
    await _initTts();
  }

  // ── TTS INIT ──────────────────────────────────────────
  Future<void> _initTts() async {
    try {
      await _tts.setLanguage('ur-PK');
      await _tts.setSpeechRate(0.42);   // slightly slower = clearer
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.05);

      _tts.setStartHandler(() {
        isSpeaking.value = true;
      });

      _tts.setCompletionHandler(() {
        isSpeaking.value = false;
        _ttsRunning = false;
        _speakCompleter?.complete();
        _speakCompleter = null;
        _processQueue();  // speak next sentence in queue
      });

      _tts.setErrorHandler((msg) {
        print('TTS error: $msg');
        isSpeaking.value = false;
        _ttsRunning = false;
        _speakCompleter?.complete();
        _speakCompleter = null;
        _processQueue();
      });
    } catch (e) {
      print('TTS init error: $e');
    }
  }

  // ── SPEAK — queues sentences so nothing gets cut off ──
  // Splits on ۔ . \n so each sentence finishes before the next starts.
  Future<void> speak(String text) async {
    agentMessage.value = text;

    // Split into natural pause points
    final sentences = text
        .split(RegExp(r'[۔\.\n]'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    _ttsQueue.addAll(sentences);
    if (!_ttsRunning) _processQueue();

    // Wait until entire queue is spoken
    while (_ttsRunning || _ttsQueue.isNotEmpty) {
      await Future.delayed(const Duration(milliseconds: 100));
    }
  }

  void _processQueue() {
    if (_ttsQueue.isEmpty) {
      isSpeaking.value = false;
      return;
    }
    final sentence = _ttsQueue.removeAt(0);
    _ttsRunning = true;
    isSpeaking.value = true;
    _speakCompleter = Completer<void>();
    _tts.speak(sentence);
  }

  Future<void> stopSpeaking() async {
    _ttsQueue.clear();
    _ttsRunning = false;
    await _tts.stop();
    isSpeaking.value = false;
    _speakCompleter?.complete();
    _speakCompleter = null;
  }

  Future<void> greet() async {
    await speak(
      'السلام علیکم۔ '
      'میں آپ کا گروسری اسسٹنٹ ہوں۔ '
      'آپ بولیں — مثلاً چکن ایک کلو، آم دو کلو۔ '
      'میں آپ کا آرڈر لے لوں گا۔',
    );
  }

  // ════════════════════════════════════════════════════
  // MAIN PROCESSOR
  // ════════════════════════════════════════════════════
  Future<AgentResponse> processInput(String input) async {
    final raw   = input.trim();
    final lower = raw.toLowerCase();
    print('🎤 Input: "$raw" | state: ${state.value}');

    // ── Collecting address ─────────────────────────────
    if (state.value == AgentState.collectingAddress) {
      if (raw.length < 5) {
        return _res(AgentAction.askAgain,
            'براہ کرم اپنا مکمل پتہ بتائیں۔ جیسے: مکان نمبر، گلی، علاقہ، شہر۔');
      }
      _pendingAddress     = raw;
      pendingAddress.value = raw;
      state.value          = AgentState.collectingWhatsapp;
      return AgentResponse(
        action:        AgentAction.addressCollected,
        message:       'شکریہ، پتہ محفوظ ہو گیا۔ اب اپنا واٹس ایپ نمبر بولیں۔ براہ کرم صرف ہندسے بولیں جیسے صفر تین صفر صفر ایک دو تین چار پانچ چھ سات۔',
        speak:         true,
        useEnglishStt: true,  // ← tells the view to switch STT to en-US
      );
    }

    // ── Collecting WhatsApp number ─────────────────────
    if (state.value == AgentState.collectingWhatsapp) {
      final number = _extractPhone(raw);
      print('📱 Extracted phone: "$number" from "$raw"');

      if (number.length >= 10) {
        _pendingWhatsapp     = number;
        pendingWhatsapp.value = number;
        state.value           = AgentState.confirmingOrder;

        // Build detailed confirmation
        final summary = _buildDetailedSummary();
        return _res(AgentAction.whatsappCollected,
            'نمبر محفوظ ہو گیا: $number۔ '
            'آپ کا آرڈر یہ ہے۔ $summary '
            'پتہ: $_pendingAddress۔ '
            'واٹس ایپ نمبر: $_pendingWhatsapp۔ '
            'کیا آرڈر دینا ہے؟ ہاں یا نہیں بولیں۔');
      }

      // Could not extract — ask again with clear instructions
      return AgentResponse(
        action:  AgentAction.askAgain,
        message: 'نمبر سمجھ نہیں آیا۔ براہ کرم ایک ایک ہندسہ بولیں، جیسے: صفر تین صفر صفر ایک دو تین۔',
        speak:   true,
        useEnglishStt: true, // stay on English STT
      );
    }

    // ── Confirming order ───────────────────────────────
    if (state.value == AgentState.confirmingOrder) {
      if (_any(lower, _confirmWords)) {
        return _res(AgentAction.placeOrder, 'آرڈر دیا جا رہا ہے۔ ایک لمحہ۔');
      }
      if (_any(lower, _cancelWords)) {
        state.value = AgentState.idle;
        return _res(AgentAction.cancelled, 'آرڈر منسوخ کر دیا گیا۔');
      }
      // Repeat summary if they say something else
      final summary = _buildDetailedSummary();
      return _res(AgentAction.askAgain,
          'براہ کرم ہاں یا نہیں بولیں۔ آپ کا آرڈر: $summary');
    }

    // ── Global cancel ──────────────────────────────────
    if (_any(lower, _cancelWords) && !_any(lower, _removeWords)) {
      state.value = AgentState.idle;
      return _res(AgentAction.cancelled, 'ٹھیک ہے۔ خدا حافظ۔');
    }

    // ── Clear cart ─────────────────────────────────────
    if (_any(lower, _clearWords)) {
      _cartCtrl.clearCart();
      return _res(AgentAction.clearCart, 'کارٹ خالی کر دی گئی۔');
    }

    // ── Show cart ──────────────────────────────────────
    if (_any(lower, [
      'cart dikhao','kya hai','list batao','kya kya hai',
      'show cart','meri cart','cart me kya hai','cart bolo',
    ])) {
      final s = _buildDetailedSummary();
      return _res(AgentAction.showCart,
          s.isEmpty ? 'کارٹ ابھی خالی ہے۔' : 'آپ کی کارٹ: $s');
    }

    // ── Remove item ────────────────────────────────────
    if (_any(lower, _removeWords)) {
      final p = _findProductInCart(lower);
      if (p != null) {
        _cartCtrl.removeItem(p.id);
        return _res(AgentAction.itemRemoved,
            '${p.name} کارٹ سے نکال دیا۔');
      }
      return _res(AgentAction.unknown,
          'کون سی چیز نکالنی ہے؟ نام بتائیں۔');
    }

    // ── Increase quantity ──────────────────────────────
    if (_any(lower, ['zyada','badao','add more','badha do','increase'])) {
      final p = _findProductInCart(lower);
      if (p != null) {
        _cartCtrl.increaseQuantity(p.id);
        final item = _cartCtrl.cartItems.firstWhere((i) => i.product.id == p.id);
        return _res(AgentAction.quantityChanged,
            '${p.name} کی تعداد ${item.quantity} ہو گئی۔');
      }
    }

    // ── Decrease quantity ──────────────────────────────
    if (_any(lower, ['kam karo','reduce','ghata do','decrease','kam'])) {
      final p = _findProductInCart(lower);
      if (p != null) {
        _cartCtrl.decreaseQuantity(p.id);
        return _res(AgentAction.quantityChanged,
            '${p.name} کی تعداد کم کر دی گئی۔');
      }
    }

    // ── Proceed to checkout ────────────────────────────
    if (_any(lower, [
      'order karna','order kar','checkout','proceed',
      'address batao','delivery karo','order dena',
      'order place karo','order place kar do','order lagao',
    ])) {
      if (_cartCtrl.cartItems.isEmpty) {
        return _res(AgentAction.cartEmpty,
            'کارٹ خالی ہے۔ پہلے کچھ چیزیں شامل کریں۔');
      }
      state.value          = AgentState.collectingAddress;
      _pendingAddress      = '';
      _pendingWhatsapp     = '';
      pendingAddress.value  = '';
      pendingWhatsapp.value = '';
      return _res(AgentAction.askAddress,
          'ٹھیک ہے۔ براہ کرم اپنا مکمل گھر کا پتہ بتائیں۔');
    }

    // ── Parse and add products ─────────────────────────
    final parsed = _parseProducts(raw);
    print('📦 Parsed items: ${parsed.map((i) => "${i.name}×${i.qty} ${i.unit}").toList()}');

    if (parsed.isNotEmpty) {
      final added    = <String>[];
      final notFound = <String>[];
      final noStock  = <String>[];

      for (final item in parsed) {
        final product = _findProduct(item.name);
        print('🔍 "${item.name}" → ${product?.name ?? "NOT FOUND"}');

        if (product == null) {
          notFound.add(item.name);
        } else if (product.stock <= 0) {
          noStock.add(product.name);
        } else {
          _cartCtrl.addToCart(product: product, quantity: item.qty);
          added.add('${product.name} ${item.qty} ${item.unit}');
        }
      }

      final buf = StringBuffer();
      if (added.isNotEmpty) {
        buf.write('${added.join("، ")} کارٹ میں شامل کر دیا۔ ');
        buf.write('کل ${_cartCtrl.cartItems.length} اشیاء ہیں۔ ');
        buf.write('اور کچھ چاہیے؟ یا آرڈر دینا ہو تو "آرڈر دینا ہے" بولیں۔');
      }
      if (noStock.isNotEmpty) {
        buf.write('${noStock.join("، ")} اسٹاک میں نہیں ہے۔ ');
      }
      if (notFound.isNotEmpty) {
        buf.write('${notFound.join("، ")} ہمارے پاس دستیاب نہیں۔ ');
      }
      if (added.isEmpty) {
        buf.write('براہ کرم دوبارہ کوشش کریں۔ مثلاً چکن ایک کلو یا مکھن دو پیکٹ۔');
      }

      return AgentResponse(
        action:     AgentAction.itemsAdded,
        message:    buf.toString(),
        addedItems: added,
        notFound:   [...notFound, ...noStock],
        speak:      true,
      );
    }

    return _res(AgentAction.unknown,
        'سمجھ نہیں آیا۔ مثلاً "چکن ایک کلو" یا "آم دو کلو" بولیں۔');
  }

  // ── PLACE ORDER ────────────────────────────────────────
  Future<bool> placeOrder() async {
    final cart = _cartCtrl.cartItems;
    if (cart.isEmpty || _pendingAddress.isEmpty || _pendingWhatsapp.isEmpty) {
      return false;
    }
    try {
      final success = await _orderCtrl.placeOrder(
        items:       cart,
        totalAmount: _cartCtrl.totalAmount + 50,
        address:     _pendingAddress,
        whatsapp:    _pendingWhatsapp,
      );
      if (success == true) {
        _cartCtrl.clearCart();
        state.value           = AgentState.idle;
        _pendingAddress       = '';
        _pendingWhatsapp      = '';
        pendingAddress.value  = '';
        pendingWhatsapp.value = '';
        return true;
      }
      return false;
    } catch (e) {
      print('❌ placeOrder error: $e');
      return false;
    }
  }

  // ── DETAILED CART SUMMARY (for confirmation) ───────────
  String _buildDetailedSummary() {
    final items = _cartCtrl.cartItems;
    if (items.isEmpty) return '';
    final lines = items.map((i) =>
        '${i.product.name} ${i.quantity} عدد، قیمت ${(i.product.price * i.quantity).toStringAsFixed(0)} روپے').toList();
    final subtotal = _cartCtrl.totalAmount;
    final delivery = 50;
    final total    = subtotal + delivery;
    return '${lines.join("۔ ")}۔ '
           'سامان کی قیمت ${subtotal.toStringAsFixed(0)} روپے۔ '
           'ڈیلیوری چارج پچاس روپے۔ '
           'کل رقم ${total.toStringAsFixed(0)} روپے۔';
  }

  // ── PHONE NUMBER EXTRACTOR ─────────────────────────────
  // Handles: "03001234567", "zero three zero zero one...",
  // "صفر تین صفر صفر ایک..."
  String _extractPhone(String input) {
    // 1. Extract raw digits first
    final digits = input.replaceAll(RegExp(r'[^\d]'), '');
    if (digits.length >= 10) return digits;

    // 2. Parse word-by-word (handles Urdu + English digit words)
    final buf    = StringBuffer();
    final words  = input.trim().split(RegExp(r'[\s،,\-]+'));
    for (final word in words) {
      final w = word.toLowerCase().trim();
      if (w.isEmpty) continue;

      // Direct digit
      final d = int.tryParse(w);
      if (d != null) { buf.write(d); continue; }

      // Digit word
      final mapped = _digitWords[w];
      if (mapped != null) { buf.write(mapped); continue; }

      // Multi-digit token (e.g. "0300" spoken as one token)
      final onlyDigits = w.replaceAll(RegExp(r'[^\d]'), '');
      if (onlyDigits.isNotEmpty) buf.write(onlyDigits);
    }

    final spoken = buf.toString();
    if (spoken.length >= 10) return spoken;

    // 3. Combine raw digits + spoken parse
    final combined = digits + spoken;
    if (combined.length >= 10) return combined;

    // 4. Return best effort (caller checks length)
    return spoken.isNotEmpty ? spoken : digits;
  }

  // ── PARSE PRODUCTS ─────────────────────────────────────
  List<_Item> _parseProducts(String input) {
    final lower   = input.toLowerCase();
    final results = <_Item>[];

    final segments = lower
        .split(RegExp(r',|،| aur | and | or |پھر| phir | plus '))
        .map((s) => s.trim())
        .where((s) => s.length > 1)
        .toList();

    for (final seg in segments) {
      final item = _parseSegment(seg);
      if (item != null) results.add(item);
    }

    // Whole-input fallback
    if (results.isEmpty) {
      final item = _parseSegment(lower);
      if (item != null) results.add(item);
    }

    return results;
  }

  _Item? _parseSegment(String seg) {
    if (seg.trim().isEmpty) return null;
    final tokens  = seg.trim().split(RegExp(r'\s+'));
    int    qty    = 1;
    String unit   = 'pcs';
    bool   qtySet = false;
    final  name   = <String>[];

    for (final tok in tokens) {
      final t = tok.trim();
      if (t.isEmpty) continue;

      // Digit
      final d = int.tryParse(t);
      if (d != null && d > 0 && !qtySet) { qty = d; qtySet = true; continue; }

      // Word number
      final w = _numWords[t.toLowerCase()];
      if (w != null && !qtySet) { qty = w; qtySet = true; continue; }

      // Unit
      final u = _unitMap[t.toLowerCase()];
      if (u != null) { unit = u; continue; }

      // Filler
      if (_isFiller(t.toLowerCase())) continue;

      name.add(t.toLowerCase());
    }

    if (name.isEmpty) return null;
    final n = name.join(' ').trim();
    if (n.length < 2) return null;
    return _Item(name: n, qty: qty, unit: unit);
  }

  bool _isFiller(String w) => const {
    'ka','ki','ke','ko','mujhe','chahiye','dena','de','dedo',
    'lena','lo','please','bhi','se','wala','wali','mein',
    'the','a','an','some','give','me','i','want','need',
    'buy','order','karo','hain', 'bhii','aur','and','or',
  }.contains(w);

  // ── FIND PRODUCT (6-step fuzzy match) ─────────────────
  ProductModel? _findProduct(String spoken) {
    final products = _productCtrl.allProducts;
    if (products.isEmpty) return null;

    final s = spoken.toLowerCase().trim();

    // Resolve alias to canonical English key
    String key = s;
    for (final entry in _aliases.entries) {
      if (entry.value.any((a) => s == a || s.contains(a) || a.contains(s))) {
        key = entry.key;
        break;
      }
    }

    // 1 — exact name
    for (final p in products) {
      if (p.name.toLowerCase() == key || p.name.toLowerCase() == s) return p;
    }
    // 2 — name contains key
    for (final p in products) {
      if (p.name.toLowerCase().contains(key)) return p;
    }
    // 3 — key contains first word of product
    for (final p in products) {
      final first = p.name.toLowerCase().split(' ')[0];
      if (first.length > 2 && (key.contains(first) || s.contains(first))) return p;
    }
    // 4 — alias match against product names
    for (final entry in _aliases.entries) {
      if (entry.value.any((a) => s.contains(a) || a.contains(s))) {
        for (final p in products) {
          final pl = p.name.toLowerCase();
          if (pl.contains(entry.key) || entry.key.contains(pl.split(' ')[0])) return p;
        }
      }
    }
    // 5 — word-by-word partial
    final sWords = s.split(' ').where((w) => w.length > 2).toList();
    for (final p in products) {
      final pWords = p.name.toLowerCase().split(' ');
      for (final sw in sWords) {
        for (final pw in pWords) {
          if (pw.contains(sw) || sw.contains(pw)) return p;
        }
      }
    }
    return null;
  }

  ProductModel? _findProductInCart(String input) {
    for (final item in _cartCtrl.cartItems) {
      final n = item.product.name.toLowerCase();
      if (input.contains(n) || n.split(' ').any((w) => w.length > 2 && input.contains(w))) {
        return item.product;
      }
    }
    for (final entry in _aliases.entries) {
      if (entry.value.any((a) => input.contains(a))) {
        for (final item in _cartCtrl.cartItems) {
          if (item.product.name.toLowerCase().contains(entry.key)) return item.product;
        }
      }
    }
    return null;
  }

  CartController  get _cartCtrl  => Get.find<CartController>();
  OrderController get _orderCtrl => Get.find<OrderController>();
  ProductController get _productCtrl => Get.find<ProductController>();

  bool _any(String text, List<String> kws) => kws.any((k) => text.contains(k));

  AgentResponse _res(AgentAction action, String msg) =>
      AgentResponse(action: action, message: msg, speak: true);

  @override
  void onClose() {
    _tts.stop();
    super.onClose();
  }
}

class _Item {
  final String name;
  final int    qty;
  final String unit;
  _Item({required this.name, required this.qty, required this.unit});
}





// lib/core/services/voice_agent_service.dart
// import 'dart:async';
// import 'package:flutter_tts/flutter_tts.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/controllers/cart_controller.dart';
// import 'package:grocery_app/controllers/order_controller.dart';
// import 'package:grocery_app/controllers/product_controller.dart';
// import 'package:grocery_app/data/models/product_model.dart';

// enum AgentState {
//   idle,
//   collectingAddress,
//   collectingWhatsapp, // ← STT will switch to en-US in this state
//   confirmingOrder,
// }

// enum AgentAction {
//   itemsAdded, itemRemoved, clearCart, showCart,
//   quantityChanged,
//   askAddress, addressCollected,
//   askWhatsapp, whatsappCollected, confirmOrder,
//   placeOrder, cancelled, cartEmpty, askAgain, unknown,
// }

// class AgentResponse {
//   final AgentAction  action;
//   final String       message;
//   final List<String> addedItems;
//   final List<String> notFound;
//   final bool         speak;
//   /// When true, caller should switch STT locale to en-US
//   final bool         useEnglishStt;

//   AgentResponse({
//     required this.action,
//     required this.message,
//     this.addedItems    = const [],
//     this.notFound      = const [],
//     this.speak         = true,
//     this.useEnglishStt = false,
//   });
// }

// class VoiceAgentService extends GetxService {
//   final FlutterTts _tts = FlutterTts();

//   final Rx<AgentState> state        = AgentState.idle.obs;
//   final RxBool         isSpeaking   = false.obs;
//   final RxString       agentMessage = ''.obs;
//   final RxString       pendingAddress  = ''.obs;
//   final RxString       pendingWhatsapp = ''.obs;

//   String _pendingAddress  = '';
//   String _pendingWhatsapp = '';

//   // ── PRODUCT ALIASES ────────────────────────────────────
//   static const Map<String, List<String>> _aliases = {
//     'chicken': ['chicken','murgi','murghi','چکن','مرغی','chiken','murgh'],
//     'mango':   ['mango','aam','آم','mangu','aamb','aaam'],
//     'apple':   ['apple','seb','saib','سیب','appl'],
//     'banana':  ['banana','kela','kaila','کیلا','banan','bnana','kele'],
//     'potato':  ['potato','aloo','alu','آلو','patato'],
//     'tomato':  ['tomato','tamatar','timatar','ٹماٹر','tamater'],
//     'onion':   ['onion','pyaz','piaz','پیاز','onyen'],
//     'milk':    ['milk','doodh','dudh','دودھ'],
//     'egg':     ['egg','anda','anday','انڈے','eggs','ande'],
//     'rice':    ['rice','chawal','chaval','چاول'],
//     'flour':   ['flour','atta','aata','آٹا'],
//     'oil':     ['oil','tel','تیل'],
//     'sugar':   ['sugar','cheeni','chini','چینی'],
//     'salt':    ['salt','namak','نمک'],
//     'ladyfinger':   ['ladyfinger','bhindi','بھنڈی','lady finger'],
//     'carrot':  ['carrot','gajar','گاجر'],
//     'spinach': ['spinach','palak','پالک'],
//     'garlic':  ['garlic','lehsan','لہسن'],
//     'ginger':  ['ginger','adrak','ادرک'],
//     'beef':    ['beef','گائے','bakra beef'],
//     'mutton':  ['mutton','bakra','بکرا','gosht','گوشت'],
//     'fish':    ['fish','machli','مچھلی'],
//     'bread':   ['bread','double roti','ڈبل روٹی'],
//     'butter':  ['butter','makhan','مکھن'],
//     'yogurt':  ['yogurt','dahi','دہی','curd'],
//     'lemon':   ['lemon','nimbu','لیموں'],
//     'cucumber':['cucumber','kheera','کھیرا'],
//     'cabbage': ['cabbage','bandgobhi','بند گوبھی'],
//     'peas':    ['peas','matar','مٹر'],
//     'watermelon':['watermelon','tarbooz','تربوز'],
//     'orange':  ['orange','narangi','نارنگی','santra'],
//     'grape':   ['grape','angoor','انگور'],
//     'pomegranate':['pomegranate','anar','انار'],
//     'guava':   ['guava','amrood','امرود'],
//     'papaya':  ['papaya','papita','پپیتا'],
//     'meat':    ['meat','gosht','گوشت'],
//     'cream':   ['cream','malai','ملائی'],
//     'cheese':  ['cheese','پنیر','paneer'],
//     'pamper':  ['pamper','pampur','paimper'],
//   };

//   // ── NUMBER WORDS (Urdu digits spoken by STT) ──────────
//   static const Map<String, int> _digitWords = {
//     'zero':0,'one':1,'two':2,'three':3,'four':4,
//     'five':5,'six':6,'seven':7,'eight':8,'nine':9,
//     'oh':0, 'o':0,
//     'sifar':0,'ek':1,'aik':1,'do':2,'teen':3,'tin':3,
//     'char':4,'chaar':4,'paanch':5,'panch':5,'chhe':6,
//     'chay':6,'saat':7,'sat':7,'aath':8,'ath':8,'nau':9,'nao':9,
//     'صفر':0,'ایک':1,'دو':2,'تین':3,'چار':4,
//     'پانچ':5,'چھ':6,'سات':7,'آٹھ':8,'نو':9,
//   };

//   // ── QUANTITY NUMBER WORDS (for product parsing) ────────
//   static const Map<String, int> _numWords = {
//     'one':1,'ek':1,'aik':1,'aek':1,'ایک':1,
//     'two':2,'do':2,'dou':2,'دو':2,
//     'three':3,'teen':3,'tin':3,'تین':3,
//     'four':4,'char':4,'chaar':4,'چار':4,
//     'five':5,'paanch':5,'panch':5,'پانچ':5,
//     'six':6,'chhe':6,'chay':6,'چھ':6,
//     'seven':7,'saat':7,'sat':7,'سات':7,
//     'eight':8,'aath':8,'ath':8,'آٹھ':8,
//     'nine':9,'nau':9,'نو':9,
//     'ten':10,'das':10,'دس':10,
//     'half':1,'adha':1,'آدھا':1,
//   };

//   static const Map<String, String> _unitMap = {
//     'kg':'kg','kilo':'kg','kilogram':'kg','kgs':'kg','killo':'kg',
//     'gram':'g','grams':'g','gr':'g','grm':'g',
//     'litre':'l','liter':'l','ltr':'l','ml':'ml',
//     'dozen':'dozen','darjan':'dozen','درجن':'dozen',
//     'piece':'pcs','pieces':'pcs','pcs':'pcs',
//     'packet':'pkt','pack':'pkt','پیکٹ':'pkt',
//     'half':'half','adha':'half',
//     'bundle':'bndl',
//   };

//   static const List<String> _confirmWords = [
//     'yes','ok','okay','confirm','proceed',
//     'haan','ha','theek hai','theek','bilkul',
//     'correct','sahi','done','order kar do','order karo',
//     'ho jay','bhej do','kar do','finalize','complete',
//     'haan ji','ji haan','zaroor',
//   ];

//   static const List<String> _cancelWords = [
//     'cancel','no','nahi','band karo','stop',
//     'rokh do','mat karo','nah','nahin',
//     'exit','close','chodo','mansookh','منسوخ','nahi chahiye',
//   ];

//   static const List<String> _removeWords = [
//     'remove','hatao','nikalo','nahi chahiye',
//     'wapas karo','hata do','delete','remove karo',
//   ];

//   static const List<String> _clearWords = [
//     'clear cart','sab hatao','empty cart',
//     'cart khali karo','sab kuch hatao',
//   ];

//   // ── NEW: voice-correction phrases ──────────────────────
//   static const List<String> _redoAddressWords = [
//     'address change','pata change','pata galat','address galat',
//     'پتہ تبدیل','پتہ غلط','address dobara','naya address',
//     'address theek nahi','pata theek nahi','address badlo','pata badlo',
//   ];

//   static const List<String> _redoWhatsappWords = [
//     'number change','number galat','whatsapp number galat',
//     'نمبر تبدیل','نمبر غلط','number dobara','naya number',
//     'whatsapp change','number badlo','whatsapp badlo',
//   ];

//   @override
//   Future<void> onInit() async {
//     super.onInit();
//     await _initTts();
//   }

//   // ── TTS INIT ──────────────────────────────────────────
//   Future<void> _initTts() async {
//     try {
//       await _tts.setLanguage('ur-PK');
//       await _tts.setSpeechRate(0.48);   // natural pace — not sluggish, not rushed
//       await _tts.setVolume(1.0);
//       await _tts.setPitch(1.0);         // 1.0 sounds human; higher reads as "robotic"
//       await _tts.awaitSpeakCompletion(true); // ← removes need for manual polling entirely

//       _tts.setStartHandler(() => isSpeaking.value = true);
//       _tts.setCompletionHandler(() => isSpeaking.value = false);
//       _tts.setCancelHandler(() => isSpeaking.value = false);
//       _tts.setErrorHandler((msg) {
//         print('TTS error: $msg');
//         isSpeaking.value = false;
//       });
//     } catch (e) {
//       print('TTS init error: $e');
//     }
//   }

//   // ── SPEAK — sentence-by-sentence with a natural breathing pause ──
//   // awaitSpeakCompletion(true) makes _tts.speak() resolve exactly when
//   // audio finishes, so there is no artificial delay beyond a short,
//   // deliberate pause between sentences that mimics natural speech.
//   Future<void> speak(String text) async {
//     agentMessage.value = text;

//     final sentences = text
//         .split(RegExp(r'[۔\.\n]'))
//         .map((s) => s.trim())
//         .where((s) => s.isNotEmpty)
//         .toList();

//     if (sentences.isEmpty) return;

//     isSpeaking.value = true;
//     for (var i = 0; i < sentences.length; i++) {
//       await _tts.speak(sentences[i]);
//       if (i != sentences.length - 1) {
//         await Future.delayed(const Duration(milliseconds: 180));
//       }
//     }
//     isSpeaking.value = false;
//   }

//   Future<void> stopSpeaking() async {
//     await _tts.stop();
//     isSpeaking.value = false;
//   }

//   Future<void> greet() async {
//     await speak(
//       'السلام علیکم۔ '
//       'میں آپ کا گروسری اسسٹنٹ ہوں۔ '
//       'آپ بولیں — مثلاً چکن ایک کلو، آم دو کلو۔ '
//       'میں آپ کا آرڈر لے لوں گا۔',
//     );
//   }

//   // ════════════════════════════════════════════════════
//   // MAIN PROCESSOR
//   // ════════════════════════════════════════════════════
//   Future<AgentResponse> processInput(String input) async {
//     final raw   = input.trim();
//     final lower = raw.toLowerCase();
//     print('🎤 Input: "$raw" | state: ${state.value}');

//     // ── Collecting address ─────────────────────────────
//     if (state.value == AgentState.collectingAddress) {
//       if (raw.length < 5) {
//         return _res(AgentAction.askAgain,
//             'براہ کرم اپنا مکمل پتہ بتائیں۔ جیسے: مکان نمبر، گلی، علاقہ، شہر۔');
//       }
//       _pendingAddress     = raw;
//       pendingAddress.value = raw;
//       state.value          = AgentState.collectingWhatsapp;
//       return AgentResponse(
//         action:        AgentAction.addressCollected,
//         message:       'شکریہ، پتہ محفوظ ہو گیا۔ اب اپنا واٹس ایپ نمبر بولیں۔ براہ کرم صرف ہندسے بولیں جیسے صفر تین صفر صفر ایک دو تین چار پانچ چھ سات۔',
//         speak:         true,
//         useEnglishStt: true,  // ← tells the view to switch STT to en-US
//       );
//     }

//     // ── Collecting WhatsApp number ─────────────────────
//     if (state.value == AgentState.collectingWhatsapp) {
//       // NEW: allow jumping back to fix the address mid-flow
//       if (_matchesAny(lower, _redoAddressWords)) {
//         state.value = AgentState.collectingAddress;
//         return _res(AgentAction.askAddress,
//             'ٹھیک ہے، براہ کرم اپنا مکمل پتہ دوبارہ بتائیں۔');
//       }

//       final number = _extractPhone(raw);
//       print('📱 Extracted phone: "$number" from "$raw"');

//       if (number.length >= 10) {
//         _pendingWhatsapp     = number;
//         pendingWhatsapp.value = number;
//         state.value           = AgentState.confirmingOrder;

//         final summary = _buildDetailedSummary();
//         return _res(AgentAction.whatsappCollected,
//             'نمبر محفوظ ہو گیا: $number۔ '
//             'آپ کا آرڈر یہ ہے۔ $summary '
//             'پتہ: $_pendingAddress۔ '
//             'واٹس ایپ نمبر: $_pendingWhatsapp۔ '
//             'اگر پتہ یا نمبر تبدیل کرنا ہو تو بتائیں، ورنہ آرڈر کی تصدیق کے لیے ہاں یا نہیں بولیں۔');
//       }

//       return AgentResponse(
//         action:  AgentAction.askAgain,
//         message: 'نمبر سمجھ نہیں آیا۔ براہ کرم ایک ایک ہندسہ بولیں، جیسے: صفر تین صفر صفر ایک دو تین۔',
//         speak:   true,
//         useEnglishStt: true,
//       );
//     }

//     // ── Confirming order ───────────────────────────────
//     if (state.value == AgentState.confirmingOrder) {
//       // NEW: voice correction from the final confirmation step
//       if (_matchesAny(lower, _redoAddressWords)) {
//         state.value = AgentState.collectingAddress;
//         return _res(AgentAction.askAddress,
//             'ٹھیک ہے، براہ کرم اپنا مکمل پتہ دوبارہ بتائیں۔');
//       }
//       if (_matchesAny(lower, _redoWhatsappWords)) {
//         state.value = AgentState.collectingWhatsapp;
//         return AgentResponse(
//           action:        AgentAction.askWhatsapp,
//           message:       'ٹھیک ہے، براہ کرم اپنا واٹس ایپ نمبر دوبارہ بتائیں۔',
//           speak:         true,
//           useEnglishStt: true,
//         );
//       }
//       if (_matchesAny(lower, _confirmWords)) {
//         return _res(AgentAction.placeOrder, 'آرڈر دیا جا رہا ہے۔ ایک لمحہ۔');
//       }
//       if (_matchesAny(lower, _cancelWords)) {
//         state.value = AgentState.idle;
//         return _res(AgentAction.cancelled, 'آرڈر منسوخ کر دیا گیا۔');
//       }
//       final summary = _buildDetailedSummary();
//       return _res(AgentAction.askAgain,
//           'براہ کرم ہاں یا نہیں بولیں، یا پتہ یا نمبر تبدیل کرنے کے لیے بتائیں۔ '
//           'آپ کا آرڈر: $summary');
//     }

//     // ── NEW: fast path — already have address+whatsapp saved this session ──
//     if (state.value != AgentState.confirmingOrder &&
//         _matchesAny(lower, _confirmWords) &&
//         _cartCtrl.cartItems.isNotEmpty &&
//         _pendingAddress.isNotEmpty &&
//         _pendingWhatsapp.isNotEmpty) {
//       state.value = AgentState.confirmingOrder;
//       final summary = _buildDetailedSummary();
//       return _res(AgentAction.askAgain,
//           'آپ کا پہلے سے محفوظ پتہ اور نمبر استعمال ہو رہا ہے۔ آپ کا آرڈر: $summary۔ '
//           'کیا آرڈر دینا ہے؟ ہاں یا نہیں بولیں۔');
//     }

//     // ── Global cancel ──────────────────────────────────
//     if (_matchesAny(lower, _cancelWords) && !_any(lower, _removeWords)) {
//       state.value = AgentState.idle;
//       return _res(AgentAction.cancelled, 'ٹھیک ہے۔ خدا حافظ۔');
//     }

//     // ── Clear cart ─────────────────────────────────────
//     if (_any(lower, _clearWords)) {
//       _cartCtrl.clearCart();
//       return _res(AgentAction.clearCart, 'کارٹ خالی کر دی گئی۔');
//     }

//     // ── Show cart ──────────────────────────────────────
//     if (_any(lower, [
//       'cart dikhao','kya hai','list batao','kya kya hai',
//       'show cart','meri cart','cart me kya hai','cart bolo',
//     ])) {
//       final s = _buildDetailedSummary();
//       return _res(AgentAction.showCart,
//           s.isEmpty ? 'کارٹ ابھی خالی ہے۔' : 'آپ کی کارٹ: $s');
//     }

//     // ── Remove item ────────────────────────────────────
//     if (_any(lower, _removeWords)) {
//       final p = _findProductInCart(lower);
//       if (p != null) {
//         _cartCtrl.removeItem(p.id);
//         return _res(AgentAction.itemRemoved,
//             '${p.name} کارٹ سے نکال دیا۔');
//       }
//       return _res(AgentAction.unknown,
//           'کون سی چیز نکالنی ہے؟ نام بتائیں۔');
//     }

//     // ── Increase quantity ──────────────────────────────
//     if (_any(lower, ['zyada','badao','add more','badha do','increase'])) {
//       final p = _findProductInCart(lower);
//       if (p != null) {
//         _cartCtrl.increaseQuantity(p.id);
//         final item = _cartCtrl.cartItems.firstWhere((i) => i.product.id == p.id);
//         return _res(AgentAction.quantityChanged,
//             '${p.name} کی تعداد ${item.quantity} ہو گئی۔');
//       }
//     }

//     // ── Decrease quantity ──────────────────────────────
//     if (_any(lower, ['kam karo','reduce','ghata do','decrease','kam'])) {
//       final p = _findProductInCart(lower);
//       if (p != null) {
//         _cartCtrl.decreaseQuantity(p.id);
//         return _res(AgentAction.quantityChanged,
//             '${p.name} کی تعداد کم کر دی گئی۔');
//       }
//     }

//     // ── Proceed to checkout ────────────────────────────
//     if (_any(lower, [
//       'order karna','order kar','checkout','proceed',
//       'address batao','delivery karo','order dena',
//       'order place karo','order place kar do','order lagao',
//     ])) {
//       if (_cartCtrl.cartItems.isEmpty) {
//         return _res(AgentAction.cartEmpty,
//             'کارٹ خالی ہے۔ پہلے کچھ چیزیں شامل کریں۔');
//       }

//       // If we already have both saved from a previous checkout this
//       // session, skip straight to confirmation instead of re-asking.
//       if (_pendingAddress.isNotEmpty && _pendingWhatsapp.isNotEmpty) {
//         state.value = AgentState.confirmingOrder;
//         final summary = _buildDetailedSummary();
//         return _res(AgentAction.askAgain,
//             'آپ کا پہلے سے محفوظ پتہ اور نمبر استعمال ہو رہا ہے۔ آپ کا آرڈر: $summary۔ '
//             'کیا آرڈر دینا ہے؟ ہاں یا نہیں بولیں۔');
//       }

//       state.value          = AgentState.collectingAddress;
//       _pendingAddress      = '';
//       _pendingWhatsapp     = '';
//       pendingAddress.value  = '';
//       pendingWhatsapp.value = '';
//       return _res(AgentAction.askAddress,
//           'ٹھیک ہے۔ براہ کرم اپنا مکمل گھر کا پتہ بتائیں۔');
//     }

//     // ── Parse and add products ─────────────────────────
//     final parsed = _parseProducts(raw);
//     print('📦 Parsed items: ${parsed.map((i) => "${i.name}×${i.qty} ${i.unit}").toList()}');

//     if (parsed.isNotEmpty) {
//       final added    = <String>[];
//       final notFound = <String>[];
//       final noStock  = <String>[];

//       for (final item in parsed) {
//         final product = _findProduct(item.name);
//         print('🔍 "${item.name}" → ${product?.name ?? "NOT FOUND"}');

//         if (product == null) {
//           notFound.add(item.name);
//         } else if (product.stock <= 0) {
//           noStock.add(product.name);
//         } else {
//           _cartCtrl.addToCart(product: product, quantity: item.qty);
//           added.add('${product.name} ${item.qty} ${item.unit}');
//         }
//       }

//       final buf = StringBuffer();
//       if (added.isNotEmpty) {
//         buf.write('${added.join("، ")} کارٹ میں شامل کر دیا۔ ');
//         buf.write('کل ${_cartCtrl.cartItems.length} اشیاء ہیں۔ ');
//         buf.write('اور کچھ چاہیے؟ یا آرڈر دینا ہو تو "آرڈر دینا ہے" بولیں۔');
//       }
//       if (noStock.isNotEmpty) {
//         buf.write('${noStock.join("، ")} اسٹاک میں نہیں ہے۔ ');
//       }
//       if (notFound.isNotEmpty) {
//         buf.write('${notFound.join("، ")} ہمارے پاس دستیاب نہیں۔ ');
//       }
//       if (added.isEmpty) {
//         buf.write('براہ کرم دوبارہ کوشش کریں۔ مثلاً چکن ایک کلو یا مکھن دو پیکٹ۔');
//       }

//       return AgentResponse(
//         action:     AgentAction.itemsAdded,
//         message:    buf.toString(),
//         addedItems: added,
//         notFound:   [...notFound, ...noStock],
//         speak:      true,
//       );
//     }

//     return _res(AgentAction.unknown,
//         'سمجھ نہیں آیا۔ مثلاً "چکن ایک کلو" یا "آم دو کلو" بولیں۔');
//   }

//   // ── PLACE ORDER ────────────────────────────────────────
//   Future<bool> placeOrder() async {
//     final cart = _cartCtrl.cartItems;
//     if (cart.isEmpty || _pendingAddress.isEmpty || _pendingWhatsapp.isEmpty) {
//       return false;
//     }
//     try {
//       final success = await _orderCtrl.placeOrder(
//         items:       cart,
//         totalAmount: _cartCtrl.totalAmount + 50,
//         address:     _pendingAddress,
//         whatsapp:    _pendingWhatsapp,
//       );
//       if (success == true) {
//         _cartCtrl.clearCart();
//         state.value           = AgentState.idle;
//         _pendingAddress       = '';
//         _pendingWhatsapp      = '';
//         pendingAddress.value  = '';
//         pendingWhatsapp.value = '';
//         return true;
//       }
//       return false;
//     } catch (e) {
//       print('❌ placeOrder error: $e');
//       return false;
//     }
//   }

//   // ── DETAILED CART SUMMARY (for confirmation) ───────────
//   String _buildDetailedSummary() {
//     final items = _cartCtrl.cartItems;
//     if (items.isEmpty) return '';
//     final lines = items.map((i) =>
//         '${i.product.name} ${i.quantity} عدد، قیمت ${(i.product.price * i.quantity).toStringAsFixed(0)} روپے').toList();
//     final subtotal = _cartCtrl.totalAmount;
//     final delivery = 50;
//     final total    = subtotal + delivery;
//     return '${lines.join("۔ ")}۔ '
//            'سامان کی قیمت ${subtotal.toStringAsFixed(0)} روپے۔ '
//            'ڈیلیوری چارج پچاس روپے۔ '
//            'کل رقم ${total.toStringAsFixed(0)} روپے۔';
//   }

//   // ── PHONE NUMBER EXTRACTOR ─────────────────────────────
//   String _extractPhone(String input) {
//     final digits = input.replaceAll(RegExp(r'[^\d]'), '');
//     if (digits.length >= 10) return digits;

//     final buf    = StringBuffer();
//     final words  = input.trim().split(RegExp(r'[\s،,\-]+'));
//     for (final word in words) {
//       final w = word.toLowerCase().trim();
//       if (w.isEmpty) continue;

//       final d = int.tryParse(w);
//       if (d != null) { buf.write(d); continue; }

//       final mapped = _digitWords[w];
//       if (mapped != null) { buf.write(mapped); continue; }

//       final onlyDigits = w.replaceAll(RegExp(r'[^\d]'), '');
//       if (onlyDigits.isNotEmpty) buf.write(onlyDigits);
//     }

//     final spoken = buf.toString();
//     if (spoken.length >= 10) return spoken;

//     final combined = digits + spoken;
//     if (combined.length >= 10) return combined;

//     return spoken.isNotEmpty ? spoken : digits;
//   }

//   // ── PARSE PRODUCTS ─────────────────────────────────────
//   List<_Item> _parseProducts(String input) {
//     final lower   = input.toLowerCase();
//     final results = <_Item>[];

//     final segments = lower
//         .split(RegExp(r',|،| aur | and | or |پھر| phir | plus '))
//         .map((s) => s.trim())
//         .where((s) => s.length > 1)
//         .toList();

//     for (final seg in segments) {
//       final item = _parseSegment(seg);
//       if (item != null) results.add(item);
//     }

//     if (results.isEmpty) {
//       final item = _parseSegment(lower);
//       if (item != null) results.add(item);
//     }

//     return results;
//   }

//   _Item? _parseSegment(String seg) {
//     if (seg.trim().isEmpty) return null;
//     final tokens  = seg.trim().split(RegExp(r'\s+'));
//     int    qty    = 1;
//     String unit   = 'pcs';
//     bool   qtySet = false;
//     final  name   = <String>[];

//     for (final tok in tokens) {
//       final t = tok.trim();
//       if (t.isEmpty) continue;

//       final d = int.tryParse(t);
//       if (d != null && d > 0 && !qtySet) { qty = d; qtySet = true; continue; }

//       final w = _numWords[t.toLowerCase()];
//       if (w != null && !qtySet) { qty = w; qtySet = true; continue; }

//       final u = _unitMap[t.toLowerCase()];
//       if (u != null) { unit = u; continue; }

//       if (_isFiller(t.toLowerCase())) continue;

//       name.add(t.toLowerCase());
//     }

//     if (name.isEmpty) return null;
//     final n = name.join(' ').trim();
//     if (n.length < 2) return null;
//     return _Item(name: n, qty: qty, unit: unit);
//   }

//   bool _isFiller(String w) => const {
//     'ka','ki','ke','ko','mujhe','chahiye','dena','de','dedo',
//     'lena','lo','please','bhi','se','wala','wali','mein',
//     'the','a','an','some','give','me','i','want','need',
//     'buy','order','karo','hain', 'bhii','aur','and','or',
//   }.contains(w);

//   // ── FIND PRODUCT (6-step fuzzy match) ─────────────────
//   ProductModel? _findProduct(String spoken) {
//     final products = _productCtrl.allProducts;
//     if (products.isEmpty) return null;

//     final s = spoken.toLowerCase().trim();

//     String key = s;
//     for (final entry in _aliases.entries) {
//       if (entry.value.any((a) => s == a || s.contains(a) || a.contains(s))) {
//         key = entry.key;
//         break;
//       }
//     }

//     for (final p in products) {
//       if (p.name.toLowerCase() == key || p.name.toLowerCase() == s) return p;
//     }
//     for (final p in products) {
//       if (p.name.toLowerCase().contains(key)) return p;
//     }
//     for (final p in products) {
//       final first = p.name.toLowerCase().split(' ')[0];
//       if (first.length > 2 && (key.contains(first) || s.contains(first))) return p;
//     }
//     for (final entry in _aliases.entries) {
//       if (entry.value.any((a) => s.contains(a) || a.contains(s))) {
//         for (final p in products) {
//           final pl = p.name.toLowerCase();
//           if (pl.contains(entry.key) || entry.key.contains(pl.split(' ')[0])) return p;
//         }
//       }
//     }
//     final sWords = s.split(' ').where((w) => w.length > 2).toList();
//     for (final p in products) {
//       final pWords = p.name.toLowerCase().split(' ');
//       for (final sw in sWords) {
//         for (final pw in pWords) {
//           if (pw.contains(sw) || sw.contains(pw)) return p;
//         }
//       }
//     }
//     return null;
//   }

//   ProductModel? _findProductInCart(String input) {
//     for (final item in _cartCtrl.cartItems) {
//       final n = item.product.name.toLowerCase();
//       if (input.contains(n) || n.split(' ').any((w) => w.length > 2 && input.contains(w))) {
//         return item.product;
//       }
//     }
//     for (final entry in _aliases.entries) {
//       if (entry.value.any((a) => input.contains(a))) {
//         for (final item in _cartCtrl.cartItems) {
//           if (item.product.name.toLowerCase().contains(entry.key)) return item.product;
//         }
//       }
//     }
//     return null;
//   }

//   CartController  get _cartCtrl  => Get.find<CartController>();
//   OrderController get _orderCtrl => Get.find<OrderController>();
//   ProductController get _productCtrl => Get.find<ProductController>();

//   // Loose match — fine for low-stakes intents (show/clear cart, etc.)
//   bool _any(String text, List<String> kws) => kws.any((k) => text.contains(k));

//   /// Strict, word/phrase-boundary match — required for state-changing
//   /// intents (confirm/cancel/redo) so "order kar" doesn't accidentally
//   /// fire off of "order karo" or vice versa.
//   bool _matchesAny(String text, List<String> phrases) {
//     final t = ' ${text.trim()} ';
//     return phrases.any((p) => t.contains(' ${p.trim()} ') || t.trim() == p.trim());
//   }

//   AgentResponse _res(AgentAction action, String msg) =>
//       AgentResponse(action: action, message: msg, speak: true);

//   @override
//   void onClose() {
//     _tts.stop();
//     super.onClose();
//   }
// }

// class _Item {
//   final String name;
//   final int    qty;
//   final String unit;
//   _Item({required this.name, required this.qty, required this.unit});
// }