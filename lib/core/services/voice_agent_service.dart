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
//   whatsappCollected, confirmOrder,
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

//   // ── TTS SENTENCE QUEUE ────────────────────────────────
//   final _ttsQueue     = <String>[];
//   bool  _ttsRunning   = false;
//   Completer<void>? _speakCompleter;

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
//     // English
//     'zero':0,'one':1,'two':2,'three':3,'four':4,
//     'five':5,'six':6,'seven':7,'eight':8,'nine':9,
//     'oh':0, 'o':0,
//     // Roman Urdu
//     'sifar':0,'ek':1,'aik':1,'do':2,'teen':3,'tin':3,
//     'char':4,'chaar':4,'paanch':5,'panch':5,'chhe':6,
//     'chay':6,'saat':7,'sat':7,'aath':8,'ath':8,'nau':9,'nao':9,
//     // Urdu Unicode digits (STT outputs these when locale is ur-PK)
//     'صفر':0,'ایک':1,'دو':2,'تین':3,'چار':4,
//     'پانچ':5,'چھ':6,'سات':7,'آٹھ':8,'نو':9,
//     // Quantity words (not digits)
//     // 'ek':1,'aek':1,'دو':2,'تین':3,'چار':4,'پانچ':5,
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

//   @override
//   Future<void> onInit() async {
//     super.onInit();
//     await _initTts();
//   }

//   // ── TTS INIT ──────────────────────────────────────────
//   Future<void> _initTts() async {
//     try {
//       await _tts.setLanguage('ur-PK');
//       await _tts.setSpeechRate(0.42);   // slightly slower = clearer
//       await _tts.setVolume(1.0);
//       await _tts.setPitch(1.05);

//       _tts.setStartHandler(() {
//         isSpeaking.value = true;
//       });

//       _tts.setCompletionHandler(() {
//         isSpeaking.value = false;
//         _ttsRunning = false;
//         _speakCompleter?.complete();
//         _speakCompleter = null;
//         _processQueue();  // speak next sentence in queue
//       });

//       _tts.setErrorHandler((msg) {
//         print('TTS error: $msg');
//         isSpeaking.value = false;
//         _ttsRunning = false;
//         _speakCompleter?.complete();
//         _speakCompleter = null;
//         _processQueue();
//       });
//     } catch (e) {
//       print('TTS init error: $e');
//     }
//   }

//   // ── SPEAK — queues sentences so nothing gets cut off ──
//   // Splits on ۔ . \n so each sentence finishes before the next starts.
//   Future<void> speak(String text) async {
//     agentMessage.value = text;

//     // Split into natural pause points
//     final sentences = text
//         .split(RegExp(r'[۔\.\n]'))
//         .map((s) => s.trim())
//         .where((s) => s.isNotEmpty)
//         .toList();

//     _ttsQueue.addAll(sentences);
//     if (!_ttsRunning) _processQueue();

//     // Wait until entire queue is spoken
//     while (_ttsRunning || _ttsQueue.isNotEmpty) {
//       await Future.delayed(const Duration(milliseconds: 100));
//     }
//   }

//   void _processQueue() {
//     if (_ttsQueue.isEmpty) {
//       isSpeaking.value = false;
//       return;
//     }
//     final sentence = _ttsQueue.removeAt(0);
//     _ttsRunning = true;
//     isSpeaking.value = true;
//     _speakCompleter = Completer<void>();
//     _tts.speak(sentence);
//   }

//   Future<void> stopSpeaking() async {
//     _ttsQueue.clear();
//     _ttsRunning = false;
//     await _tts.stop();
//     isSpeaking.value = false;
//     _speakCompleter?.complete();
//     _speakCompleter = null;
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
//       final number = _extractPhone(raw);
//       print('📱 Extracted phone: "$number" from "$raw"');

//       if (number.length >= 10) {
//         _pendingWhatsapp     = number;
//         pendingWhatsapp.value = number;
//         state.value           = AgentState.confirmingOrder;

//         // Build detailed confirmation
//         final summary = _buildDetailedSummary();
//         return _res(AgentAction.whatsappCollected,
//             'نمبر محفوظ ہو گیا: $number۔ '
//             'آپ کا آرڈر یہ ہے۔ $summary '
//             'پتہ: $_pendingAddress۔ '
//             'واٹس ایپ نمبر: $_pendingWhatsapp۔ '
//             'کیا آرڈر دینا ہے؟ ہاں یا نہیں بولیں۔');
//       }

//       // Could not extract — ask again with clear instructions
//       return AgentResponse(
//         action:  AgentAction.askAgain,
//         message: 'نمبر سمجھ نہیں آیا۔ براہ کرم ایک ایک ہندسہ بولیں، جیسے: صفر تین صفر صفر ایک دو تین۔',
//         speak:   true,
//         useEnglishStt: true, // stay on English STT
//       );
//     }

//     // ── Confirming order ───────────────────────────────
//     if (state.value == AgentState.confirmingOrder) {
//       if (_any(lower, _confirmWords)) {
//         return _res(AgentAction.placeOrder, 'آرڈر دیا جا رہا ہے۔ ایک لمحہ۔');
//       }
//       if (_any(lower, _cancelWords)) {
//         state.value = AgentState.idle;
//         return _res(AgentAction.cancelled, 'آرڈر منسوخ کر دیا گیا۔');
//       }
//       // Repeat summary if they say something else
//       final summary = _buildDetailedSummary();
//       return _res(AgentAction.askAgain,
//           'براہ کرم ہاں یا نہیں بولیں۔ آپ کا آرڈر: $summary');
//     }

//     // ── Global cancel ──────────────────────────────────
//     if (_any(lower, _cancelWords) && !_any(lower, _removeWords)) {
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
//   // Handles: "03001234567", "zero three zero zero one...",
//   // "صفر تین صفر صفر ایک..."
//   String _extractPhone(String input) {
//     // 1. Extract raw digits first
//     final digits = input.replaceAll(RegExp(r'[^\d]'), '');
//     if (digits.length >= 10) return digits;

//     // 2. Parse word-by-word (handles Urdu + English digit words)
//     final buf    = StringBuffer();
//     final words  = input.trim().split(RegExp(r'[\s،,\-]+'));
//     for (final word in words) {
//       final w = word.toLowerCase().trim();
//       if (w.isEmpty) continue;

//       // Direct digit
//       final d = int.tryParse(w);
//       if (d != null) { buf.write(d); continue; }

//       // Digit word
//       final mapped = _digitWords[w];
//       if (mapped != null) { buf.write(mapped); continue; }

//       // Multi-digit token (e.g. "0300" spoken as one token)
//       final onlyDigits = w.replaceAll(RegExp(r'[^\d]'), '');
//       if (onlyDigits.isNotEmpty) buf.write(onlyDigits);
//     }

//     final spoken = buf.toString();
//     if (spoken.length >= 10) return spoken;

//     // 3. Combine raw digits + spoken parse
//     final combined = digits + spoken;
//     if (combined.length >= 10) return combined;

//     // 4. Return best effort (caller checks length)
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

//     // Whole-input fallback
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

//       // Digit
//       final d = int.tryParse(t);
//       if (d != null && d > 0 && !qtySet) { qty = d; qtySet = true; continue; }

//       // Word number
//       final w = _numWords[t.toLowerCase()];
//       if (w != null && !qtySet) { qty = w; qtySet = true; continue; }

//       // Unit
//       final u = _unitMap[t.toLowerCase()];
//       if (u != null) { unit = u; continue; }

//       // Filler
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

//     // Resolve alias to canonical English key
//     String key = s;
//     for (final entry in _aliases.entries) {
//       if (entry.value.any((a) => s == a || s.contains(a) || a.contains(s))) {
//         key = entry.key;
//         break;
//       }
//     }

//     // 1 — exact name
//     for (final p in products) {
//       if (p.name.toLowerCase() == key || p.name.toLowerCase() == s) return p;
//     }
//     // 2 — name contains key
//     for (final p in products) {
//       if (p.name.toLowerCase().contains(key)) return p;
//     }
//     // 3 — key contains first word of product
//     for (final p in products) {
//       final first = p.name.toLowerCase().split(' ')[0];
//       if (first.length > 2 && (key.contains(first) || s.contains(first))) return p;
//     }
//     // 4 — alias match against product names
//     for (final entry in _aliases.entries) {
//       if (entry.value.any((a) => s.contains(a) || a.contains(s))) {
//         for (final p in products) {
//           final pl = p.name.toLowerCase();
//           if (pl.contains(entry.key) || entry.key.contains(pl.split(' ')[0])) return p;
//         }
//       }
//     }
//     // 5 — word-by-word partial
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

//   bool _any(String text, List<String> kws) => kws.any((k) => text.contains(k));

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



import 'dart:async';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/cart_controller.dart';
import 'package:grocery_app/controllers/order_controller.dart';
import 'package:grocery_app/controllers/product_controller.dart';
import 'package:grocery_app/core/constants/delevery_constants.dart';
import 'package:grocery_app/core/services/local_db_service.dart';
import 'package:grocery_app/data/models/product_model.dart';
import 'package:grocery_app/data/reposetories/product_repository.dart';

// ════════════════════════════════════════════════════════════
// ENUMS
// ════════════════════════════════════════════════════════════

enum AgentState {
  idle,
  collectingAddress,
  collectingWhatsapp,
  confirmingOrder,
  // Bug 2: user must confirm the resolved product (name + price)
  // before it is added to the cart.
  confirmingProduct,
}

enum AgentAction {
  itemsAdded,
  itemRemoved,
  itemNotFound,
  itemOutOfStock,
  clearCart,
  showCart,
  quantityChanged,
  askAddress,
  addressCollected,
  whatsappCollected,
  confirmOrder,
  placeOrder,
  cancelled,
  cartEmpty,
  askAgain,
  unknown,
  addressChanged,
  whatsappChanged,
  // Bug 2: agent is asking "yehi product chahiye?" — not added yet.
  confirmProduct,
}

class AgentResponse {
  final AgentAction action;
  final String message;
  final List<String> addedItems;
  final List<String> notFound;
  final bool speak;
  /// When true, caller should switch STT locale to en-US
  final bool useEnglishStt;

  AgentResponse({
    required this.action,
    required this.message,
    this.addedItems = const [],
    this.notFound = const [],
    this.speak = true,
    this.useEnglishStt = false,
  });
}

// ════════════════════════════════════════════════════════════
// SERVICE
// ════════════════════════════════════════════════════════════

class VoiceAgentService extends GetxService {
  final FlutterTts _tts = FlutterTts();

  final Rx<AgentState> state = AgentState.idle.obs;
  final RxBool isSpeaking = false.obs;
  final RxString agentMessage = ''.obs;
  final RxString pendingAddress = ''.obs;
  final RxString pendingWhatsapp = ''.obs;

  String _pendingAddress = '';
  String _pendingWhatsapp = '';

  // Pending product confirmation (Bug 2): products resolved
  // from speech are held here and are NOT added to the cart
  // until the user says "haan". Prevents wrong products
  // (e.g. Bake Parlor Rusk Cake instead of Dettol Cool
  // Menthol) from ever reaching the cart unconfirmed.
  final List<_PendingConfirm> _pendingConfirm = [];

  // TTS queue
  final _ttsQueue = <String>[];
  bool _ttsRunning = false;
  Completer<void>? _speakCompleter;

  // Fix 11 — TTS engine binding: on Android the TTS engine is
  // bound asynchronously. Every call made before it is bound
  // fails in logcat with "speak failed: not bound to TTS
  // engine" / "stop failed: not bound to TTS engine" and the
  // user hears nothing. Fix 8 checked the language once but
  // never waited for the engine — Get.put() in main() runs very
  // early, so the engine was usually still unbound. Nothing
  // speaks or stops before _ttsReady is true.
  bool _ttsReady = false;
  bool _ttsInitRunning = false;
  Future<void>? _ttsInitFuture;
  int _ttsInitTries = 0;

  // TTS language actually in use (Bug 1, live test 2026-12-06).
  // 'ur-PK' is tried first; if the phone has no Urdu TTS voice
  // installed, we fall back to 'en-US' and speak Roman Urdu so
  // the English engine can still be understood.
  String _ttsLang = 'ur-PK';

  // ══════════════════════════════════════════════════════════
  // INTENT PHRASES
  // ══════════════════════════════════════════════════════════

  // ── ORDER INTENT ─────────────────────────────────────────
  static const List<String> _orderIntents = [
    // English
    'order', 'checkout', 'proceed', 'place order', 'place it',
    'confirm order', 'finalize', 'done shopping', 'i am done',
    'buy now', 'check out', 'order now', 'finish order',

    // Roman Urdu
    'order karo', 'order krdo', 'order kr do', 'order kr dy',
    'order dena', 'order dena hai', 'order dena hy',
    'order dydo', 'order dy do', 'order dedo',
    'order lagao', 'order laga do',
    'order place karo', 'order place krdo',
    'order karna', 'order karna hai', 'order karna hy',
    'order krna', 'order krna hai', 'order krna hy',
    'order kryn', 'order karain', 'order krein',
    'order do', 'order dy',
    'bhej do', 'bhej dy do', 'bhejdo',
    'bhej den', 'bhej dyn', 'bhej dyn plz',
    'finalize karo', 'finalize krdo',

    // Urdu script
    'آرڈر', 'آرڈر دو', 'آرڈر دیں', 'آرڈر کرو', 'آرڈر کر دو',
    'آرڈر لگاؤ', 'آرڈر دینا ہے', 'آرڈر کرنا ہے', 'آرڈر کریں',
     'ارڈر', 'ارڈر دو', 'ارڈر دیں', 'ارڈر کرو', 'ارڈر کر دو',
    'ارڈر لگاؤ', 'ارڈر دینا ہے', 'ارڈر کرنا ہے', 'ارڈر کریں',
    'بھیج دو', 'بھیج دیں', 'بھیج دینا',
  ];

  // ── CONFIRMATION (strict — no ambiguous verbs) ────────────
  static const List<String> _confirmWords = [
    // English
    'yes', 'yeah', 'yep', 'yup', 'sure', 'ok', 'okay',
    'confirm', 'confirmed', 'correct', 'right',
    'go ahead', 'do it', 'yes please',
    'order it', 'order now', 'place it',

    // Roman Urdu
    'haan', 'han', 'ha', 'ji', 'ji haan', 'ji han',
    'theek', 'theek hai', 'theek hy',
    'thik hai', 'thik hy',
    'bilkul', 'bilkul theek', 'sahi', 'sahi hai', 'sahi hy',
    'zaroor',
    'haan ji', 'han ji', 'theek hai ji',
    'confirm karo', 'confirm krdo',
    'order karo', 'order krdo', 'order krdy',
    'bhej do', 'bhej dyn',

    // Urdu script
    'ہاں', 'جی ہاں', 'جی', 'ٹھیک', 'ٹھیک ہے', 'بالکل',
    'صحیح', 'صحیح ہے', 'ضرور', 'ہاں جی',
    'آرڈر دو', 'آرڈر دیں', 'بھیج دو', 'بھیج دیں',
  ];

  // ── CANCEL ───────────────────────────────────────────────
  static const List<String> _cancelWords = [
    // English
    'cancel', 'no', 'nope', 'stop', 'abort', 'quit',
    'exit', 'close', 'never mind', 'nevermind',
    // Roman Urdu
    'nahi', 'nahin', 'na', 'nai', 'mat karo', 'band karo',
    'rokh do', 'rok do', 'chodo', 'chhor do', 'mansookh',
    // Urdu script
    'نہیں', 'نہ', 'مت کرو', 'بند کرو', 'روک دو', 'چھوڑ دو',
    'منسوخ',
  ];

  // ── REMOVE ITEM ──────────────────────────────────────────
  static const List<String> _removeWords = [
    'remove', 'delete', 'hatao', 'hata do', 'nikalo', 'nikal do',
    'nahi chahiye', 'wapas karo', 'remove karo',
    'ہٹاؤ', 'ہٹا دو', 'نکالو', 'نکال دو', 'نہیں چاہیے',
  ];

  // ── CLEAR CART ───────────────────────────────────────────
  static const List<String> _clearWords = [
    'clear cart', 'clear the cart', 'empty cart',
    'sab hatao', 'sab hata do', 'sab kuch hatao',
    'cart khali karo', 'cart khali krdo', 'cart saaf karo',
    'کارٹ خالی', 'کارٹ خالی کرو', 'سب ہٹا دو',
  ];

  // ── SHOW CART ────────────────────────────────────────────
  static const List<String> _showCartWords = [
    'show cart', 'what is in cart', 'whats in cart',
    'cart dikhao', 'cart batao', 'kya hai cart mein',
    'meri cart', 'cart me kya hai', 'list batao',
    'کارٹ دکھاؤ', 'کارٹ بتاؤ', 'کارٹ میں کیا ہے',
  ];

  // ── CHANGE ADDRESS ───────────────────────────────────────
  static const List<String> _changeAddressWords = [
    // English
    'change address', 'different address', 'new address',
    'address change', 'update address', 'other address',
    // Roman Urdu
    'address badlo', 'address badal do', 'address change karo',
    'address tabdeel karo', 'address tabdil karo',
    'address change krdo', 'address badal dy do',
    'doosra address', 'dusra address', 'alag address',
    'naya address', 'address doosra',
    // Urdu script
    'ایڈریس بدلو', 'ایڈریس تبدیل کرو', 'ایڈریس بدل دو',
    'نیا ایڈریس', 'دوسرا ایڈریس', 'ایڈریس چینج کرو',
  ];

  // ── CHANGE WHATSAPP ──────────────────────────────────────
  static const List<String> _changeWhatsappWords = [
    // English
    'change number', 'change whatsapp', 'change phone',
    'different number', 'new number', 'update number',
    'other number', 'change contact',
    // Roman Urdu
    'number badlo', 'number badal do', 'number change karo',
    'number tabdeel karo', 'number tabdil karo',
    'number change krdo', 'number badal dy do',
    'whatsapp change karo', 'whatsapp badlo',
    'whatsapp badal do', 'whatsapp number change karo',
    'phone number change karo', 'phone badlo',
    'doosra number', 'dusra number',
    'naya number', 'number doosra',
    // Urdu script
    'نمبر بدلو', 'نمبر تبدیل کرو', 'نمبر بدل دو',
    'نیا نمبر', 'دوسرا نمبر', 'نمبر چینج کرو',
    'واٹس ایپ نمبر بدلو', 'واٹس ایپ تبدیل کرو',
  ];

  // ── QUANTITY INCREASE ────────────────────────────────────
  static const List<String> _increaseWords = [
    'add more', 'more', 'increase', 'zyada', 'zyada karo',
    'badha do', 'badhao', 'thoda aur', 'aur dena',
    'مزید', 'زیادہ کرو', 'بڑھا دو', 'اور دو',
  ];

  // ── QUANTITY DECREASE ────────────────────────────────────
  static const List<String> _decreaseWords = [
    'decrease', 'reduce', 'less', 'kam', 'kam karo',
    'ghata do', 'ghatao', 'kam kar do',
    'کم', 'کم کرو', 'گھٹا دو',
  ];

  // ══════════════════════════════════════════════════════════
  // PRODUCT ALIASES
  // ══════════════════════════════════════════════════════════
  static const Map<String, List<String>> _aliases = {
    'chicken': ['chicken', 'murgi', 'murghi', 'چکن', 'مرغی', 'chiken', 'murgh'],
    'mango': ['mango', 'aam', 'آم', 'mangu', 'aamb'],
    'apple': ['apple', 'seb', 'saib', 'سیب'],
    'banana': ['banana', 'kela', 'kaila', 'کیلا'],
    'potato': ['potato', 'aloo', 'alu', 'آلو', 'patato'],
    'tomato': ['tomato', 'tamatar', 'timatar', 'ٹماٹر'],
    'onion': ['onion', 'pyaz', 'piaz', 'پیاز'],
    'milk': ['milk', 'doodh', 'dudh', 'دودھ'],
    'egg': ['egg', 'eggs', 'anda', 'anday', 'انڈا', 'انڈے'],
    'rice': ['rice', 'chawal', 'chaval', 'چاول'],
    'flour': ['flour', 'atta', 'aata', 'آٹا'],
    'oil': ['oil', 'tel', 'تیل'],
    'sugar': ['sugar', 'cheeni', 'chini', 'چینی'],
    'salt': ['salt', 'namak', 'نمک'],
    'ladyfinger': ['ladyfinger', 'bhindi', 'بھنڈی'],
    'carrot': ['carrot', 'gajar', 'گاجر'],
    'spinach': ['spinach', 'palak', 'پالک'],
    'garlic': ['garlic', 'lehsan', 'لہسن'],
    'ginger': ['ginger', 'adrak', 'ادرک'],
    'beef': ['beef', 'گائے کا گوشت'],
    'mutton': ['mutton', 'bakra', 'بکرا', 'gosht', 'گوشت'],
    'fish': ['fish', 'machli', 'مچھلی'],
    'bread': ['bread', 'double roti', 'ڈبل روٹی'],
    'butter': ['butter', 'makhan', 'مکھن'],
    'yogurt': ['yogurt', 'dahi', 'دہی', 'curd'],
    'lemon': ['lemon', 'nimbu', 'لیموں'],
    'cucumber': ['cucumber', 'kheera', 'کھیرا'],
    'cabbage': ['cabbage', 'bandgobhi', 'بند گوبھی'],
    'peas': ['peas', 'matar', 'مٹر'],
    'watermelon': ['watermelon', 'tarbooz', 'تربوز'],
    'orange': ['orange', 'narangi', 'نارنگی', 'santra'],
    'grape': ['grape', 'angoor', 'انگور'],
    'pomegranate': ['pomegranate', 'anar', 'انار'],
    'guava': ['guava', 'amrood', 'امرود'],
    'papaya': ['papaya', 'papita', 'پپیتا'],
    'cream': ['cream', 'malai', 'ملائی'],
    'cheese': ['cheese', 'پنیر', 'paneer'],
    // ── BRANDS (Bug 2, live test 2026-12-06) ───────────────
    // The old map had only ~35 generic foods — no Dettol, soap
    // or menthol at all, so "Dettol Cool Menthol" could never
    // match a brand. STT mishearings of brand names are listed
    // here too (see _sttCorrections).
    'dettol': ['dettol', 'detol', 'dital', 'that all', 'thatol',
      'tetol', 'dead all', 'data all', 'ڈیٹول'],
    'lifebuoy': ['lifebuoy', 'lifeboy', 'life buoy', 'life boy',
      'لائف بوائے'],
    'lux': ['lux', 'لکس'],
    'capri': ['capri', 'کیپری'],
    'safeguard': ['safeguard', 'safe guard', 'سیف گارڈ'],
    'tibbetts': ['tibbetts', 'tibetts', 'tibet', 'ٹبیٹس'],
    'harpic': ['harpic', 'harpick', 'hair pick', 'ہارپک'],
    'shan': ['shan', 'shaan', 'شان'],
    'national': ['national', 'نیشنل'],
    'olper': ["olper's", 'olpers', 'olper', 'اولپرز'],
    'nestle': ['nestle', 'nestlé', 'neslay', 'نیسلے'],
    'sufi': ['sufi', 'صوفی'],
    'dalda': ['dalda', 'ڈالڈا'],
    'pampers': ['pampers', 'پیمپرز'],
    'molfix': ['molfix', 'molfics', 'مولفکس'],
    'canbebe': ['canbebe', 'can bebe', 'کین بیبی'],
    'shield': ['shield', 'شیلڈ'],
    'royal': ['royal', 'رائل'],
    'butterfly': ['butterfly', 'butter fly', 'بٹر فلائی'],
    'sofy': ['sofy', 'sofi', 'سوفی'],
    'stayfree': ['stayfree', 'stay free', 'سٹے فری'],
    'always': ['always', 'آلویز'],
    'dawn': ['dawn', 'ڈان'],
    'surf': ['surf excel', 'surf', 'سرف'],
    'johnson': ["johnson's", 'johnson', 'جانسن'],
    'bonapapa': ['bonapapa', 'bona papa', 'bona', 'بونا پاپا'],
  };

  // STT mishearings → what the user actually meant (Bug 2).
  // Applied before matching: "that all cool menthol" becomes
  // "dettol cool menthol". Phrases first, then single words.
  static const Map<String, String> _sttCorrections = {
    'that all': 'dettol',
    'dead all': 'dettol',
    'data all': 'dettol',
    'thatol': 'dettol',
    'detol': 'dettol',
    'dital': 'dettol',
    'tetol': 'dettol',
    'life boy': 'lifebuoy',
    'lifeboy': 'lifebuoy',
    'life buoy': 'lifebuoy',
    'safe guard': 'safeguard',
    'hair pick': 'harpic',
    'harpick': 'harpic',
    'shaan': 'shan',
    'olpers': "olper's",
    'neslay': 'nestle',
    'can bebe': 'canbebe',
    'butter fly': 'butterfly',
    'stay free': 'stayfree',
    'bona papa': 'bonapapa',
    'surf excel': 'surf',
  };

  // ══════════════════════════════════════════════════════════
  // NUMBER WORDS
  // ══════════════════════════════════════════════════════════
  static const Map<String, int> _numWords = {
    'one': 1, 'ek': 1, 'aik': 1, 'aek': 1, 'ایک': 1,
    'two': 2, 'do': 2, 'dou': 2, 'دو': 2,
    'three': 3, 'teen': 3, 'tin': 3, 'تین': 3,
    'four': 4, 'char': 4, 'chaar': 4, 'چار': 4,
    'five': 5, 'paanch': 5, 'panch': 5, 'پانچ': 5,
    'six': 6, 'chhe': 6, 'chay': 6, 'چھ': 6,
    'seven': 7, 'saat': 7, 'sat': 7, 'سات': 7,
    'eight': 8, 'aath': 8, 'ath': 8, 'آٹھ': 8,
    'nine': 9, 'nau': 9, 'نو': 9,
    'ten': 10, 'das': 10, 'دس': 10,
    'half': 1, 'adha': 1, 'آدھا': 1,
  };

  static const Map<String, int> _digitWords = {
    'zero': 0, 'one': 1, 'two': 2, 'three': 3, 'four': 4,
    'five': 5, 'six': 6, 'seven': 7, 'eight': 8, 'nine': 9,
    'oh': 0, 'o': 0,
    'sifar': 0, 'ek': 1, 'aik': 1, 'do': 2, 'teen': 3, 'tin': 3,
    'char': 4, 'chaar': 4, 'paanch': 5, 'panch': 5, 'chhe': 6,
    'chay': 6, 'saat': 7, 'sat': 7, 'aath': 8, 'ath': 8, 'nau': 9, 'nao': 9,
    'صفر': 0, 'ایک': 1, 'دو': 2, 'تین': 3, 'چار': 4,
    'پانچ': 5, 'چھ': 6, 'سات': 7, 'آٹھ': 8, 'نو': 9,
  };

  // Grouped number words 11-99 (Bug 3, live test 2026-12-06).
  // Users do NOT say phone numbers digit by digit — they say
  // "teen sau sattar" (370), "chautis" (34), "paanch sau
  // tirtalis" (543). The old code only knew single digits 0-9,
  // so "sau", "sattar", "chautis", "tirtalis" were silently
  // dropped and a wrong, shorter number was saved.
  // Roman Urdu + Urdu script + English (STT locale dependent).
  static const Map<String, int> _groupNumWords = {
    // 11-19
    'gyarah': 11, 'barah': 12, 'terah': 13, 'teerah': 13,
    'chaudah': 14, 'pandrah': 15, 'solah': 16, 'satrah': 17,
    'atharah': 18, 'unnees': 19,
    'گیارہ': 11, 'بارہ': 12, 'تیرہ': 13, 'چودہ': 14,
    'پندرہ': 15, 'سولہ': 16, 'سترہ': 17, 'اٹھارہ': 18,
    'انیس': 19,
    'eleven': 11, 'twelve': 12, 'thirteen': 13, 'fourteen': 14,
    'fifteen': 15, 'sixteen': 16, 'seventeen': 17,
    'eighteen': 18, 'nineteen': 19,
    // 20s
    'bees': 20, 'ikkees': 21, 'baees': 22, 'taees': 23,
    'tayees': 23, 'chaubees': 24, 'pachees': 25, 'chhabbees': 26,
    'sattaees': 27, 'atthaees': 28, 'untees': 29,
    'بیس': 20, 'اکیس': 21, 'بائیس': 22, 'تیئیس': 23,
    'چوبیس': 24, 'پچیس': 25, 'چھبیس': 26, 'ستائیس': 27,
    'اٹھائیس': 28, 'انتیس': 29,
    'twenty': 20, 'twenty-one': 21, 'twenty-two': 22,
    'twenty-three': 23, 'twenty-four': 24, 'twenty-five': 25,
    'twenty-six': 26, 'twenty-seven': 27, 'twenty-eight': 28,
    'twenty-nine': 29,
    // 30s
    'tees': 30, 'iktees': 31, 'battees': 32, 'taintees': 33,
    'chautis': 34, 'chauntis': 34, 'paintees': 35, 'chhattees': 36,
    'saintees': 37, 'arthees': 38, 'untalis': 39,
    'تیس': 30, 'اکتیس': 31, 'بتیس': 32, 'تینتیس': 33,
    'چونتیس': 34, 'پینتیس': 35, 'چھتیس': 36, 'سینتیس': 37,
    'اڑتیس': 38, 'انتالیس': 39,
    'thirty': 30, 'thirty-one': 31, 'thirty-two': 32,
    'thirty-three': 33, 'thirty-four': 34, 'thirty-five': 35,
    'thirty-six': 36, 'thirty-seven': 37, 'thirty-eight': 38,
    'thirty-nine': 39,
    // 40s
    'chalees': 40, 'iktalis': 41, 'byalis': 42, 'taintalis': 43,
    'tirtalis': 43, 'tirtaalis': 43, 'tartaalis': 43,
    'chawalis': 44, 'paintalis': 45, 'chhiyalis': 46,
    'saintalis': 47, 'arthalis': 48, 'unchas': 49,
    'چالیس': 40, 'اکتالیس': 41, 'بیالیس': 42, 'تینتالیس': 43,
    'چوالیس': 44, 'پینتالیس': 45, 'چھیالیس': 46,
    'سینتالیس': 47, 'اڑتالیس': 48, 'انچاس': 49,
    'forty': 40, 'forty-one': 41, 'forty-two': 42,
    'forty-three': 43, 'forty-four': 44, 'forty-five': 45,
    'forty-six': 46, 'forty-seven': 47, 'forty-eight': 48,
    'forty-nine': 49,
    // 50s
    'pachaas': 50, 'ikyawan': 51, 'bawan': 52, 'tripan': 53,
    'tirpan': 53, 'chawwan': 54, 'pachpan': 55, 'chhappan': 56,
    'sattavan': 57, 'atthawan': 58, 'unsath': 59,
    'پچاس': 50, 'اکیاون': 51, 'باون': 52, 'ترپن': 53,
    'چون': 54, 'پچپن': 55, 'چھپن': 56, 'ستاون': 57,
    'اٹھاون': 58, 'انسٹھ': 59,
    'fifty': 50, 'fifty-one': 51, 'fifty-two': 52,
    'fifty-three': 53, 'fifty-four': 54, 'fifty-five': 55,
    'fifty-six': 56, 'fifty-seven': 57, 'fifty-eight': 58,
    'fifty-nine': 59,
    // 60s
    'saath': 60, 'iksath': 61, 'basath': 62, 'treshath': 63,
    'tresath': 63, 'chausath': 64, 'painsath': 65, 'chhiyasath': 66,
    'sarsath': 67, 'athsath': 68, 'unhattar': 69,
    'ساٹھ': 60, 'اکسٹھ': 61, 'باسٹھ': 62, 'تریسٹھ': 63,
    'چونسٹھ': 64, 'پینسٹھ': 65, 'چھیاسٹھ': 66, 'سرسٹھ': 67,
    'اڑسٹھ': 68, 'انہتر': 69,
    'sixty': 60, 'sixty-one': 61, 'sixty-two': 62,
    'sixty-three': 63, 'sixty-four': 64, 'sixty-five': 65,
    'sixty-six': 66, 'sixty-seven': 67, 'sixty-eight': 68,
    'sixty-nine': 69,
    // 70s
    'sattar': 70, 'ikhattar': 71, 'bahattar': 72,
    'tihattar': 73, 'tehattar': 73, 'chauhattar': 74, 'pachhattar': 75,
    'chhihattar': 76, 'sathattar': 77, 'athhattar': 78,
    'unassi': 79,
    'ستر': 70, 'اکہتر': 71, 'بہتر': 72, 'تہتر': 73,
    'چوہتر': 74, 'پچھتر': 75, 'چھہتر': 76, 'ستتر': 77,
    'اٹھہتر': 78, 'اناسی': 79,
    'seventy': 70, 'seventy-one': 71, 'seventy-two': 72,
    'seventy-three': 73, 'seventy-four': 74,
    'seventy-five': 75, 'seventy-six': 76,
    'seventy-seven': 77, 'seventy-eight': 78,
    'seventy-nine': 79,
    // 80s
    'assi': 80, 'ikyasi': 81, 'bayasi': 82, 'tirasi': 83,
    'chaurasi': 84, 'pachasi': 85, 'chhiyasi': 86,
    'satasi': 87, 'athasi': 88, 'navasi': 89,
    'اسی': 80, 'اکیاسی': 81, 'بیاسی': 82, 'تراسی': 83,
    'چوراسی': 84, 'پچاسی': 85, 'چھیاسی': 86, 'ستاسی': 87,
    'اٹھاسی': 88, 'نواسی': 89,
    'eighty': 80, 'eighty-one': 81, 'eighty-two': 82,
    'eighty-three': 83, 'eighty-four': 84, 'eighty-five': 85,
    'eighty-six': 86, 'eighty-seven': 87, 'eighty-eight': 88,
    'eighty-nine': 89,
    // 90s
    'nabbe': 90, 'ikyanwe': 91, 'banwe': 92, 'tiranwe': 93,
    'chauranwe': 94, 'pachanwe': 95, 'chhiyanwe': 96,
    'satanwe': 97, 'athanwe': 98, 'unanwe': 99,
    'نوے': 90, 'اکیانوے': 91, 'بانوے': 92, 'ترانوے': 93,
    'چورانوے': 94, 'پچانوے': 95, 'چھیانوے': 96,
    'ستانوے': 97, 'اٹھانوے': 98, 'ننانوے': 99,
    'ninety': 90, 'ninety-one': 91, 'ninety-two': 92,
    'ninety-three': 93, 'ninety-four': 94, 'ninety-five': 95,
    'ninety-six': 96, 'ninety-seven': 97, 'ninety-eight': 98,
    'ninety-nine': 99,
  };

  // "sau" (100) multiplier for grouped numbers: "teen sau
  // sattar" = 3×100 + 70 = 370. STT variants included.
  static const Set<String> _sauWords = {
    'sau', 'so', 'sou', 'hundred', 'سو',
  };

  static const Map<String, String> _unitMap = {
    'kg': 'kg', 'kilo': 'kg', 'kilogram': 'kg', 'kgs': 'kg', 'killo': 'kg',
    'کلو': 'kg', 'کلوگرام': 'kg',
    'gram': 'g', 'grams': 'g', 'gr': 'g', 'grm': 'g', 'گرام': 'g',
    'litre': 'l', 'liter': 'l', 'ltr': 'l', 'لیٹر': 'l',
    'ml': 'ml',
    'dozen': 'dozen', 'darjan': 'dozen', 'درجن': 'dozen',
    'piece': 'pcs', 'pieces': 'pcs', 'pcs': 'pcs', 'عدد': 'pcs',
    'packet': 'pkt', 'pack': 'pkt', 'پیکٹ': 'pkt',
    'half': 'half', 'adha': 'half', 'آدھا': 'half',
    'bundle': 'bndl',
  };

  // ══════════════════════════════════════════════════════════
  // LIFECYCLE
  // ══════════════════════════════════════════════════════════

  @override
  Future<void> onInit() async {
    super.onInit();
    await _initTts();
  }

  /// Waits until the TTS engine is bound, then configures it.
  /// Concurrent callers share one init (Fix 11). Returns fast
  /// when already ready.
  Future<void> _initTts() async {
    if (_ttsReady) return;
    if (_ttsInitRunning) {
      await _ttsInitFuture;
      return;
    }
    _ttsInitRunning = true;
    _ttsInitFuture = _initTtsInner();
    try {
      await _ttsInitFuture;
    } finally {
      _ttsInitRunning = false;
    }
  }

  Future<void> _initTtsInner() async {
    _ttsInitTries++;
    try {
      // Fix 11 — WAIT for the engine to bind. On Android the
      // TTS service binds asynchronously; getEngines /
      // getLanguages come back empty until it is bound, and any
      // speak()/stop() before that fails with "not bound to TTS
      // engine". Retry every 500 ms, up to ~5 s on the first
      // tries (the engine usually binds in well under a second).
      // Later tries do one quick probe only, so a dead engine
      // never makes every speak() wait 5 seconds.
      final maxRounds = _ttsInitTries <= 2 ? 10 : 1;
      var bound = false;
      for (var i = 0; i < maxRounds; i++) {
        try {
          final engines = await _tts.getEngines;
          final langs = await _tts.getLanguages;
          if (engines.isNotEmpty || langs.isNotEmpty) {
            bound = true;
            break;
          }
        } catch (_) {
          // Engine not bound yet — retry below.
        }
        await Future.delayed(const Duration(milliseconds: 500));
      }
      if (!bound) {
        print('TTS engine not bound after retries — '
            'will retry on first speak');
        return;
      }

      // Which voices does this phone actually have? Many phones
      // ship NO Urdu TTS voice at all — setting 'ur-PK' blindly
      // made speak() fail silently and hang forever (Bug 1:
      // the agent never spoke, and auto-listen never resumed
      // because speak()'s while-loop never ended).
      String lang = 'ur-PK';
      try {
        final langs = await _tts.getLanguages;
        final available =
            langs.map((l) => l.toString().toLowerCase()).toList();
        final hasUrduPk =
            available.any((l) => l == 'ur-pk' || l.startsWith('ur-pk'));
        final hasUrdu = available.any((l) => l.startsWith('ur'));
        if (!hasUrduPk && hasUrdu) {
          lang = langs
              .map((l) => l.toString())
              .firstWhere((l) => l.toLowerCase().startsWith('ur'));
        } else if (!hasUrduPk && !hasUrdu) {
          lang = 'en-US';
        }
      } catch (_) {
        // getLanguages failed — keep 'ur-PK'; the speak()
        // watchdog below still guarantees we never hang.
      }
      _ttsLang = lang;
      await _tts.setLanguage(lang);
      // Fix 11 — awaitSpeakCompletion makes _tts.speak() resolve
      // exactly when the sentence finishes, so the chat view
      // knows when to start listening — neither too early (STT
      // hearing our own voice) nor too late.
      await _tts.awaitSpeakCompletion(true);
      // Fix 11 — conversational pacing, like a person talking:
      // rate ~0.50, pitch 1.0, full volume.
      await _tts.setSpeechRate(0.50);
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.0);

      _tts.setStartHandler(() => isSpeaking.value = true);

      _tts.setCompletionHandler(() {
        isSpeaking.value = false;
        _ttsRunning = false;
        _completeSpeak();
        _processQueue();
      });

      _tts.setErrorHandler((msg) {
        print('TTS error: $msg');
        isSpeaking.value = false;
        _ttsRunning = false;
        _completeSpeak();
        _processQueue();
      });

      _ttsReady = true;
    } catch (e) {
      print('TTS init error: $e');
    }
  }

  /// True when the engine is bound and configured. Called at
  /// the start of every speak() — the engine can bind late, so
  /// a speak that arrives before it is ready waits for it
  /// instead of failing with "not bound to TTS engine".
  Future<bool> _ensureTtsReady() async {
    if (_ttsReady) return true;
    await _initTts();
    return _ttsReady;
  }

  /// Completes the pending speak-waiter exactly once. Calling
  /// Completer.complete() twice throws, and the completion and
  /// error handlers can both fire for one sentence.
  void _completeSpeak() {
    if (_speakCompleter != null && !_speakCompleter!.isCompleted) {
      _speakCompleter!.complete();
    }
    _speakCompleter = null;
  }

  // Common Urdu words in the agent's spoken messages, written
  // in Roman Urdu. Used ONLY when the phone has no Urdu TTS
  // voice and we fell back to 'en-US' — the English engine
  // cannot read Urdu script, but it reads Roman Urdu fine.
  // Product names are already English, digits stay digits.
  static const Map<String, String> _romanUrdu = {
    'ہاں': 'haan', 'یہ': 'yeh', 'پروڈکٹ': 'product',
    'دستیاب': 'dastiyab', 'ہے': 'hai', 'کارٹ': 'cart',
    'میں': 'mein', 'شامل': 'shamil', 'کر': 'kar',
    'دیا': 'diya', 'کل': 'kul', 'اشیاء': 'ashya',
    'ہیں': 'hain', 'اور': 'aur', 'کچھ': 'kuchh',
    'چاہیے': 'chahiye', 'یا': 'ya', 'آرڈر': 'order',
    'دینا': 'dena', 'ہو': 'ho', 'تو': 'to', 'بولیں': 'bolein',
    'اسٹاک': 'stock', 'نہیں': 'nahi', 'براہ': 'barah-e',
    'کرم': 'karam', 'دوبارہ': 'dobara', 'کوشش': 'koshish',
    'کریں': 'karein', 'چکن': 'chicken', 'ایک': 'ek',
    'کلو': 'kilo', 'مکھن': 'makhan', 'دو': 'do',
    'پیکٹ': 'packet', 'شکریہ': 'shukriya', 'پتہ': 'pata',
    'محفوظ': 'mehfooz', 'گیا': 'gaya', 'اب': 'ab',
    'اپنا': 'apna', 'واٹس': 'whatsapp', 'ایپ': 'app',
    'نمبر': 'number', 'ہندسے': 'hindse', 'الگ': 'alag',
    'جیسے': 'jaise', 'صفر': 'zero', 'تین': 'teen',
    'چار': 'chaar', 'پانچ': 'paanch', 'چھ': 'chhe',
    'سات': 'saat', 'آپ': 'aap', 'کا': 'ka', 'کی': 'ki',
    'معاف': 'maaf', 'کیجیے': 'keejiye', 'کوئی': 'koi',
    'مسئلہ': 'masla', 'خدا': 'khuda', 'حافظ': 'hafiz',
    'پھر': 'phir', 'ملتے': 'milte', 'ٹھیک': 'theek',
    'خالی': 'khaali', 'پہلے': 'pehle', 'چیزیں': 'cheezein',
    'مکمل': 'mukammal', 'گھر': 'ghar', 'مکان': 'makaan',
    'گلی': 'gali', 'بہاولپور': 'bahawalpur', 'سلام': 'salam',
    'علیکم': 'alaikum', 'گروسری': 'grocery', 'اسسٹنٹ': 'assistant',
    'ہوں': 'hoon', 'جب': 'jab', 'بہت': 'bohat',
    'اچھا': 'achha', 'جا': 'ja', 'رہا': 'raha',
    'لمحہ': 'lamha', 'کامیابی': 'kamyabi', 'سے': 'se',
    'ہم': 'hum', 'جلد': 'jald', 'رابطہ': 'rabta',
    'گے': 'ge', 'قیمت': 'qeemat', 'روپے': 'rupees',
    'ڈیلیوری': 'delivery', 'چارج': 'charge', 'سامان': 'samaan',
    'تعداد': 'tadad', 'گئی': 'gayi', 'نکال': 'nikaal',
    'کون': 'kon', 'سی': 'si', 'چیز': 'cheez',
    'نام': 'naam', 'بتائیں': 'batayein', 'سمجھ': 'samajh',
    'آیا': 'aaya', 'واضح': 'wazeh', 'طور': 'tor',
    'پر': 'par', 'بدلو': 'badlo', 'نیا': 'naya',
    'منسوخ': 'mansookh', 'صحیح': 'sahi', 'جی': 'ji',
    'بالکل': 'bilkul', 'ضرور': 'zaroor', 
    'ان': 'in', 'لیں': 'lein',
    'دیں': 'dein', 'لگاؤ': 'lagao', 'بھیج': 'bhej',
    'نہ': 'na', 'مت': 'mat', 'کرو': 'karo',
    'ہندسہ': 'hindsa', 
  };

  /// Word-by-word Urdu-script → Roman Urdu, for the en-US
  /// fallback only. Unknown words are left as-is.
  String _toRomanUrdu(String text) {
    final out = <String>[];
    for (final raw in text.split(RegExp(r'\s+'))) {
      if (raw.isEmpty) continue;
      // Keep trailing punctuation (۔ . ، , ! ?) attached.
      final m = RegExp(r'^(.*?)([۔\.,!\?،]*)$').firstMatch(raw);
      final word = m?.group(1) ?? raw;
      final punct = m?.group(2) ?? '';
      out.add((_romanUrdu[word] ?? word) + punct);
    }
    return out.join(' ');
  }

  Future<void> speak(String text) async {
    agentMessage.value = text;

    // en-US fallback: speak Roman Urdu, not Urdu script.
    final say = _ttsLang == 'ur-PK' ? text : _toRomanUrdu(text);

    final sentences = say
        .split(RegExp(r'[۔\.\n]'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    if (sentences.isEmpty) return;

    // Fix 11: never queue speech before the engine is bound —
    // queuing it anyway is what logged "speak failed: not bound
    // to TTS engine" on every sentence. If the engine never
    // binds, return quietly (text is still on screen) instead
    // of hanging the conversation.
    if (!await _ensureTtsReady()) {
      print('TTS not ready — skipping speech');
      return;
    }

    _ttsQueue.addAll(sentences);
    if (!_ttsRunning) _processQueue();

    // Watchdog — NEVER hang (Bug 1). Each sentence gets at
    // most 8 seconds; if the engine never fires its completion
    // or error handler (no voice for the language, engine
    // busy), stop the queue and return so the chat view can
    // start listening again.
    final deadline = DateTime.now().add(
      Duration(seconds: sentences.length * 8 + 5),
    );
    while (_ttsRunning || _ttsQueue.isNotEmpty) {
      if (DateTime.now().isAfter(deadline)) {
        await stopSpeaking();
        break;
      }
      await Future.delayed(const Duration(milliseconds: 100));
    }
  }

  void _processQueue() {
    // Never start a second sentence while one is playing — a
    // late completion handler must not overlap the next sentence.
    if (_ttsRunning) return;
    if (_ttsQueue.isEmpty) {
      isSpeaking.value = false;
      _ttsRunning = false;
      return;
    }
    final sentence = _ttsQueue.removeAt(0);
    _ttsRunning = true;
    isSpeaking.value = true;
    _speakCompleter = Completer<void>();
    _speakSentence(sentence);
  }

  /// Speaks one queued sentence. flutter_tts returns 1 on
  /// success; 0 means the engine refused (e.g. no voice for the
  /// language, or "not bound to TTS engine") — in that case no
  /// completion handler will ever fire, so we must not wait for
  /// one. Fix 11: on a refusal, wait 500 ms and retry up to 3
  /// times (the engine may just be finishing its bind), then
  /// drop the sentence and move on — never hang.
  Future<void> _speakSentence(String sentence) async {
    for (var attempt = 0; attempt < 3; attempt++) {
      if (attempt > 0) {
        await Future.delayed(const Duration(milliseconds: 500));
        if (!await _ensureTtsReady()) break;
      }
      try {
        final result = await _tts.speak(sentence);
        if (result == 1) return; // completion handler moves on.
        print('TTS speak refused (result $result, '
            'attempt $attempt) for: $sentence');
      } catch (e) {
        print('TTS speak error (attempt $attempt): $e');
      }
    }
    // All retries failed — drop this sentence, never hang.
    _ttsRunning = false;
    isSpeaking.value = false;
    _completeSpeak();
    _processQueue();
  }

  Future<void> stopSpeaking() async {
    _ttsQueue.clear();
    _ttsRunning = false;
    // Fix 11: never call _tts.stop() before the engine is
    // bound — that is what logs "stop failed: not bound to TTS
    // engine" on every stop. Clearing the queue is enough.
    if (_ttsReady) {
      try {
        await _tts.stop();
      } catch (_) {
        // Engine went away — nothing left to stop.
      }
    }
    isSpeaking.value = false;
    _completeSpeak();
  }

  Future<void> greet() async {
    await speak(
      'السلام علیکم۔ '
      'میں آپ کا گروسری اسسٹنٹ ہوں۔ '
      'آپ بولیں، جیسے چکن ایک کلو، آم دو کلو۔ '
      'جب آرڈر مکمل ہو تو بولیں، آرڈر دینا ہے۔',
    );
  }

  // ══════════════════════════════════════════════════════════
  // MAIN PROCESSOR
  // ══════════════════════════════════════════════════════════

  Future<AgentResponse> processInput(String input) async {
    final raw = input.trim();
    final lower = raw.toLowerCase();
    print('🎤 Input: "$raw" | state: ${state.value}');

    // ════════════════════════════════════════════════════════
    // STATE: collectingAddress
    // ════════════════════════════════════════════════════════
    if (state.value == AgentState.collectingAddress) {
      // User wants to change whatsapp instead
      if (_matchesChangeWhatsapp(lower)) {
        state.value = AgentState.collectingWhatsapp;
        _pendingWhatsapp = '';
        pendingWhatsapp.value = '';
        return AgentResponse(
          action: AgentAction.whatsappChanged,
          message: 'ٹھیک ہے، نیا واٹس ایپ نمبر بولیں۔',
          speak: true,
          useEnglishStt: true,
        );
      }

      // Cancel entire flow
      if (_matchesCancel(lower)) {
        state.value = AgentState.idle;
        return _res(AgentAction.cancelled,
            'آرڈر منسوخ کر دیا گیا۔ ٹھیک ہے، خدا حافظ۔');
      }

      if (raw.length < 8) {
        return _res(AgentAction.askAgain,
            'براہ کرم پورا پتہ بولیں۔ '
            'جیسے، مکان نمبر بارہ، گلی چار، ماڈل ٹاؤن، بہاولپور۔');
      }

      _pendingAddress = raw;
      pendingAddress.value = raw;
      state.value = AgentState.collectingWhatsapp;

      return AgentResponse(
        action: AgentAction.addressCollected,
        message: 'شکریہ، پتہ محفوظ ہو گیا۔ '
            'اب اپنا واٹس ایپ نمبر بولیں۔ '
            'براہ کرم ہندسے الگ الگ بولیں۔ '
            'آپ English یا اردو ہندسے استعمال کر سکتے ہیں۔ '
            'جیسے: zero, three, zero, zero, one, two, three, four, five, six, seven۔ '
            'یا: صفر، تین، صفر، صفر، ایک، دو، تین، چار، پانچ، چھ، سات۔',
        speak: true,
        useEnglishStt: true,
      );
    }

    // ════════════════════════════════════════════════════════
    // STATE: collectingWhatsapp
    // ════════════════════════════════════════════════════════
    if (state.value == AgentState.collectingWhatsapp) {
      // User wants to change address instead
      if (_matchesChangeAddress(lower)) {
        state.value = AgentState.collectingAddress;
        _pendingAddress = '';
        pendingAddress.value = '';
        return AgentResponse(
          action: AgentAction.addressChanged,
          message: 'ٹھیک ہے، نیا پتہ بولیں۔',
          speak: true,
          useEnglishStt: false,
        );
      }

      // Cancel entire flow
      if (_matchesCancel(lower)) {
        state.value = AgentState.idle;
        return _res(AgentAction.cancelled,
            'آرڈر منسوخ کر دیا گیا۔ ٹھیک ہے، خدا حافظ۔');
      }

      final number = _extractPhone(raw);
      print('📱 Extracted phone: "$number" from "$raw"');

      if (number.isNotEmpty) {
        _pendingWhatsapp = number;
        pendingWhatsapp.value = number;
        state.value = AgentState.confirmingOrder;

        final summary = _buildDetailedSummary();
        // Read the number back digit by digit (Bug 3) so the
        // user hears exactly what was saved and can correct it
        // before the order is placed.
        final spokenDigits = number.split('').join('، ');
        return _res(
          AgentAction.whatsappCollected,
          'نمبر محفوظ ہو گیا۔ $spokenDigits۔ '
          'آپ کا آرڈر یہ ہے۔ $summary '
          'پتہ: $_pendingAddress۔ '
          'کیا آرڈر دینا ہے؟ ہاں بولیں۔ '
          'اگر نمبر یا پتہ بدلنا ہے تو بولیں، نمبر بدلو یا پتہ بدلو۔',
        );
      }

      return AgentResponse(
        action: AgentAction.askAgain,
        message: 'نمبر درست نہیں ہے۔ '
            'براہ کرم ایک ایک ہندسہ الگ الگ بولیں۔ '
            'English یا اردو دونوں چلیں گی۔ '
            'جیسے: zero, three, zero, zero, one, two, three, four, five, six, seven۔ '
            'یا: صفر، تین، صفر، صفر، ایک، دو، تین، چار، پانچ، چھ، سات۔',
        speak: true,
        useEnglishStt: true,
      );
    }

    // ════════════════════════════════════════════════════════
    // STATE: confirmingOrder
    // ════════════════════════════════════════════════════════
    if (state.value == AgentState.confirmingOrder) {
      // Change address
      if (_matchesChangeAddress(lower)) {
        state.value = AgentState.collectingAddress;
        _pendingAddress = '';
        pendingAddress.value = '';
        return AgentResponse(
          action: AgentAction.addressChanged,
          message: 'ٹھیک ہے، نیا پتہ بولیں۔',
          speak: true,
          useEnglishStt: false,
        );
      }

      // Change whatsapp
      if (_matchesChangeWhatsapp(lower)) {
        state.value = AgentState.collectingWhatsapp;
        _pendingWhatsapp = '';
        pendingWhatsapp.value = '';
        return AgentResponse(
          action: AgentAction.whatsappChanged,
          message: 'ٹھیک ہے، نیا واٹس ایپ نمبر بولیں۔',
          speak: true,
          useEnglishStt: true,
        );
      }

      // Strict confirm — no ambiguous verbs
      if (_matchesConfirm(lower) || _matchesOrderIntent(lower)) {
        return _res(AgentAction.placeOrder,
            'بہت اچھا، آرڈر دیا جا رہا ہے۔ ایک لمحہ۔');
      }

      // Cancel
      if (_matchesCancel(lower)) {
        state.value = AgentState.idle;
        return _res(AgentAction.cancelled,
            'ٹھیک ہے، آرڈر منسوخ کر دیا گیا۔ خدا حافظ۔');
      }

      // Unclear — repeat
      final summary = _buildDetailedSummary();
      return _res(
        AgentAction.askAgain,
        'براہ کرم واضح طور پر ہاں بولیں۔ '
        'یا نمبر بدلو، یا پتہ بدلو۔ '
        'آپ کا آرڈر: $summary',
      );
    }

    // ════════════════════════════════════════════════════════
    // STATE: confirmingProduct (Bug 2)
    // The agent has named a product + price and asked "yehi
    // chahiye?". NOTHING is in the cart yet. "Haan" adds it,
    // "nahi" drops it, anything else is treated as a new
    // product request (or the question is repeated).
    // ════════════════════════════════════════════════════════
    if (state.value == AgentState.confirmingProduct) {
      if (_matchesConfirm(lower)) {
        final added = <String>[];
        for (final pc in _pendingConfirm) {
          _cartCtrl.addToCart(product: pc.product, quantity: pc.qty);
          added.add('${pc.product.name} ${pc.qty} ${pc.unit}');
        }
        _pendingConfirm.clear();
        state.value = AgentState.idle;
        return AgentResponse(
          action: AgentAction.itemsAdded,
          message: 'ہاں، یہ پروڈکٹ دستیاب ہے۔ '
              '${added.join("، ")} کارٹ میں شامل کر دیا۔ '
              'کل ${_cartCtrl.cartItems.length} اشیاء ہیں۔ '
              'اور کچھ چاہیے؟ یا آرڈر دینا ہو تو بولیں، آرڈر دینا ہے۔',
          addedItems: added,
          speak: true,
        );
      }

      if (_matchesCancel(lower)) {
        _pendingConfirm.clear();
        state.value = AgentState.idle;
        return _res(AgentAction.cancelled,
            'ٹھیک ہے، یہ کارٹ میں نہیں ڈالا۔ کچھ اور چاہیے؟');
      }

      // A different product name — drop the old pending item
      // and resolve the new request instead.
      final parsed = _parseProducts(raw);
      if (parsed.isNotEmpty) {
        _pendingConfirm.clear();
        state.value = AgentState.idle;
        return await _resolveAndAddProducts(parsed);
      }

      // Unclear — repeat the question.
      if (_pendingConfirm.isEmpty) {
        state.value = AgentState.idle;
        return _res(AgentAction.unknown,
            'سمجھ نہیں آیا۔ کچھ اور چاہیے تو نام بولیں۔');
      }
      return _res(
        AgentAction.confirmProduct,
        _pendingConfirmMessage(),
      );
    }

    // ════════════════════════════════════════════════════════
    // GLOBAL INTENTS (idle state)
    // ════════════════════════════════════════════════════════

    // Cancel
    if (_matchesCancel(lower) &&
        !_matchesAny(lower, _removeWords)) {
      state.value = AgentState.idle;
      return _res(AgentAction.cancelled,
          'ٹھیک ہے۔ خدا حافظ۔ پھر ملتے ہیں۔');
    }

    // Change address (idle)
    if (_matchesChangeAddress(lower)) {
      if (_cartCtrl.cartItems.isEmpty) {
        return _res(AgentAction.cartEmpty,
            'کارٹ خالی ہے۔ پہلے کچھ چیزیں شامل کریں۔');
      }
      state.value = AgentState.collectingAddress;
      _pendingAddress = '';
      pendingAddress.value = '';
      return AgentResponse(
        action: AgentAction.addressChanged,
        message: 'ٹھیک ہے، نیا پتہ بولیں۔',
        speak: true,
        useEnglishStt: false,
      );
    }

    // Change whatsapp (idle)
    if (_matchesChangeWhatsapp(lower)) {
      if (_cartCtrl.cartItems.isEmpty) {
        return _res(AgentAction.cartEmpty,
            'کارٹ خالی ہے۔ پہلے کچھ چیزیں شامل کریں۔');
      }
      state.value = AgentState.collectingWhatsapp;
      _pendingWhatsapp = '';
      pendingWhatsapp.value = '';
      return AgentResponse(
        action: AgentAction.whatsappChanged,
        message: 'ٹھیک ہے، نیا واٹس ایپ نمبر بولیں۔',
        speak: true,
        useEnglishStt: true,
      );
    }

    // Clear cart
    if (_matchesAny(lower, _clearWords)) {
      _cartCtrl.clearCart();
      return _res(AgentAction.clearCart,
          'کارٹ خالی کر دی گئی۔ کچھ اور چاہیے؟');
    }

    // Show cart
    if (_matchesAny(lower, _showCartWords)) {
      final s = _buildDetailedSummary();
      return _res(AgentAction.showCart,
          s.isEmpty ? 'کارٹ ابھی خالی ہے۔' : 'آپ کی کارٹ میں یہ ہے۔ $s');
    }

    // Remove item
    if (_matchesAny(lower, _removeWords)) {
      final p = _findProductInCart(lower);
      if (p != null) {
        _cartCtrl.removeItem(p.id);
        return _res(AgentAction.itemRemoved,
            '${p.name} کارٹ سے نکال دیا۔');
      }
      return _res(AgentAction.unknown,
          'کون سی چیز نکالنی ہے؟ نام بتائیں۔');
    }

    // Increase quantity
    if (_matchesAny(lower, _increaseWords)) {
      final p = _findProductInCart(lower);
      if (p != null) {
        _cartCtrl.increaseQuantity(p.id);
        final item = _cartCtrl.cartItems
            .firstWhere((i) => i.product.id == p.id);
        return _res(AgentAction.quantityChanged,
            '${p.name} کی تعداد ${item.quantity} ہو گئی۔');
      }
    }

    // Decrease quantity
    if (_matchesAny(lower, _decreaseWords)) {
      final p = _findProductInCart(lower);
      if (p != null) {
        _cartCtrl.decreaseQuantity(p.id);
        final item = _cartCtrl.cartItems
            .firstWhere((i) => i.product.id == p.id);
        return _res(AgentAction.quantityChanged,
            '${p.name} کی تعداد ${item.quantity} ہو گئی۔');
      }
    }

    // ════════════════════════════════════════════════════════
    // ORDER INTENT — MUST RUN BEFORE PRODUCT PARSING
    // ════════════════════════════════════════════════════════
    if (_matchesOrderIntent(lower)) {
      if (_cartCtrl.cartItems.isEmpty) {
        return _res(AgentAction.cartEmpty,
            'کارٹ خالی ہے۔ پہلے کچھ چیزیں شامل کریں، پھر آرڈر کا کہیں۔');
      }
      state.value = AgentState.collectingAddress;
      _pendingAddress = '';
      _pendingWhatsapp = '';
      pendingAddress.value = '';
      pendingWhatsapp.value = '';
      return _res(AgentAction.askAddress,
          'ٹھیک ہے۔ اپنا مکمل گھر کا پتہ بولیں۔ '
          'جیسے، مکان نمبر بارہ، گلی چار، ماڈل ٹاؤن، بہاولپور۔');
    }

    // ════════════════════════════════════════════════════════
    // PARSE AND ADD PRODUCTS (SERVER-FIRST)
    // ════════════════════════════════════════════════════════
    final parsed = _parseProducts(raw);
    print('📦 Parsed: ${parsed.map((i) => "${i.name} × ${i.qty} ${i.unit}").toList()}');

    if (parsed.isNotEmpty) {
      return await _resolveAndAddProducts(parsed);
    }

    return _res(AgentAction.unknown,
        'سمجھ نہیں آیا۔ آپ بولیں، جیسے چکن ایک کلو، یا آم دو کلو۔ '
        'آرڈر کے لیے بولیں، آرڈر دینا ہے۔');
  }

  // ══════════════════════════════════════════════════════════
  // INTENT MATCHERS
  // ══════════════════════════════════════════════════════════

  bool _matchesConfirm(String text) => _matchesAny(text, _confirmWords);
  bool _matchesCancel(String text) => _matchesAny(text, _cancelWords);

  bool _matchesChangeAddress(String text) {
    if (_matchesAny(text, _changeAddressWords)) return true;
    return _matchesKeywordSet(
      text,
      ['address', 'ایڈریس', 'adress'],
      ['badlo', 'badal', 'tabdeel', 'tabdil', 'change', 'بدلو', 'تبدیل', 'چینج'],
    );
  }

  bool _matchesChangeWhatsapp(String text) {
    if (_matchesAny(text, _changeWhatsappWords)) return true;
    return _matchesKeywordSet(
      text,
      ['number', 'نمبر', 'whatsapp', 'واٹس', 'phone', 'فون'],
      ['badlo', 'badal', 'tabdeel', 'tabdil', 'change', 'بدلو', 'تبدیل', 'چینج'],
    );
  }

  /// Robust order intent detection.
  bool _matchesOrderIntent(String text) {
    final t = text.toLowerCase().trim();

    // 1. Exact phrase (word boundary)
    for (final phrase in _orderIntents) {
      if (_hasPhrase(t, phrase)) return true;
    }

    // 2. Regex-based patterns
    final strongSignals = [
      // Roman Urdu: order + verb
      RegExp(r'\border\b.*\b(karo|kardo|krdo|krdy|dydo|dedo|dena|dena hai|dena hy|do|kryn|karain|karna|karna hai|lagao|bhej|bhejdo|dy do|kr do)\b'),
      RegExp(r'\b(bhej|bhejdo|bhej do|bhej den|bhej dyn)\b'),
      // English
      RegExp(r'\bplace\s+order\b'),
      RegExp(r'\bcheck\s?out\b'),
      RegExp(r'\bproceed\s+to\s+(order|checkout)\b'),
      // Urdu script
      RegExp(r'آرڈر\s*(دو|دیں|دینا|کر|کریں|کرنا|کرو|لگاؤ|بھیج)'),
      RegExp(r'بھیج\s*(دو|دیں|دینا)'),
    ];

    for (final signal in strongSignals) {
      if (signal.hasMatch(t)) return true;
    }

    // 3. Bare keyword
    if (const {'order', 'آرڈر', 'checkout'}.contains(t)) return true;

    return false;
  }

  /// Word-boundary phrase match.
  bool _hasPhrase(String text, String phrase) {
    final p = phrase.toLowerCase().trim();
    if (p.isEmpty) return false;
    if (text == p) return true;
    final pattern = RegExp(r'(^|\s)' + RegExp.escape(p) + r'(\s|$)');
    return pattern.hasMatch(text);
  }

  /// Word-boundary phrase matching against a list.
  bool _matchesAny(String text, List<String> phrases) {
    final normalized = text
        .toLowerCase()
        .replaceAll(RegExp(r'[،,\.\?!]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    for (final phrase in phrases) {
      if (_hasPhrase(normalized, phrase)) return true;
    }
    return false;
  }

  /// True if text contains at least one word from [setA]
  /// AND at least one word from [setB].
  bool _matchesKeywordSet(
    String text,
    List<String> setA,
    List<String> setB,
  ) {
    final t = text.toLowerCase();
    final hasA = setA.any((w) => t.contains(w.toLowerCase()));
    final hasB = setB.any((w) => t.contains(w.toLowerCase()));
    return hasA && hasB;
  }

  // ══════════════════════════════════════════════════════════
  // CACHE-FIRST PRODUCT RESOLUTION (muse branch)
  // ══════════════════════════════════════════════════════════

  // CONFIRM-BEFORE-ADD (Bug 2, live test 2026-12-06). The
  // agent NEVER adds a resolved product straight to the cart:
  // it first says the product's name + price and asks "yehi
  // chahiye?". Only when the user says "haan" (handled in the
  // confirmingProduct state in processInput) is it added.
  // This is the last line of defence against a wrong match —
  // even if matching picks the wrong Dettol variant, the user
  // hears the name and price and can say "nahi".
  Future<AgentResponse> _resolveAndAddProducts(List<_Item> parsed) async {
    final resolved = <_PendingConfirm>[];
    final notFound = <String>[];
    final noStock = <String>[];

    for (final item in parsed) {
      ProductModel? product = await _resolveProduct(item.name);

      if (product == null) {
        notFound.add(item.name);
        continue;
      }

      // Available + in stock, otherwise do not offer it.
      if (!product.isAvailable || product.stock <= 0) {
        noStock.add(product.name);
        continue;
      }

      resolved.add(_PendingConfirm(
        product: product,
        qty: item.qty,
        unit: item.unit,
      ));
    }

    // Nothing to confirm — say what went wrong.
    if (resolved.isEmpty) {
      final buf = StringBuffer();
      if (noStock.isNotEmpty) {
        buf.write('${noStock.join("، ")} اسٹاک میں نہیں ہے۔ ');
      }
      if (notFound.isNotEmpty) {
        buf.write('${notFound.join("، ")} ہمارے پاس دستیاب نہیں۔ ');
      }
      buf.write('براہ کرم دوبارہ کوشش کریں۔ مثلاً چکن ایک کلو، یا مکھن دو پیکٹ۔');
      return AgentResponse(
        action: noStock.isNotEmpty
            ? AgentAction.itemOutOfStock
            : AgentAction.itemNotFound,
        message: buf.toString(),
        notFound: [...notFound, ...noStock],
        speak: true,
      );
    }

    _pendingConfirm
      ..clear()
      ..addAll(resolved);
    state.value = AgentState.confirmingProduct;

    final buf = StringBuffer(_pendingConfirmMessage());
    if (noStock.isNotEmpty) {
      buf.write(' ${noStock.join("، ")} اسٹاک میں نہیں ہے۔');
    }
    if (notFound.isNotEmpty) {
      buf.write(' ${notFound.join("، ")} ہمارے پاس دستیاب نہیں۔');
    }

    return AgentResponse(
      action: AgentAction.confirmProduct,
      message: buf.toString(),
      speak: true,
    );
  }

  /// The "yehi chahiye?" question for the pending products,
  /// with name + quantity + price each. Rebuilt on demand so
  /// the question can be repeated if the user mumbles.
  String _pendingConfirmMessage() {
    if (_pendingConfirm.isEmpty) return '';
    final lines = _pendingConfirm
        .map((pc) =>
            '${pc.product.displayName(false)}، ${pc.qty} ${pc.unit}، '
            'قیمت ${(pc.product.price * pc.qty).toStringAsFixed(0)} روپے')
        .toList();
    return 'یہ ملا ہے۔ ${lines.join("۔ ")}۔ '
        'کیا یہی چاہیے؟ ہاں بولیں تو کارٹ میں ڈال دوں، '
        'نہیں تو نہیں بولیں۔';
  }

  // Search order — cheapest first, so the Appwrite free tier
  // (500K reads/month) is not spent on every spoken word:
  //   1. Local Hive cache (FULL cache, not the 10-item first
  //      page) — English name, Urdu name, aliases. Instant,
  //      no reads, no network wait — this is what keeps the
  //      agent FAST.
  //   2. On a cache miss, Appwrite live search across name /
  //      name_ur / description / description_ur (limit 20-50,
  //      existing searchProducts). Results are merged into the
  //      Hive cache, so the next time the same product is asked
  //      for it is found in step 1.
  //   3. In-memory loaded products (last resort).
  // The full catalogue is NEVER loaded at once: at 3,000-4,000
  // products the cache holds at most 500 recent products (see
  // LocalDbService.mergeSearchResults) and Appwrite is queried
  // paged (max 100 docs per query).
  /// Normalizes text for matching: lower-case, accents
  /// stripped (Nestlé → nestle), Urdu/Arabic punctuation
  /// removed, spaces collapsed. Applied to BOTH the spoken
  /// words and the product names, so 'nestle' matches 'Nestlé'.
  String _normalize(String s) {
    var out = s.toLowerCase();
    const accents = {
      'é': 'e', 'è': 'e', 'ê': 'e', 'á': 'a', 'à': 'a',
      'í': 'i', 'ó': 'o', 'ú': 'u', 'ü': 'u', 'ñ': 'n',
      '’': "'", '‘': "'", '´': "'",
    };
    accents.forEach((k, v) => out = out.replaceAll(k, v));
    out = out.replaceAll(RegExp(r'[۔،,;:\.\?!\(\)\[\]"]'), ' ');
    out = out.replaceAll(RegExp(r'\s+'), ' ').trim();
    return out;
  }

  /// Fixes common STT mishearings of brand names (Bug 2):
  /// "that all cool menthol" → "dettol cool menthol".
  /// Multi-word phrases are replaced first.
  String _applySttCorrections(String s) {
    var out = ' $s ';
    final entries = _sttCorrections.entries.toList()
      ..sort((a, b) => b.key.length.compareTo(a.key.length));
    for (final e in entries) {
      out = out.replaceAll(' ${e.key} ', ' ${e.value} ');
    }
    return out.trim().replaceAll(RegExp(r'\s+'), ' ');
  }

  /// Meaningful words of a spoken request: filler words, units
  /// and quantities are dropped ("mujhe dettol cool menthol
  /// soap chahiye" → [dettol, cool, menthol, soap]).
  List<String> _meaningfulTokens(String normalizedSpoken) {
    const stopwords = {
      'ka', 'ki', 'ke', 'ko', 'mujhe', 'chahiye', 'dena', 'de',
      'dedo', 'lena', 'lo', 'please', 'bhi', 'se', 'wala',
      'wali', 'mein', 'the', 'a', 'an', 'some', 'give', 'me',
      'i', 'want', 'need', 'buy', 'order', 'karo', 'hain',
      'aur', 'and', 'or', 'kg', 'kilo', 'gram', 'grams', 'g',
      'ltr', 'litre', 'liter', 'ml', 'dozen', 'darjan',
      'piece', 'pieces', 'pcs', 'packet', 'pack', 'pkt',
      'half', 'adha', 'bundle', 'bndl', 'عدد', 'کلو',
    };
    return normalizedSpoken
        .split(' ')
        .where((w) => w.length >= 2 && !stopwords.contains(w))
        .toList();
  }

  Future<ProductModel?> _resolveProduct(String spoken) async {
    final s = _normalize(_applySttCorrections(spoken));
    if (s.isEmpty) return null;

    // 1. Alias → canonical English key. Word-boundary match
    // only: the old `s.contains(a)` matched 'oil' inside
    // 'boiled' and similar accidents.
    String key = s;
    for (final entry in _aliases.entries) {
      if (entry.value.any((a) => _hasPhrase(s, _normalize(a)))) {
        key = _normalize(entry.key);
        break;
      }
    }

    // 2. Local Hive cache first — Urdu + English names.
    try {
      final cached = _repo.loadAllFromLocal();
      final fromCache = _matchInList(cached, key, s);
      if (fromCache != null) {
        // A stale cache (older than 6 h) still answers
        // instantly, but the price/stock is re-checked once
        // at order-confirm time (see placeOrder), so an old
        // rate is never charged.
        return fromCache;
      }
    } catch (e) {
      print('⚠️ Cache search failed for "$key": $e');
    }

    // 3. Cache miss → Appwrite live search (4 fields, limit 20-50).
    try {
      final results = await _productCtrl.searchFromAppwrite(key);
      if (results.isNotEmpty) {
        // Cache the results so the next ask is a cache hit.
        await _localDb.mergeSearchResults(results);
        final match = _matchInList(results, key, s);
        if (match != null) return match;
        // BUG 2 FIX: the old code returned `results.first`
        // here — ANY unrelated result (e.g. Bake Parlor Rusk
        // Cake for "Dettol Cool Menthol") was blindly added
        // to the cart. No strong match → null, and the agent
        // says the product was not found instead.
      }
    } catch (e) {
      print('⚠️ Server search failed for "$key": $e');
    }

    // 4. Last resort: in-memory loaded products.
    return _matchInList(_productCtrl.allProducts, key, s);
  }

  /// Scores products against the spoken words and returns the
  /// best STRONG match, or null. A product matches only when:
  ///   • its name equals the spoken text, or contains the whole
  ///     spoken phrase, or
  ///   • at least 2 meaningful tokens match (brand + variant,
  ///     e.g. "cool" + "menthol"), or
  ///   • exactly 1 token matches AND that token is a canonical
  ///     alias key (e.g. "aam" → mango, "dettol").
  /// One small token alone ("cake", "cool") NEVER matches —
  /// that is how "Dettol Cool Menthol" used to become a rusk
  /// cake. Shared by the cache step, the server step and the
  /// in-memory fallback so all three rank matches the same way.
  ProductModel? _matchInList(
    List<ProductModel> products,
    String key,
    String spoken,
  ) {
    if (products.isEmpty) return null;
    final normSpoken = _normalize(spoken);
    final normKey = _normalize(key);
    if (normSpoken.isEmpty) return null;

    // Tokens to score: spoken words + the canonical alias key
    // ("aam" alone must still find Mango via key "mango").
    final tokens = _meaningfulTokens(normSpoken);
    if (!tokens.contains(normKey) && normKey.length >= 2) {
      tokens.add(normKey);
    }
    if (tokens.isEmpty) return null;

    ProductModel? best;
    var bestScore = 0;
    var bestMatched = <String>[];
    for (final p in products) {
      final name = _normalize(p.name);
      final nameUr = _normalize(p.nameUr);
      final brand = _normalize(p.brand);
      if (name == normSpoken || nameUr == normSpoken) return p;
      if (name == normKey) return p;
      // Whole-phrase contained in the name — MULTI-WORD only:
      // "dettol cool menthol" inside "Dettol Cool Menthol Soap".
      // A single word ("cake") must NOT match this way, or the
      // 2-token rule below would be meaningless.
      if (normSpoken.contains(' ') &&
          normSpoken.length >= 4 &&
          name.contains(normSpoken)) {
        return p;
      }
      final hay = '$name $nameUr $brand'.split(' ').toSet();
      final matched = <String>[];
      for (final t in tokens) {
        if (hay.contains(t)) matched.add(t);
      }
      if (matched.length > bestScore) {
        bestScore = matched.length;
        best = p;
        bestMatched = matched;
      }
    }
    if (best == null) return null;
    if (bestScore >= 2) return best;
    if (bestScore == 1 &&
        bestMatched.isNotEmpty &&
        _aliases.containsKey(bestMatched.first)) {
      return best;
    }
    return null;
  }

  // ══════════════════════════════════════════════════════════
  // PLACE ORDER
  // ══════════════════════════════════════════════════════════

  Future<bool> placeOrder() async {
    orderBlockMessage = '';
    final cart = _cartCtrl.cartItems;
    if (cart.isEmpty ||
        _pendingAddress.isEmpty ||
        _pendingWhatsapp.isEmpty) {
      return false;
    }

    // Fresh price/stock check (muse branch): ONE Appwrite query
    // for the whole cart (getProductsByIds, max 100) just before
    // placing the order, so a stale cached price is never
    // charged and an out-of-stock item never gets ordered. If
    // the server cannot be reached, the order still goes
    // through with the cached prices — offline must not block
    // ordering.
    try {
      final fresh = await _repo.getProductsByIds(
        cart.map((i) => i.product.id).toList(),
      );
      if (fresh.isNotEmpty) {
        final byId = {for (final p in fresh) p.id: p};
        final problems = <String>[];
        for (final item in List.of(cart)) {
          final p = byId[item.product.id];
          if (p == null) continue; // no fresh data: trust cache
          if (!p.isAvailable || p.stock <= 0) {
            problems.add('${p.displayName(false)} اسٹاک میں نہیں ہے');
          } else if (p.stock < item.quantity) {
            problems.add(
                '${p.displayName(false)} صرف ${p.stock} دستیاب ہے');
          } else if (p.price != item.product.price) {
            // Price changed since it was added to the cart.
            // Remove + re-add with the fresh price so the order
            // charges the current rate (CartModel.product is final).
            _cartCtrl.removeItem(item.product.id);
            _cartCtrl.addToCart(product: p, quantity: item.quantity);
          }
        }
        if (problems.isNotEmpty) {
          orderBlockMessage =
              '${problems.join("، ")}۔ براہ کرم کارٹ دیکھ کر دوبارہ کوشش کریں۔';
          return false;
        }
      }
    } catch (e) {
      print('⚠️ Fresh price/stock check failed: $e');
      // Offline / server error: proceed with cached prices.
    }

    try {
      final success = await _orderCtrl.placeOrder(
        items: cart,
        totalAmount: _cartCtrl.totalAmount + DeliveryConstants.calculate(_cartCtrl.totalAmount),
        address: _pendingAddress,
        whatsapp: _pendingWhatsapp,
      );
      if (success == true) {
        _cartCtrl.clearCart();
        state.value = AgentState.idle;
        _pendingAddress = '';
        _pendingWhatsapp = '';
        pendingAddress.value = '';
        pendingWhatsapp.value = '';
        return true;
      }
      return false;
    } catch (e) {
      print('❌ placeOrder error: $e');
      return false;
    }
  }

  // ══════════════════════════════════════════════════════════
  // HELPERS
  // ══════════════════════════════════════════════════════════

  String _buildDetailedSummary() {
    final items = _cartCtrl.cartItems;
    if (items.isEmpty) return '';
    final lines = items
        .map((i) =>
            '${i.product.name} ${i.quantity} عدد، '
            'قیمت ${(i.product.price * i.quantity).toStringAsFixed(0)} روپے')
        .toList();
    final subtotal = _cartCtrl.totalAmount;
    final delivery = DeliveryConstants.calculate(subtotal);
    final total = subtotal + delivery;
    return '${lines.join("۔ ")}۔ '
    'سامان کی قیمت ${subtotal.toStringAsFixed(0)} روپے۔ '
    'ڈیلیوری چارج ${delivery.toStringAsFixed(0)} روپے۔ '
    'کل رقم ${total.toStringAsFixed(0)} روپے۔';
  }

  /// Extract phone from English/Roman-Urdu/Urdu-digit input.
  /// Handles BOTH styles (Bug 3):
  ///   • digit by digit: "zero three zero zero ..." → 0300...
  ///   • grouped: "zero teen sau sattar chautis paanch sau
  ///     tirtalis" → 0 + 370 + 34 + 543 = 037034543.
  /// A "chunk" is one number 0-999 spoken as [digit] + "sau"
  /// + [tens] + [ones]. A new tens/ones value after a complete
  /// chunk starts the next chunk. Returns validated 11-digit
  /// Pakistani number or empty string.
  String _extractPhone(String input) {
    final digits = input.replaceAll(RegExp(r'[^\d]'), '');
    final buf = StringBuffer();
    final words = input.trim().split(RegExp(r'[\s،,\-]+'));

    // Current chunk (one number 0-999).
    int chunk = 0;
    bool chunkStarted = false;
    bool hasHundreds = false;
    bool hasTens = false;
    bool hasOnes = false;

    void flushChunk() {
      if (!chunkStarted) return;
      buf.write(chunk);
      chunk = 0;
      chunkStarted = false;
      hasHundreds = false;
      hasTens = false;
      hasOnes = false;
    }

    // Add a single digit (0-9) to the current chunk, or start
    // a new chunk if the current one already has its ones.
    void addDigit(int d) {
      if (!chunkStarted) {
        chunk = d;
        chunkStarted = true;
        hasOnes = true;
      } else if (hasHundreds && !hasTens && !hasOnes) {
        // "teen sau paanch" = 305
        chunk += d;
        hasOnes = true;
      } else if (hasTens && !hasOnes) {
        // "sattar char" = 74
        chunk += d;
        hasOnes = true;
      } else {
        flushChunk();
        chunk = d;
        chunkStarted = true;
        hasOnes = true;
      }
    }

    // Add a grouped value 11-99 to the current chunk.
    void addGroup(int g) {
      final exactTen = g % 10 == 0;
      if (!chunkStarted) {
        chunk = g;
        chunkStarted = true;
        hasTens = true;
        hasOnes = !exactTen;
      } else if (hasHundreds && !hasTens) {
        // "paanch sau tirtalis" = 543
        chunk += g;
        hasTens = true;
        hasOnes = !exactTen;
      } else {
        flushChunk();
        chunk = g;
        chunkStarted = true;
        hasTens = true;
        hasOnes = !exactTen;
      }
    }

    for (int i = 0; i < words.length; i++) {
      final w = words[i].toLowerCase().trim();
      if (w.isEmpty) continue;

      // "double 5" → "55", "triple 7" → "777"
      if (w == 'double' || w == 'triple') {
        final repeat = w == 'double' ? 2 : 3;
        if (i + 1 < words.length) {
          final next = words[i + 1].toLowerCase().trim();
          final d = int.tryParse(next) ?? _digitWords[next];
          if (d != null && d >= 0) {
            flushChunk();
            buf.write(d.toString() * repeat);
            i++;
            continue;
          }
        }
      }

      // "sau" / "hundred" multiplier: "teen sau" = 3 × 100.
      if (_sauWords.contains(w)) {
        if (!chunkStarted) {
          chunk = 100;
          chunkStarted = true;
          hasHundreds = true;
        } else if (!hasHundreds && !hasTens) {
          chunk = chunk * 100;
          hasHundreds = true;
          hasOnes = false;
        } else {
          flushChunk();
          chunk = 100;
          chunkStarted = true;
          hasHundreds = true;
        }
        continue;
      }

      // Grouped 11-99 ("sattar", "chautis", "tirtalis", ...).
      final grouped = _groupNumWords[w];
      if (grouped != null) {
        addGroup(grouped);
        continue;
      }

      // Raw digits written as one token ("370", "0300...").
      // Write the TOKEN, not the parsed int — int drops a
      // leading zero ("0300" would become "300").
      final d = int.tryParse(w);
      if (d != null) {
        flushChunk();
        buf.write(w);
        continue;
      }

      // Single digit word ("zero", "teen", "صفر", ...).
      final mapped = _digitWords[w];
      if (mapped != null && mapped >= 0) {
        addDigit(mapped);
        continue;
      }

      final onlyDigits = w.replaceAll(RegExp(r'[^\d]'), '');
      if (onlyDigits.isNotEmpty) {
        flushChunk();
        buf.write(onlyDigits);
      }
    }
    flushChunk();

    var spoken = buf.toString();

    // Merge with any raw digits if we didn't get enough
    if (spoken.length < 10 && digits.isNotEmpty) {
      spoken = digits + spoken;
    }

    return _validatePhone(spoken);
  }

  /// Normalize and validate a Pakistani mobile number.
  /// Returns 11-digit format (03XXXXXXXXX) or empty string if invalid.
  String _validatePhone(String raw) {
    var s = raw.replaceAll(RegExp(r'[^\d]'), '');
    if (s.isEmpty) return '';

    // +92 3XXXXXXXXX (13 digits, with leading 9)
    if (s.startsWith('92') && s.length >= 12) {
      s = '0' + s.substring(2);
    }
    // 3XXXXXXXXX (10 digits, missing leading 0)
    else if (s.startsWith('3') && s.length == 10) {
      s = '0' + s;
    }

    // Try to find a valid 03XXXXXXXXX pattern in the string
    final match = RegExp(r'03\d{9}').firstMatch(s);
    if (match != null) return match.group(0)!;

    // Not found — try last 11 digits if they look valid
    if (s.length > 11) {
      final tail = s.substring(s.length - 11);
      if (tail.startsWith('03')) return tail;
    }

    // Single clean 11-digit case
    if (s.length == 11 && s.startsWith('03')) return s;

    // 12 digits (probably country code without + )  → try 92 prefix
    if (s.length == 12 && s.startsWith('92')) {
      final converted = '0' + s.substring(2);
      if (converted.startsWith('03')) return converted;
    }

    return ''; // Invalid
  }

  List<_Item> _parseProducts(String input) {
    final lower = input.toLowerCase();
    final results = <_Item>[];

    final segments = lower
        .split(RegExp(r',|،| aur | and | or | phir | plus '))
        .map((s) => s.trim())
        .where((s) => s.length > 1)
        .toList();

    for (final seg in segments) {
      final item = _parseSegment(seg);
      if (item != null) results.add(item);
    }

    if (results.isEmpty) {
      final item = _parseSegment(lower);
      if (item != null) results.add(item);
    }

    return results;
  }

  _Item? _parseSegment(String seg) {
    if (seg.trim().isEmpty) return null;

    // Reject segments that are purely intent phrases
    if (_isIntentPhrase(seg)) return null;

    final tokens = seg.trim().split(RegExp(r'\s+'));
    int qty = 1;
    String unit = 'pcs';
    bool qtySet = false;
    final name = <String>[];

    for (final tok in tokens) {
      final t = tok.trim();
      if (t.isEmpty) continue;

      final d = int.tryParse(t);
      if (d != null && d > 0 && !qtySet) {
        qty = d;
        qtySet = true;
        continue;
      }

      final w = _numWords[t.toLowerCase()];
      if (w != null && !qtySet) {
        qty = w;
        qtySet = true;
        continue;
      }

      final u = _unitMap[t.toLowerCase()];
      if (u != null) {
        unit = u;
        continue;
      }

      if (_isFiller(t.toLowerCase())) continue;

      name.add(t.toLowerCase());
    }

    if (name.isEmpty) return null;
    final n = name.join(' ').trim();
    if (n.length < 2) return null;
    return _Item(name: n, qty: qty, unit: unit);
  }

  /// Detect if a segment is purely an intent phrase (not a product).
  bool _isIntentPhrase(String seg) {
    final s = seg.toLowerCase().trim();

    // Bare keywords
    if (const {'order', 'آرڈر', 'checkout'}.contains(s)) return true;

    // Order/آرڈر + verb
    if ((s.contains('order') || s.contains('آرڈر')) &&
        const [
          'karo', 'krdo', 'kr', 'dena', 'dydo', 'de', 'do',
          'hai', 'hy', 'kryn', 'karain', 'lagao', 'bhej',
          'کرو', 'دو', 'دیں', 'کر', 'لگاؤ', 'بھیج'
        ].any((v) => s.contains(v))) {
      return true;
    }

    // Bhej do alone
    if (const {
      'bhej do', 'bhej dyn', 'bhejdo',
      'بھیج دو', 'بھیج دیں', 'بھیج دینا'
    }.contains(s)) {
      return true;
    }

    return false;
  }

  bool _isFiller(String w) => const {
        'ka', 'ki', 'ke', 'ko', 'mujhe', 'chahiye', 'dena', 'de', 'dedo',
        'lena', 'lo', 'please', 'bhi', 'se', 'wala', 'wali', 'mein',
        'the', 'a', 'an', 'some', 'give', 'me', 'i', 'want', 'need',
        'buy', 'order', 'karo', 'hain', 'bhii', 'aur', 'and', 'or',
        'کر', 'کی', 'کا', 'کو', 'مجھے', 'چاہیے', 'دو', 'دیں', 'لینا', 'لو',
        'براہ', 'کرم', 'پلیز',
      }.contains(w);

  ProductModel? _findProductInCart(String input) {
    for (final item in _cartCtrl.cartItems) {
      final n = item.product.name.toLowerCase();
      if (input.contains(n) ||
          n.split(' ').any((w) => w.length > 2 && input.contains(w))) {
        return item.product;
      }
    }
    for (final entry in _aliases.entries) {
      if (entry.value.any((a) => input.contains(a))) {
        for (final item in _cartCtrl.cartItems) {
          if (item.product.name.toLowerCase().contains(entry.key)) {
            return item.product;
          }
        }
      }
    }
    return null;
  }

  CartController get _cartCtrl => Get.find<CartController>();
  OrderController get _orderCtrl => Get.find<OrderController>();
  ProductController get _productCtrl => Get.find<ProductController>();
  ProductRepository get _repo => Get.find<ProductRepository>();
  LocalDbService get _localDb => Get.find<LocalDbService>();

  /// Set by placeOrder() when the fresh price/stock check blocks
  /// the order, so the chat view can tell the user why instead
  /// of a generic "order nahi ho saka". Empty when the last
  /// order went through (or was never attempted).
  String orderBlockMessage = '';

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
  final int qty;
  final String unit;
  _Item({required this.name, required this.qty, required this.unit});
}

/// A product resolved from speech, waiting for the user to
/// confirm it by name + price before it goes into the cart
/// (Bug 2).
class _PendingConfirm {
  final ProductModel product;
  final int qty;
  final String unit;
  _PendingConfirm({
    required this.product,
    required this.qty,
    required this.unit,
  });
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