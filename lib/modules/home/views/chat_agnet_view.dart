// // lib/modules/voice_agent/voice_agent_view.dart
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:speech_to_text/speech_to_text.dart';
// import 'package:speech_to_text/speech_recognition_result.dart';
// import 'package:grocery_app/controllers/cart_controller.dart';
// import 'package:grocery_app/controllers/order_controller.dart';
// import 'package:grocery_app/core/services/voice_agent_service.dart';

// class VoiceAgentView extends StatefulWidget {
//   const VoiceAgentView({super.key});

//   @override
//   State<VoiceAgentView> createState() => _VoiceAgentViewState();
// }

// class _VoiceAgentViewState extends State<VoiceAgentView>
//     with TickerProviderStateMixin {
//   final _agent = Get.find<VoiceAgentService>();
//   final _speech = SpeechToText();
//   final _scrollCtrl = ScrollController();
//   final _messages = <_Message>[];

//   bool _speechReady = false;
//   bool _isListening = false;
//   bool _processing = false;
//   bool _isAutoListening = false;
//   bool _isMicPermissionGranted = false;

//   late AnimationController _pulseCtrl;
//   late Animation<double> _pulseAnim;
//   late AnimationController _waveCtrl;

//   @override
//   void initState() {
//     super.initState();

//     _pulseCtrl = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 1000),
//     )..repeat(reverse: true);

//     _pulseAnim = Tween(begin: 0.85, end: 1.0).animate(
//       CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
//     );

//     _waveCtrl = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 600),
//     )..repeat(reverse: true);

//     _initSpeech();
//     _addAgentMessage(
//       'السلام علیکم! 👋\n'
//       'میں آپ کا آرڈر لینے کے لیے حاضر ہوں۔\n\n'
//       'مائیک کا بٹن دبائیں اور بولیں:\n'
//       '"مثلاً چکن ایک کلو، آم دو کلو"\n\n'
//       // 'یا انگریزی میں:\n'
//       // '"chicken 1 kg, mango 2 kg"',
//     );
    
//     // Greet after a short delay
//     Future.delayed(const Duration(milliseconds: 500), () {
//       _agent.greet();
//     });
//   }

//   Future<void> _initSpeech() async {
//     try {
//       _speechReady = await _speech.initialize(
//         onError: (e) {
//           setState(() {
//             _isListening = false;
//             _isAutoListening = false;
//           });
//           print('Speech error: $e');
//           _addAgentMessage('مائیک میں مسئلہ ہے۔ براہ کرم اجازت دیں اور دوبارہ کوشش کریں۔');
//         },
//         onStatus: (s) {
//           print('Speech status: $s');
//           if (s == 'done' || s == 'notListening') {
//             setState(() {
//               _isListening = false;
//               _isAutoListening = false;
//             });
//           }
//         },
//       );
      
//       setState(() {
//         _isMicPermissionGranted = _speechReady;
//       });
      
//       if (!_speechReady) {
//         _addAgentMessage('مائیک کی اجازت درکار ہے۔ براہ کرم سیٹنگز میں جائیں اور اجازت دیں۔');
//       }
//     } catch (e) {
//       print('Speech init error: $e');
//       setState(() {
//         _speechReady = false;
//         _isMicPermissionGranted = false;
//       });
//     }
//   }

//   Future<void> _toggleListen() async {
//     // If agent is speaking, stop it
//     if (_agent.isSpeaking.value) {
//       await _agent.stopSpeaking();
//       return;
//     }

//     // If already listening, stop
//     if (_isListening) {
//       await _speech.stop();
//       setState(() {
//         _isListening = false;
//         _isAutoListening = false;
//       });
//       return;
//     }

//     // Initialize speech if not ready
//     if (!_speechReady) {
//       await _initSpeech();
//       if (!_speechReady) {
//         _addAgentMessage('مائیک فعال نہیں ہو سکا۔ براہ کرم اجازت دیں۔');
//         return;
//       }
//     }

//     // Start listening
//     setState(() {
//       _isListening = true;
//       _isAutoListening = false;
//     });

//     try {
//       await _speech.listen(
//         onResult: _onResult,
//         listenFor: const Duration(seconds: 15),
//         pauseFor: const Duration(seconds: 3),
//         partialResults: true,
//         localeId: 'ur-PK',
//         cancelOnError: true,
//         onSoundLevelChange: (level) {
//           // Optional: handle sound level changes
//         },
//       );
//     } catch (e) {
//       print('Listen error: $e');
//       setState(() {
//         _isListening = false;
//       });
//       _addAgentMessage('سننے میں مسئلہ ہوا۔ دوبارہ کوشش کریں۔');
//     }
//   }

//   void _onResult(SpeechRecognitionResult result) {
//     print('Speech result: ${result.recognizedWords} (final: ${result.finalResult})');
    
//     if (result.finalResult) {
//       final text = result.recognizedWords.trim();
//       if (text.isNotEmpty) {
//         setState(() {
//           _isListening = false;
//           _isAutoListening = false;
//         });
//         _addUserMessage(text);
//         _processInput(text);
//       } else {
//         // Empty result, restart listening
//         setState(() {
//           _isListening = false;
//         });
//         if (!_processing) {
//           Future.delayed(const Duration(milliseconds: 500), () {
//             if (mounted && !_isListening && !_processing) {
//               _toggleListen();
//             }
//           });
//         }
//       }
//     }
//   }

//   Future<void> _processInput(String text) async {
//     setState(() => _processing = true);

//     try {
//       final response = await _agent.processInput(text);

//       setState(() => _processing = false);
//       _addAgentMessage(response.message);

//       // Speak the response if needed
//       if (response.speak) {
//         await _agent.speak(response.message);
//       }

//       // Handle special actions
//       switch (response.action) {
//         case AgentAction.placeOrder:
//           await _placeOrder();
//           break;
//         case AgentAction.cancelled:
//           await Future.delayed(const Duration(seconds: 2));
//           if (mounted) Navigator.pop(context);
//           break;
//         case AgentAction.askAddress:
//         case AgentAction.addressCollected:
//         case AgentAction.askWhatsapp:
//         case AgentAction.whatsappCollected:
//           // Auto-start listening for these actions
//           await Future.delayed(const Duration(seconds: 2));
//           if (mounted && !_isListening && !_processing) {
//             _isAutoListening = true;
//             _toggleListen();
//           }
//           break;
//         default:
//           // Auto-listen after agent speaks for continuous flow
//           if (response.action != AgentAction.unknown &&
//               response.action != AgentAction.cancelled &&
//               response.action != AgentAction.placeOrder) {
//             await Future.delayed(const Duration(seconds: 3));
//             if (mounted && !_isListening && !_processing) {
//               _isAutoListening = true;
//               _toggleListen();
//             }
//           }
//       }
//     } catch (e) {
//       print('Error processing input: $e');
//       setState(() => _processing = false);
//       _addAgentMessage('معاف کیجیے، کوئی مسئلہ ہو گیا۔ دوبارہ کوشش کریں۔');
//       await _agent.speak('معاف کیجیے، کوئی مسئلہ ہو گیا۔ دوبارہ کوشش کریں۔');
//     }
//   }

//   Future<void> _placeOrder() async {
//     final cartCtrl = Get.find<CartController>();
//     final orderCtrl = Get.find<OrderController>();

//     if (cartCtrl.cartItems.isEmpty) {
//       _addAgentMessage('کارٹ خالی ہے، آرڈر نہیں دیا جا سکتا');
//       await _agent.speak('کارٹ خالی ہے، آرڈر نہیں دیا جا سکتا');
//       return;
//     }

//     final address = _agent.pendingAddress.value;
//     final whatsapp = _agent.pendingWhatsapp.value;

//     if (address.isEmpty) {
//       _addAgentMessage('براہ کرم پہلے اپنا پتہ بتائیں');
//       await _agent.speak('براہ کرم پہلے اپنا پتہ بتائیں');
//       _agent.state.value = AgentState.collectingAddress;
//       await Future.delayed(const Duration(seconds: 2));
//       if (mounted) _toggleListen();
//       return;
//     }

//     if (whatsapp.isEmpty) {
//       _addAgentMessage('براہ کرم اپنا واٹس ایپ نمبر بتائیں');
//       await _agent.speak('براہ کرم اپنا واٹس ایپ نمبر بتائیں');
//       _agent.state.value = AgentState.collectingWhatsapp;
//       await Future.delayed(const Duration(seconds: 2));
//       if (mounted) _toggleListen();
//       return;
//     }

//     _addAgentMessage('آرڈر دیا جا رہا ہے...');
//     await _agent.speak('آرڈر دیا جا رہا ہے');

//     try {
//       final success = await orderCtrl.placeOrder(
//         items: cartCtrl.cartItems,
//         totalAmount: cartCtrl.totalAmount + 50,
//         address: address,
//         whatsapp: whatsapp,
//       );

//       if (success) {
//         cartCtrl.clearCart();
//         _agent.pendingAddress.value = '';
//         _agent.pendingWhatsapp.value = '';
//         _agent.state.value = AgentState.idle;

//         final successMsg = '✅ آرڈر کامیابی سے دے دیا گیا!\n'
//             'ہم جلد آپ سے واٹس ایپ پر رابطہ کریں گے۔\n'
//             'شکریہ! 🎉';
//         _addAgentMessage(successMsg);
//         await _agent.speak('آرڈر کامیابی سے دے دیا گیا۔ شکریہ!');

//         await Future.delayed(const Duration(seconds: 3));
//         if (mounted) Navigator.pop(context);
//       } else {
//         _addAgentMessage('آرڈر دینے میں مسئلہ آیا، دوبارہ کوشش کریں');
//         await _agent.speak('آرڈر دینے میں مسئلہ آیا');
//       }
//     } catch (e) {
//       print('Order error: $e');
//       _addAgentMessage('آرڈر دینے میں مسئلہ آیا، دوبارہ کوشش کریں');
//       await _agent.speak('آرڈر دینے میں مسئلہ آیا');
//     }
//   }

//   void _addAgentMessage(String text) {
//     setState(() {
//       _messages.add(_Message(text: text, isUser: false));
//     });
//     _scrollToBottom();
//   }

//   void _addUserMessage(String text) {
//     setState(() {
//       _messages.add(_Message(text: text, isUser: true));
//     });
//     _scrollToBottom();
//   }

//   void _scrollToBottom() {
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (_scrollCtrl.hasClients) {
//         _scrollCtrl.animateTo(
//           _scrollCtrl.position.maxScrollExtent,
//           duration: const Duration(milliseconds: 300),
//           curve: Curves.easeOut,
//         );
//       }
//     });
//   }

//   @override
//   void dispose() {
//     _pulseCtrl.dispose();
//     _waveCtrl.dispose();
//     _scrollCtrl.dispose();
//     _speech.stop();
//     _agent.stopSpeaking();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFF0A1628),
//       body: SafeArea(
//         child: Column(
//           children: [
//             // ── Header ──────────────────────────────────
//             _buildHeader(),

//             // ── Cart status bar ─────────────────────────
//             _buildCartBar(),

//             // ── Chat messages ───────────────────────────
//             Expanded(
//               child: ListView.builder(
//                 controller: _scrollCtrl,
//                 padding: const EdgeInsets.all(16),
//                 itemCount: _messages.length +
//                     (_processing ? 1 : 0),
//                 itemBuilder: (_, i) {
//                   if (i == _messages.length && _processing) {
//                     return _buildThinking();
//                   }
//                   return _buildBubble(_messages[i]);
//                 },
//               ),
//             ),

//             // ── Status bar ──────────────────────────────
//             _buildStatusBar(),

//             // ── Mic section ──────────────────────────────
//             _buildMicSection(),
//           ],
//         ),
//       ),
//     );
//   }

//   // ── HEADER ────────────────────────────────────────────
//   Widget _buildHeader() {
//     return Container(
//       padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
//       decoration: BoxDecoration(
//         color: Colors.white.withOpacity(0.05),
//         border: Border(
//           bottom: BorderSide(color: Colors.white.withOpacity(0.1)),
//         ),
//       ),
//       child: Row(
//         children: [
//           GestureDetector(
//             onTap: () => Navigator.pop(context),
//             child: Container(
//               width: 36,
//               height: 36,
//               decoration: BoxDecoration(
//                 color: Colors.white.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               child: const Icon(Icons.arrow_back_ios_new,
//                   color: Colors.white, size: 16),
//             ),
//           ),
//           const SizedBox(width: 12),
//           // AI avatar
//           Obx(() => AnimatedContainer(
//                 duration: const Duration(milliseconds: 300),
//                 width: 42,
//                 height: 42,
//                 decoration: BoxDecoration(
//                   gradient: LinearGradient(
//                     colors: _agent.isSpeaking.value
//                         ? [const Color(0xFF4CAF50), const Color(0xFF2E7D32)]
//                         : [const Color(0xFF1565C0), const Color(0xFF0D47A1)],
//                   ),
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: const Center(
//                   child: Text('🤖', style: TextStyle(fontSize: 22)),
//                 ),
//               )),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const Text('Voice Assistant',
//                     style: TextStyle(
//                         color: Colors.white,
//                         fontSize: 15,
//                         fontWeight: FontWeight.w700)),
//                 Obx(() => Text(
//                       _agent.isSpeaking.value
//                           ? '🔊 Speaking...'
//                           : _isListening
//                               ? '🎤 Listening...'
//                               : _processing
//                                   ? '⚙️ Processing...'
//                                   : '● Ready',
//                       style: TextStyle(
//                         fontSize: 12,
//                         color: _agent.isSpeaking.value
//                             ? const Color(0xFF4CAF50)
//                             : _isListening
//                                 ? const Color(0xFFFF9800)
//                                 : Colors.white54,
//                       ),
//                     )),
//               ],
//             ),
//           ),
//           // Cart count badge
//           GetBuilder<CartController>(
//             builder: (ctrl) => ctrl.cartItems.isEmpty
//                 ? const SizedBox.shrink()
//                 : Container(
//                     padding: const EdgeInsets.symmetric(
//                         horizontal: 10, vertical: 6),
//                     decoration: BoxDecoration(
//                       color: const Color(0xFF4CAF50),
//                       borderRadius: BorderRadius.circular(20),
//                     ),
//                     child: Row(
//                       children: [
//                         const Icon(Icons.shopping_cart,
//                             color: Colors.white, size: 14),
//                         const SizedBox(width: 4),
//                         Text('${ctrl.totalItems}',
//                             style: const TextStyle(
//                                 color: Colors.white,
//                                 fontSize: 12,
//                                 fontWeight: FontWeight.w700)),
//                       ],
//                     ),
//                   ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ── CART BAR ──────────────────────────────────────────
//   Widget _buildCartBar() {
//     return GetBuilder<CartController>(
//       builder: (ctrl) {
//         if (ctrl.cartItems.isEmpty) return const SizedBox.shrink();
//         return Container(
//           margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
//           padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
//           decoration: BoxDecoration(
//             color: const Color(0xFF4CAF50).withOpacity(0.15),
//             borderRadius: BorderRadius.circular(12),
//             border: Border.all(
//                 color: const Color(0xFF4CAF50).withOpacity(0.3)),
//           ),
//           child: Row(
//             children: [
//               const Icon(Icons.shopping_cart_outlined,
//                   color: Color(0xFF4CAF50), size: 16),
//               const SizedBox(width: 8),
//               Expanded(
//                 child: Text(
//                   ctrl.cartItems
//                       .map((i) => '${i.product.name}×${i.quantity}')
//                       .join(', '),
//                   style: const TextStyle(color: Colors.white70, fontSize: 11),
//                   overflow: TextOverflow.ellipsis,
//                 ),
//               ),
//               Text(
//                 'Rs ${(ctrl.totalAmount + 50).toStringAsFixed(0)}',
//                 style: const TextStyle(
//                     color: Color(0xFF4CAF50),
//                     fontSize: 12,
//                     fontWeight: FontWeight.w700),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   // ── MESSAGE BUBBLE ────────────────────────────────────
//   Widget _buildBubble(_Message msg) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 12),
//       child: Row(
//         mainAxisAlignment:
//             msg.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
//         crossAxisAlignment: CrossAxisAlignment.end,
//         children: [
//           if (!msg.isUser) ...[
//             Container(
//               width: 30,
//               height: 30,
//               decoration: BoxDecoration(
//                 color: const Color(0xFF1565C0),
//                 borderRadius: BorderRadius.circular(8),
//               ),
//               child: const Center(
//                 child: Text('🤖', style: TextStyle(fontSize: 14)),
//               ),
//             ),
//             const SizedBox(width: 8),
//           ],
//           Flexible(
//             child: Container(
//               padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
//               decoration: BoxDecoration(
//                 color: msg.isUser
//                     ? const Color(0xFF4CAF50)
//                     : Colors.white.withOpacity(0.1),
//                 borderRadius: BorderRadius.only(
//                   topLeft: const Radius.circular(16),
//                   topRight: const Radius.circular(16),
//                   bottomLeft: Radius.circular(msg.isUser ? 16 : 4),
//                   bottomRight: Radius.circular(msg.isUser ? 4 : 16),
//                 ),
//               ),
//               child: Text(
//                 msg.text,
//                 style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.5),
//               ),
//             ),
//           ),
//           if (msg.isUser) const SizedBox(width: 8),
//         ],
//       ),
//     );
//   }

//   // ── THINKING INDICATOR ────────────────────────────────
//   Widget _buildThinking() {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 12),
//       child: Row(
//         children: [
//           Container(
//             width: 30,
//             height: 30,
//             decoration: BoxDecoration(
//               color: const Color(0xFF1565C0),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: const Center(
//                 child: Text('🤖', style: TextStyle(fontSize: 14))),
//           ),
//           const SizedBox(width: 8),
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
//             decoration: BoxDecoration(
//               color: Colors.white.withOpacity(0.1),
//               borderRadius: const BorderRadius.only(
//                 topLeft: Radius.circular(16),
//                 topRight: Radius.circular(16),
//                 bottomRight: Radius.circular(16),
//                 bottomLeft: Radius.circular(4),
//               ),
//             ),
//             child: AnimatedBuilder(
//               animation: _waveCtrl,
//               builder: (_, __) => Row(
//                 children: List.generate(3, (i) => Padding(
//                       padding: EdgeInsets.only(right: i < 2 ? 4 : 0),
//                       child: Opacity(
//                         opacity: (_waveCtrl.value - i * 0.2).clamp(0.2, 1.0),
//                         child: Container(
//                           width: 8,
//                           height: 8,
//                           decoration: const BoxDecoration(
//                             color: Color(0xFF4CAF50),
//                             shape: BoxShape.circle,
//                           ),
//                         ),
//                       ),
//                     )),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ── STATUS BAR ────────────────────────────────────────
//   Widget _buildStatusBar() {
//     return Obx(() {
//       final agentState = _agent.state.value;
//       String label = '';
//       Color color = Colors.white38;

//       if (agentState == AgentState.collectingAddress) {
//         label = '📍 پتہ بتائیں...';
//         color = const Color(0xFFFF9800);
//       } else if (agentState == AgentState.collectingWhatsapp) {
//         label = '📱 واٹس ایپ نمبر بتائیں...';
//         color = const Color(0xFF2196F3);
//       } else if (agentState == AgentState.confirmingOrder) {
//         label = '✅ آرڈر کنفرم کرنے کے لیے "ہاں" بولیں';
//         color = const Color(0xFF4CAF50);
//       } else if (_isListening) {
//         label = '🎤 سن رہا ہوں... بولیں';
//         color = const Color(0xFFFF9800);
//       } else if (_agent.isSpeaking.value) {
//         label = '🔊 بول رہا ہوں...';
//         color = const Color(0xFF4CAF50);
//       } else if (_isAutoListening) {
//         label = '⏳ جلد سننا شروع کروں گا...';
//         color = Colors.white54;
//       }

//       if (label.isEmpty) return const SizedBox.shrink();

//       return Container(
//         margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
//         padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
//         decoration: BoxDecoration(
//           color: color.withOpacity(0.15),
//           borderRadius: BorderRadius.circular(10),
//           border: Border.all(color: color.withOpacity(0.4)),
//         ),
//         child: Center(
//           child: Text(label,
//               style: TextStyle(
//                   color: color, fontSize: 12, fontWeight: FontWeight.w600)),
//         ),
//       );
//     });
//   }

//   // ── MIC SECTION ───────────────────────────────────────
//   Widget _buildMicSection() {
//     return Container(
//       padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
//       child: Column(
//         children: [
//           // Quick action buttons
//           SingleChildScrollView(
//             scrollDirection: Axis.horizontal,
//             child: Row(
//               children: [
//                 _quickBtn('🛒 کارٹ', () => _processInput('cart dikhao')),
//                 _quickBtn('🗑️ خالی', () => _processInput('cart khali karo')),
//                 _quickBtn('📦 آرڈر', () => _processInput('order karna hai')),
//                 _quickBtn('❌ منسوخ', () => _processInput('cancel')),
//                 _quickBtn('📞 نمبر', () => _processInput('my number is 03001234567')),
//               ],
//             ),
//           ),
//           const SizedBox(height: 16),

//           // Main mic button
//           GestureDetector(
//             onTap: _toggleListen,
//             child: Obx(() => ScaleTransition(
//                   scale: _isListening ? _pulseAnim : const AlwaysStoppedAnimation(1.0),
//                   child: Container(
//                     width: 80,
//                     height: 80,
//                     decoration: BoxDecoration(
//                       gradient: LinearGradient(
//                         colors: _agent.isSpeaking.value
//                             ? [const Color(0xFF2E7D32), const Color(0xFF4CAF50)]
//                             : _isListening
//                                 ? [const Color(0xFFE53935), const Color(0xFFB71C1C)]
//                                 : [const Color(0xFF4CAF50), const Color(0xFF2E7D32)],
//                         begin: Alignment.topLeft,
//                         end: Alignment.bottomRight,
//                       ),
//                       shape: BoxShape.circle,
//                       boxShadow: [
//                         BoxShadow(
//                           color: (_isListening
//                                   ? const Color(0xFFE53935)
//                                   : const Color(0xFF4CAF50))
//                               .withOpacity(0.5),
//                           blurRadius: _isListening ? 30 : 16,
//                           spreadRadius: _isListening ? 6 : 2,
//                         ),
//                       ],
//                     ),
//                     child: Icon(
//                       _agent.isSpeaking.value
//                           ? Icons.volume_up_rounded
//                           : _isListening
//                               ? Icons.mic_rounded
//                               : Icons.mic_none_rounded,
//                       color: Colors.white,
//                       size: 36,
//                     ),
//                   ),
//                 )),
//           ),
//           const SizedBox(height: 10),
//           Text(
//             _isListening
//                 ? 'روکنے کے لیے ٹیپ کریں'
//                 : _agent.isSpeaking.value
//                     ? 'روکنے کے لیے ٹیپ کریں'
//                     : 'بولنے کے لیے ٹیپ کریں',
//             style: const TextStyle(color: Colors.white54, fontSize: 12),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _quickBtn(String label, VoidCallback onTap) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         margin: const EdgeInsets.only(right: 8),
//         padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
//         decoration: BoxDecoration(
//           color: Colors.white.withOpacity(0.08),
//           borderRadius: BorderRadius.circular(20),
//           border: Border.all(color: Colors.white.withOpacity(0.15)),
//         ),
//         child: Text(label,
//             style: const TextStyle(
//                 color: Colors.white70,
//                 fontSize: 12,
//                 fontWeight: FontWeight.w500)),
//       ),
//     );
//   }
// }

// class _Message {
//   final String text;
//   final bool isUser;
//   _Message({required this.text, required this.isUser});
// }



// lib/modules/voice_agent/voice_agent_view.dart
// lib/modules/home/views/voice_agent_view.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/core/constants/delevery_constants.dart';
import 'package:grocery_app/core/theme/app_colors.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:grocery_app/controllers/cart_controller.dart';
import 'package:grocery_app/core/constants/app_colors.dart';
import 'package:grocery_app/core/services/voice_agent_service.dart';
import 'package:grocery_app/core/theme/app_bar_extension.dart';
import 'package:grocery_app/shared/widgets/app_text.dart';

class VoiceAgentView extends StatefulWidget {
  const VoiceAgentView({super.key});

  @override
  State<VoiceAgentView> createState() => _VoiceAgentViewState();
}

class _VoiceAgentViewState extends State<VoiceAgentView>
    with TickerProviderStateMixin {
  final _agent = Get.find<VoiceAgentService>();
  final _speech = SpeechToText();
  final _scrollCtrl = ScrollController();
  final _messages = <_Message>[];

  bool _speechReady = false;
  bool _isListening = false;
  bool _processing = false;
  bool _useEnglishStt = false;
  bool _autoListenScheduled = false;
  // Retries when auto-listen finds the agent still speaking
  // (Bug 1): capped so a genuinely stuck TTS cannot retry
  // forever — the user can always tap the mic button.
  int _autoListenRetries = 0;

  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;
  late AnimationController _waveCtrl;

  @override
  void initState() {
    super.initState();

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _pulseAnim = Tween(begin: 0.88, end: 1.0).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );

    _waveCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..repeat(reverse: true);

    _initSpeech();

    const welcome =
        'السلام علیکم 👋\n'
        'میں آپ کا گروسری اسسٹنٹ ہوں۔\n\n'
        'مائیک دبائیں اور بولیں:\n'
        'چکن ایک کلو، آم دو کلو\n\n'
        'آرڈر کے لیے بولیں: آرڈر دینا ہے';

    _addAgentMessage(welcome, speak: false);

    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        _speakAndMaybeListen(
          'السلام علیکم۔ '
          'میں آپ کا گروسری اسسٹنٹ ہوں۔ '
          'آپ بولیں، جیسے چکن ایک کلو، آم دو کلو۔ '
          'جب آرڈر مکمل ہو تو بولیں، آرڈر دینا ہے۔',
          autoListenAfter: true,
        );
      }
    });
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _waveCtrl.dispose();
    _scrollCtrl.dispose();
    _speech.stop();
    _agent.stopSpeaking();
    super.dispose();
  }

  // ══════════════════════════════════════════════════════════
  // SPEECH (STT) SETUP
  // ══════════════════════════════════════════════════════════

  Future<void> _initSpeech() async {
    try {
      _speechReady = await _speech.initialize(
        onError: (e) {
          debugPrint('Speech error: $e');
          if (mounted) setState(() => _isListening = false);
        },
        onStatus: (s) {
          debugPrint('Speech status: $s');
          if ((s == 'done' || s == 'notListening') && mounted) {
            setState(() => _isListening = false);
          }
        },
      );
      if (mounted) setState(() {});
      if (!_speechReady) {
        _addAgentMessage(
          'مائیک کی اجازت درکار ہے۔ براہ کرم سیٹنگز میں جائیں۔',
          speak: false,
        );
      }
    } catch (e) {
      debugPrint('Speech init error: $e');
    }
  }

  Future<void> _startListening() async {
    if (_isListening) {
      await _speech.stop();
      setState(() => _isListening = false);
      return;
    }

    if (_agent.isSpeaking.value) {
      await _agent.stopSpeaking();
      await Future.delayed(const Duration(milliseconds: 250));
    }

    if (!_speechReady) {
      await _initSpeech();
      if (!_speechReady) return;
    }

    final locale = _useEnglishStt ? 'en-US' : 'ur-PK';

    setState(() => _isListening = true);

    try {
      await _speech.listen(
        onResult: _onResult,
        listenFor: const Duration(seconds: 20),
        pauseFor: const Duration(seconds: 4),
        partialResults: false,
        localeId: locale,
        cancelOnError: false,
      );
    } catch (e) {
      debugPrint('Listen error: $e');
      if (mounted) setState(() => _isListening = false);
    }
  }

  void _onResult(SpeechRecognitionResult result) {
    if (!result.finalResult) return;

    final text = result.recognizedWords.trim();
    if (mounted) setState(() => _isListening = false);
    if (text.isEmpty) return;

    _addUserMessage(text);
    _processInput(text);
  }

  // ══════════════════════════════════════════════════════════
  // CORE FLOW
  // ══════════════════════════════════════════════════════════

  Future<void> _processInput(String text) async {
    if (_processing) return;
    setState(() => _processing = true);

    try {
      final response = await _agent.processInput(text);

      if (mounted) setState(() => _processing = false);

      if (response.useEnglishStt && !_useEnglishStt) {
        setState(() => _useEnglishStt = true);
      } else if (!response.useEnglishStt && _useEnglishStt) {
        setState(() => _useEnglishStt = false);
      }

      _addAgentMessage(response.message, speak: false);

      if (response.speak) {
        // TTS must never block the conversation (Bug 1): even
        // if speak() throws or times out, listening resumes.
        try {
          await _agent.speak(response.message);
        } catch (_) {
          debugPrint('⚠️ TTS failed, continuing to listen');
        }
      }

      switch (response.action) {
        case AgentAction.placeOrder:
          await _placeOrder();
          break;

        case AgentAction.cancelled:
          await Future.delayed(const Duration(seconds: 2));
          if (mounted) Navigator.pop(context);
          break;

        default:
          _scheduleAutoListen();
      }
    } catch (e) {
      debugPrint('❌ processInput error: $e');
      if (mounted) setState(() => _processing = false);

      const errMsg = 'معاف کیجیے، کوئی مسئلہ ہو گیا۔ دوبارہ کوشش کریں۔';
      _addAgentMessage(errMsg, speak: false);
      try {
        await _agent.speak(errMsg);
      } catch (_) {
        // TTS failed — listening must still resume (Bug 1).
      }
      _scheduleAutoListen();
    }
  }

  void _scheduleAutoListen() {
    if (_autoListenScheduled) return;
    _autoListenScheduled = true;

    // Fix 11 — 400 ms pause after the agent finishes speaking
    // before the mic opens, so STT never hears the agent's own
    // voice tail. speak() (awaitSpeakCompletion) already
    // returns exactly when speech ends, so this is a real
    // post-speech pause — not too early, not too late.
    Future.delayed(const Duration(milliseconds: 400), () {
      _autoListenScheduled = false;
      if (!mounted) return;
      if (_isListening || _processing) return;
      if (_agent.isSpeaking.value) {
        // TTS abhi bol raha hai — sunna drop mat karo, thodi
        // der baad dobara try karo (Bug 1: stuck isSpeaking
        // pehle agent ko hamesha ke liye khamosh kar deta tha).
        // Cap: 10 retries (~10s), uske baad user mic dabaye.
        if (_autoListenRetries < 10) {
          _autoListenRetries++;
          Future.delayed(const Duration(seconds: 1), () {
            if (mounted) _scheduleAutoListen();
          });
        } else {
          _autoListenRetries = 0;
        }
        return;
      }
      _autoListenRetries = 0;
      _startListening();
    });
  }

  Future<void> _speakAndMaybeListen(
    String text, {
    required bool autoListenAfter,
  }) async {
    await _agent.speak(text);
    if (autoListenAfter) _scheduleAutoListen();
  }

  Future<void> _placeOrder() async {
    const progressMsg = '⏳ آرڈر دیا جا رہا ہے، ایک لمحہ۔';
    _addAgentMessage(progressMsg, speak: false);
    await _agent.speak(progressMsg);

    final success = await _agent.placeOrder();

    if (success) {
      const msg =
          '✅ آرڈر کامیابی سے دے دیا گیا۔ '
          'ہم جلد آپ سے واٹس ایپ پر رابطہ کریں گے۔ شکریہ۔';
      _addAgentMessage(msg, speak: false);
      await _agent.speak(msg);
      await Future.delayed(const Duration(seconds: 3));
      if (mounted) Navigator.pop(context);
    } else {
      // placeOrder() sets orderBlockMessage when the fresh
      // price/stock check blocks the order (muse branch), so
      // the user hears the real reason, not a generic failure.
      final msg = _agent.orderBlockMessage.isNotEmpty
          ? _agent.orderBlockMessage
          : 'آرڈر نہیں ہو سکا۔ براہ کرم دوبارہ کوشش کریں۔';
      _addAgentMessage(msg, speak: false);
      await _agent.speak(msg);
      _scheduleAutoListen();
    }
  }

  // ══════════════════════════════════════════════════════════
  // MESSAGE HELPERS
  // ══════════════════════════════════════════════════════════

  void _addAgentMessage(String text, {bool speak = true}) {
    if (!mounted) return;
    setState(() => _messages.add(_Message(text: text, isUser: false)));
    _scrollToBottom();
  }

  void _addUserMessage(String text) {
    if (!mounted) return;
    setState(() => _messages.add(_Message(text: text, isUser: true)));
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // ══════════════════════════════════════════════════════════
  // BUILD
  // ══════════════════════════════════════════════════════════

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
          onTap: () => Navigator.pop(context),
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: theme.cardColor,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.arrow_back_ios_new,
              size: 16,
              color: theme.colorScheme.onSurface,
            ),
          ),
        ),
        title: Row(
          children: [
            Obx(() => AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: _agent.isSpeaking.value
                          ? [AppColors.primary, AppColors.success]
                          : [const Color(0xFF1565C0), const Color(0xFF0D47A1)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Center(
                    child: Text('🤖', style: TextStyle(fontSize: 20)),
                  ),
                )),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    'گروسری اسسٹنٹ',
                    isTitle: true,
                    color: theme.colorScheme.onSurface,
                  ),
                  Obx(() {
                    final (label, color) = _headerStatus(theme);
                    return AppText(
                      label,
                      isCaption: true,
                      color: color,
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
        centerTitle: false,
        actions: [
          GetBuilder<CartController>(
            builder: (ctrl) => ctrl.cartItems.isEmpty
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.shopping_cart,
                            color: Colors.white,
                            size: 14,
                          ),
                          const SizedBox(width: 4),
                          AppText(
                            '${ctrl.totalItems}',
                            isCaption: true,
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildCartBar(context),
            Expanded(
              child: ListView.builder(
                controller: _scrollCtrl,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                itemCount: _messages.length + (_processing ? 1 : 0),
                itemBuilder: (_, i) {
                  if (i == _messages.length && _processing) {
                    return _buildThinking(context);
                  }
                  return _buildBubble(context, _messages[i]);
                },
              ),
            ),
            _buildStatusBar(context),
            _buildMicSection(context),
          ],
        ),
      ),
    );
  }

  // ── HEADER STATUS ─────────────────────────────────────
  (String, Color) _headerStatus(ThemeData theme) {
    if (_agent.isSpeaking.value) {
      return ('🔊 بول رہا ہوں...', AppColors.primary);
    }
    if (_isListening) {
      return (
        _useEnglishStt ? '🎤 نمبر سنیں... (English)' : '🎤 سن رہا ہوں...',
        AppColors.warning,
      );
    }
    if (_processing) {
      return ('⚙️ سوچ رہا ہوں...', Colors.grey.shade500);
    }
    return ('● تیار ہوں', Colors.grey.shade400);
  }

  // ── CART BAR ──────────────────────────────────────────
  Widget _buildCartBar(BuildContext context) {
    final theme = Theme.of(context);

    return GetBuilder<CartController>(
      builder: (ctrl) {
        if (ctrl.cartItems.isEmpty) return const SizedBox.shrink();
        return Container(
          margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.primary.withOpacity(0.3),
            ),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.shopping_cart_outlined,
                color: AppColors.primary,
                size: 16,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AppText(
                  ctrl.cartItems
                      .map((i) => '${i.product.name}×${i.quantity}')
                      .join(', '),
                  isCaption: true,
                  color: theme.colorScheme.onSurface.withOpacity(0.7),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              AppText(
                'Rs ${(ctrl.totalAmount + DeliveryConstants.calculate(ctrl.totalAmount)).toStringAsFixed(0)})',
                isCaption: true,
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ],
          ),
        );
      },
    );
  }

  // ── MESSAGE BUBBLE ────────────────────────────────────
  Widget _buildBubble(BuildContext context, _Message msg) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment:
            msg.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!msg.isUser) ...[
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: const Color(0xFF1565C0),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Center(
                child: Text('🤖', style: TextStyle(fontSize: 14)),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: msg.isUser
                    ? AppColors.primary
                    : theme.cardColor,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(msg.isUser ? 16 : 4),
                  bottomRight: Radius.circular(msg.isUser ? 4 : 16),
                ),
                boxShadow: msg.isUser
                    ? null
                    : [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 8,
                        ),
                      ],
              ),
              child: AppText(
                msg.text,
                isBody: true,
                color: msg.isUser
                    ? Colors.white
                    : theme.colorScheme.onSurface,
                height: 1.5,
              ),
            ),
          ),
          if (msg.isUser) const SizedBox(width: 8),
        ],
      ),
    );
  }

  // ── THINKING DOTS ─────────────────────────────────────
  Widget _buildThinking(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: const Color(0xFF1565C0),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Center(
              child: Text('🤖', style: TextStyle(fontSize: 14)),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
                bottomRight: Radius.circular(16),
                bottomLeft: Radius.circular(4),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                ),
              ],
            ),
            child: AnimatedBuilder(
              animation: _waveCtrl,
              builder: (_, __) => Row(
                children: List.generate(
                  3,
                  (i) => Padding(
                    padding: EdgeInsets.only(right: i < 2 ? 4 : 0),
                    child: Opacity(
                      opacity: (_waveCtrl.value - i * 0.2).clamp(0.2, 1.0),
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── STATUS BAR ────────────────────────────────────────
  Widget _buildStatusBar(BuildContext context) {
    final theme = Theme.of(context);

    return Obx(() {
      final agentState = _agent.state.value;
      String label = '';
      Color color = Colors.grey;

      if (agentState == AgentState.collectingAddress) {
        label = '📍 براہ کرم اپنا مکمل پتہ بتائیں';
        color = AppColors.warning;
      } else if (agentState == AgentState.collectingWhatsapp) {
        label = '📱 واٹس ایپ نمبر بولیں';
        color = const Color(0xFF2196F3);
      } else if (agentState == AgentState.confirmingOrder) {
        label = '✅ کنفرم کرنے کے لیے "ہاں" بولیں';
        color = AppColors.primary;
      } else if (_isListening) {
        label = _useEnglishStt ? '🎤 نمبر سنیں...' : '🎤 سن رہا ہوں... بولیں';
        color = AppColors.warning;
      } else if (_agent.isSpeaking.value) {
        label = '🔊 بول رہا ہوں...';
        color = AppColors.primary;
      }

      if (label.isEmpty) return const SizedBox.shrink();

      return Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.4)),
        ),
        child: Center(
          child: AppText(
            label,
            isCaption: true,
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    });
  }

  // ── MIC SECTION ───────────────────────────────────────
  Widget _buildMicSection(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
      child: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _quickBtn(context, '🛒 کارٹ', () => _simulateSpeech('cart dikhao')),
                _quickBtn(context, '🗑️ خالی', () => _simulateSpeech('cart khali karo')),
                _quickBtn(context, '📦 آرڈر', () => _simulateSpeech('آرڈر دینا ہے')),
                _quickBtn(context, '❌ منسوخ', () => _simulateSpeech('cancel')),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: _startListening,
            child: Obx(() {
              final listening = _isListening;
              final speaking = _agent.isSpeaking.value;
              return ScaleTransition(
                scale: listening
                    ? _pulseAnim
                    : const AlwaysStoppedAnimation(1.0),
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: speaking
                          ? [AppColors.success, AppColors.primary]
                          : listening
                              ? [AppColors.error, const Color(0xFFB71C1C)]
                              : [AppColors.primary, AppColors.success],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: (listening ? AppColors.error : AppColors.primary)
                            .withOpacity(0.45),
                        blurRadius: listening ? 28 : 14,
                        spreadRadius: listening ? 5 : 2,
                      ),
                    ],
                  ),
                  child: Icon(
                    speaking
                        ? Icons.volume_up_rounded
                        : listening
                            ? Icons.mic_rounded
                            : Icons.mic_none_rounded,
                    color: Colors.white,
                    size: 36,
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 10),
          Obx(() => AppText(
                _isListening
                    ? 'روکنے کے لیے ٹیپ کریں'
                    : _agent.isSpeaking.value
                        ? 'روکنے کے لیے ٹیپ کریں'
                        : 'بولنے کے لیے ٹیپ کریں',
                isCaption: true,
                color: Colors.grey.shade500,
              )),
        ],
      ),
    );
  }

  void _simulateSpeech(String text) {
    if (_processing) return;
    _addUserMessage(text);
    _processInput(text);
  }

  Widget _quickBtn(BuildContext context, String label, VoidCallback onTap) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.grey.withOpacity(0.2),
          ),
        ),
        child: AppText(
          label,
          isCaption: true,
          color: theme.colorScheme.onSurface,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _Message {
  final String text;
  final bool isUser;
  _Message({required this.text, required this.isUser});
}





















// import 'dart:io' show Platform;
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:speech_to_text/speech_to_text.dart';
// import 'package:speech_to_text/speech_recognition_result.dart';
// import 'package:grocery_app/controllers/cart_controller.dart';
// import 'package:grocery_app/controllers/order_controller.dart';
// import 'package:grocery_app/core/services/voice_agent_service.dart';

// class VoiceAgentView extends StatefulWidget {
//   const VoiceAgentView({super.key});

//   @override
//   State<VoiceAgentView> createState() => _VoiceAgentViewState();
// }

// class _VoiceAgentViewState extends State<VoiceAgentView>
//     with TickerProviderStateMixin {
//   final _agent      = Get.find<VoiceAgentService>();
//   final _speech     = SpeechToText();
//   final _scrollCtrl = ScrollController();
//   final _messages   = <_Message>[];

//   bool _speechReady   = false;
//   bool _isListening   = false;
//   bool _processing    = false;
//   bool _useEnglishStt = false; // switches to en-US for phone number input

//   late AnimationController _pulseCtrl;
//   late Animation<double>   _pulseAnim;
//   late AnimationController _waveCtrl;

//   // Short, platform-tuned gap before re-opening the mic after TTS/processing.
//   // Android needs a little more time to hand audio focus back cleanly;
//   // iOS releases it faster. Long enough to avoid clipping/echo, short
//   // enough that turn-taking still feels immediate.
//   Duration get _restartDelay => Platform.isAndroid
//       ? const Duration(milliseconds: 300)
//       : const Duration(milliseconds: 150);

//   @override
//   void initState() {
//     super.initState();

//     _pulseCtrl = AnimationController(
//       vsync: this, duration: const Duration(milliseconds: 900),
//     )..repeat(reverse: true);
//     _pulseAnim = Tween(begin: 0.88, end: 1.0).animate(
//       CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
//     );
//     _waveCtrl = AnimationController(
//       vsync: this, duration: const Duration(milliseconds: 500),
//     )..repeat(reverse: true);

//     _initSpeech();

//     _addAgentMessage(
//       'السلام علیکم 👋\n'
//       'میں آپ کا گروسری اسسٹنٹ آرڈر لینے کے لیے حاضر ہوں۔\n\n'
//       'مائیک کا بٹن دبائیں اور بولیں:\n'
//       '"چکن ایک کلو، آم دو کلو"\n\n'
//       'آرڈر کے لیے "آرڈر دینا ہے" بولیں۔',
//     );

//     Future.delayed(const Duration(milliseconds: 800), () {
//       if (mounted) _agent.greet();
//     });
//   }

//   Future<void> _initSpeech() async {
//     try {
//       _speechReady = await _speech.initialize(
//         onError: (e) {
//           print('Speech error: $e');
//           if (mounted) setState(() { _isListening = false; });
//         },
//         onStatus: (s) {
//           print('Speech status: $s');
//           if ((s == 'done' || s == 'notListening') && mounted) {
//             setState(() => _isListening = false);
//           }
//         },
//       );
//       if (mounted) setState(() {});
//       if (!_speechReady) {
//         _addAgentMessage('مائیک کی اجازت درکار ہے۔ براہ کرم سیٹنگز میں جائیں اور اجازت دیں۔');
//       }
//     } catch (e) {
//       print('Speech init error: $e');
//     }
//   }

//   Future<void> _startListening() async {
//     if (_isListening) {
//       await _speech.stop();
//       setState(() => _isListening = false);
//       return;
//     }
//     if (_agent.isSpeaking.value) {
//       await _agent.stopSpeaking();
//       // Small settle time so the mic doesn't pick up the tail of TTS audio.
//       await Future.delayed(_restartDelay);
//     }
//     if (!_speechReady) {
//       await _initSpeech();
//       if (!_speechReady) return;
//     }

//     final locale = _useEnglishStt ? 'en-US' : 'ur-PK';
//     print('🎤 Starting STT with locale: $locale');

//     setState(() => _isListening = true);
//     try {
//       await _speech.listen(
//         onResult:       _onResult,
//         listenFor:      const Duration(seconds: 20),
//         pauseFor:       const Duration(seconds: 4),
//         partialResults: false, // only final results — avoids partial noise
//         localeId:       locale,
//         cancelOnError:  false,
//       );
//     } catch (e) {
//       print('Listen error: $e');
//       if (mounted) setState(() => _isListening = false);
//     }
//   }

//   void _onResult(SpeechRecognitionResult result) {
//     print('📝 Result: "${result.recognizedWords}" final=${result.finalResult}');
//     if (!result.finalResult) return;

//     final text = result.recognizedWords.trim();
//     if (mounted) setState(() => _isListening = false);

//     if (text.isEmpty) return;

//     _addUserMessage(text);
//     _processInput(text);
//   }

//   Future<void> _processInput(String text) async {
//     if (_processing) return;
//     setState(() => _processing = true);

//     try {
//       final response = await _agent.processInput(text);

//       if (mounted) setState(() => _processing = false);
//       _addAgentMessage(response.message);

//       if (response.useEnglishStt) {
//         setState(() => _useEnglishStt = true);
//       }

//       if (response.speak) {
//         await _agent.speak(response.message);
//       }

//       switch (response.action) {
//         case AgentAction.placeOrder:
//           await _placeOrder();
//           break;

//         case AgentAction.cancelled:
//           await Future.delayed(const Duration(seconds: 2));
//           if (mounted) Navigator.pop(context);
//           break;

//         case AgentAction.addressCollected:
//         case AgentAction.askWhatsapp:
//         case AgentAction.whatsappCollected:
//           // Auto-listen after agent finishes speaking
//           await Future.delayed(_restartDelay);
//           if (mounted && !_isListening && !_processing) {
//             _startListening();
//           }
//           break;

//         case AgentAction.itemsAdded:
//         case AgentAction.quantityChanged:
//         case AgentAction.itemRemoved:
//         case AgentAction.showCart:
//         case AgentAction.askAgain:
//           if (_agent.state.value != AgentState.collectingWhatsapp) {
//             setState(() => _useEnglishStt = false);
//           }
//           await Future.delayed(_restartDelay);
//           if (mounted && !_isListening && !_processing) {
//             _startListening();
//           }
//           break;

//         default:
//           if (_agent.state.value == AgentState.collectingAddress) {
//             setState(() => _useEnglishStt = false);
//           }
//           await Future.delayed(_restartDelay);
//           if (mounted && !_isListening && !_processing) {
//             _startListening();
//           }
//           break;
//       }
//     } catch (e) {
//       print('❌ processInput error: $e');
//       if (mounted) setState(() => _processing = false);
//       _addAgentMessage('معاف کیجیے، کوئی مسئلہ ہو گیا۔ دوبارہ کوشش کریں۔');
//       await _agent.speak('معاف کیجیے، کوئی مسئلہ ہو گیا۔');
//     }
//   }

//   Future<void> _placeOrder() async {
//     _addAgentMessage('⏳ آرڈر دیا جا رہا ہے...');

//     final success = await _agent.placeOrder();

//     if (success) {
//       const msg = '✅ آرڈر کامیابی سے دے دیا گیا۔ '
//                   'ہم جلد آپ سے واٹس ایپ پر رابطہ کریں گے۔ '
//                   'شکریہ اور خدا حافظ۔';
//       _addAgentMessage(msg);
//       await _agent.speak(msg);
//       await Future.delayed(const Duration(seconds: 3));
//       if (mounted) Navigator.pop(context);
//     } else {
//       const msg = 'آرڈر نہیں ہو سکا۔ براہ کرم دوبارہ کوشش کریں۔';
//       _addAgentMessage(msg);
//       await _agent.speak(msg);
//     }
//   }

//   void _addAgentMessage(String text) {
//     if (!mounted) return;
//     setState(() => _messages.add(_Message(text: text, isUser: false)));
//     _scrollToBottom();
//   }

//   void _addUserMessage(String text) {
//     if (!mounted) return;
//     setState(() => _messages.add(_Message(text: text, isUser: true)));
//     _scrollToBottom();
//   }

//   void _scrollToBottom() {
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (_scrollCtrl.hasClients) {
//         _scrollCtrl.animateTo(
//           _scrollCtrl.position.maxScrollExtent,
//           duration: const Duration(milliseconds: 300),
//           curve: Curves.easeOut,
//         );
//       }
//     });
//   }

//   @override
//   void dispose() {
//     _pulseCtrl.dispose();
//     _waveCtrl.dispose();
//     _scrollCtrl.dispose();
//     _speech.stop();
//     _agent.stopSpeaking();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFF0A1628),
//       body: SafeArea(
//         child: Column(
//           children: [
//             _buildHeader(),
//             _buildCartBar(),
//             Expanded(
//               child: ListView.builder(
//                 controller: _scrollCtrl,
//                 padding: const EdgeInsets.all(16),
//                 itemCount: _messages.length + (_processing ? 1 : 0),
//                 itemBuilder: (_, i) {
//                   if (i == _messages.length && _processing) return _buildThinking();
//                   return _buildBubble(_messages[i]);
//                 },
//               ),
//             ),
//             _buildStatusBar(),
//             _buildMicSection(),
//           ],
//         ),
//       ),
//     );
//   }

//   // ── HEADER ────────────────────────────────────────────
//   Widget _buildHeader() {
//     return Container(
//       padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
//       decoration: BoxDecoration(
//         color: Colors.white.withOpacity(0.05),
//         border: Border(bottom: BorderSide(color: Colors.white.withOpacity(0.1))),
//       ),
//       child: Row(
//         children: [
//           GestureDetector(
//             onTap: () => Navigator.pop(context),
//             child: Container(
//               width: 36, height: 36,
//               decoration: BoxDecoration(
//                 color: Colors.white.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               child: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 16),
//             ),
//           ),
//           const SizedBox(width: 12),
//           Obx(() => AnimatedContainer(
//             duration: const Duration(milliseconds: 300),
//             width: 42, height: 42,
//             decoration: BoxDecoration(
//               gradient: LinearGradient(
//                 colors: _agent.isSpeaking.value
//                     ? [const Color(0xFF4CAF50), const Color(0xFF2E7D32)]
//                     : [const Color(0xFF1565C0), const Color(0xFF0D47A1)],
//               ),
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: const Center(child: Text('🤖', style: TextStyle(fontSize: 22))),
//           )),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const Text('گروسری آسسٹنٹ',
//                     style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
//                 Obx(() {
//                   String label;
//                   Color  color;
//                   if (_agent.isSpeaking.value) {
//                     label = '🔊 بول رہا ہوں...';
//                     color = const Color(0xFF4CAF50);
//                   } else if (_isListening) {
//                     label = _useEnglishStt
//                         ? '🎤 نمبر سنیں... (English)'
//                         : '🎤 سن رہا ہوں...';
//                     color = const Color(0xFFFF9800);
//                   } else if (_processing) {
//                     label = '⚙️ سوچ رہا ہوں...';
//                     color = Colors.white54;
//                   } else {
//                     label = '● تیار ہوں';
//                     color = Colors.white38;
//                   }
//                   return Text(label, style: TextStyle(fontSize: 11, color: color));
//                 }),
//               ],
//             ),
//           ),
//           GetBuilder<CartController>(
//             builder: (ctrl) => ctrl.cartItems.isEmpty
//                 ? const SizedBox.shrink()
//                 : Container(
//                     padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
//                     decoration: BoxDecoration(
//                         color: const Color(0xFF4CAF50),
//                         borderRadius: BorderRadius.circular(20)),
//                     child: Row(
//                       children: [
//                         const Icon(Icons.shopping_cart, color: Colors.white, size: 14),
//                         const SizedBox(width: 4),
//                         Text('${ctrl.totalItems}',
//                             style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
//                       ],
//                     ),
//                   ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ── CART BAR ──────────────────────────────────────────
//   Widget _buildCartBar() {
//     return GetBuilder<CartController>(
//       builder: (ctrl) {
//         if (ctrl.cartItems.isEmpty) return const SizedBox.shrink();
//         return Container(
//           margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
//           padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
//           decoration: BoxDecoration(
//             color: const Color(0xFF4CAF50).withOpacity(0.15),
//             borderRadius: BorderRadius.circular(12),
//             border: Border.all(color: const Color(0xFF4CAF50).withOpacity(0.3)),
//           ),
//           child: Row(
//             children: [
//               const Icon(Icons.shopping_cart_outlined, color: Color(0xFF4CAF50), size: 16),
//               const SizedBox(width: 8),
//               Expanded(
//                 child: Text(
//                   ctrl.cartItems.map((i) => '${i.product.name}×${i.quantity}').join(', '),
//                   style: const TextStyle(color: Colors.white70, fontSize: 11),
//                   overflow: TextOverflow.ellipsis,
//                 ),
//               ),
//               Text(
//                 'Rs ${(ctrl.totalAmount + 50).toStringAsFixed(0)}',
//                 style: const TextStyle(color: Color(0xFF4CAF50), fontSize: 12, fontWeight: FontWeight.w700),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   // ── MESSAGE BUBBLE ────────────────────────────────────
//   Widget _buildBubble(_Message msg) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 12),
//       child: Row(
//         mainAxisAlignment: msg.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
//         crossAxisAlignment: CrossAxisAlignment.end,
//         children: [
//           if (!msg.isUser) ...[
//             Container(
//               width: 30, height: 30,
//               decoration: BoxDecoration(
//                   color: const Color(0xFF1565C0),
//                   borderRadius: BorderRadius.circular(8)),
//               child: const Center(child: Text('🤖', style: TextStyle(fontSize: 14))),
//             ),
//             const SizedBox(width: 8),
//           ],
//           Flexible(
//             child: Container(
//               padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
//               decoration: BoxDecoration(
//                 color: msg.isUser
//                     ? const Color(0xFF4CAF50)
//                     : Colors.white.withOpacity(0.1),
//                 borderRadius: BorderRadius.only(
//                   topLeft:     const Radius.circular(16),
//                   topRight:    const Radius.circular(16),
//                   bottomLeft:  Radius.circular(msg.isUser ? 16 : 4),
//                   bottomRight: Radius.circular(msg.isUser ? 4 : 16),
//                 ),
//               ),
//               child: Text(msg.text,
//                   style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.5)),
//             ),
//           ),
//           if (msg.isUser) const SizedBox(width: 8),
//         ],
//       ),
//     );
//   }

//   // ── THINKING DOTS ─────────────────────────────────────
//   Widget _buildThinking() {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 12),
//       child: Row(
//         children: [
//           Container(
//             width: 30, height: 30,
//             decoration: BoxDecoration(color: const Color(0xFF1565C0), borderRadius: BorderRadius.circular(8)),
//             child: const Center(child: Text('🤖', style: TextStyle(fontSize: 14))),
//           ),
//           const SizedBox(width: 8),
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
//             decoration: BoxDecoration(
//               color: Colors.white.withOpacity(0.1),
//               borderRadius: const BorderRadius.only(
//                 topLeft: Radius.circular(16), topRight: Radius.circular(16),
//                 bottomRight: Radius.circular(16), bottomLeft: Radius.circular(4),
//               ),
//             ),
//             child: AnimatedBuilder(
//               animation: _waveCtrl,
//               builder: (_, __) => Row(
//                 children: List.generate(3, (i) => Padding(
//                   padding: EdgeInsets.only(right: i < 2 ? 4 : 0),
//                   child: Opacity(
//                     opacity: (_waveCtrl.value - i * 0.2).clamp(0.2, 1.0),
//                     child: Container(
//                       width: 8, height: 8,
//                       decoration: const BoxDecoration(color: Color(0xFF4CAF50), shape: BoxShape.circle),
//                     ),
//                   ),
//                 )),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ── STATUS BAR ────────────────────────────────────────
//   Widget _buildStatusBar() {
//     return Obx(() {
//       final agentState = _agent.state.value;
//       String label = '';
//       Color  color  = Colors.white38;

//       if (agentState == AgentState.collectingAddress) {
//         label = '📍 براہ کرم اپنا مکمل پتہ بتائیں';
//         color = const Color(0xFFFF9800);
//       } else if (agentState == AgentState.collectingWhatsapp) {
//         label = '📱 واٹس ایپ نمبر بولیں (English digits)';
//         color = const Color(0xFF2196F3);
//       } else if (agentState == AgentState.confirmingOrder) {
//         label = '✅ تصدیق کے لیے "ہاں" یا تبدیلی کے لیے "پتہ/نمبر تبدیل" بولیں';
//         color = const Color(0xFF4CAF50);
//       } else if (_isListening) {
//         label = _useEnglishStt ? '🎤 نمبر سنیں...' : '🎤 سن رہا ہوں... بولیں';
//         color = const Color(0xFFFF9800);
//       } else if (_agent.isSpeaking.value) {
//         label = '🔊 بول رہا ہوں...';
//         color = const Color(0xFF4CAF50);
//       }

//       if (label.isEmpty) return const SizedBox.shrink();

//       return Container(
//         margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
//         padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
//         decoration: BoxDecoration(
//           color: color.withOpacity(0.15),
//           borderRadius: BorderRadius.circular(10),
//           border: Border.all(color: color.withOpacity(0.4)),
//         ),
//         child: Center(
//           child: Text(label,
//               style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
//         ),
//       );
//     });
//   }

//   // ── MIC SECTION ───────────────────────────────────────
//   Widget _buildMicSection() {
//     return Container(
//       padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
//       child: Column(
//         children: [
//           // Quick action chips — context-aware based on agent state
//           Obx(() {
//             final s = _agent.state.value;
//             final chips = <Widget>[];

//             if (s == AgentState.confirmingOrder) {
//               chips.addAll([
//                 _quickBtn('✅ تصدیق', () => _processInput('haan')),
//                 _quickBtn('📍 پتہ تبدیل', () => _processInput('address change')),
//                 _quickBtn('📱 نمبر تبدیل', () => _processInput('number change')),
//                 _quickBtn('❌ منسوخ', () => _processInput('cancel')),
//               ]);
//             } else {
//               chips.addAll([
//                 _quickBtn('🛒 کارٹ',  () => _processInput('cart dikhao')),
//                 _quickBtn('🗑️ خالی',  () => _processInput('cart khali karo')),
//                 _quickBtn('📦 آرڈر',  () => _processInput('order karna hai')),
//                 _quickBtn('❌ منسوخ', () => _processInput('cancel')),
//               ]);
//             }

//             return SingleChildScrollView(
//               scrollDirection: Axis.horizontal,
//               child: Row(children: chips),
//             );
//           }),
//           const SizedBox(height: 16),

//           // Mic button
//           GestureDetector(
//             onTap: _startListening,
//             child: Obx(() {
//               final listening = _isListening;
//               final speaking  = _agent.isSpeaking.value;
//               return ScaleTransition(
//                 scale: listening ? _pulseAnim : const AlwaysStoppedAnimation(1.0),
//                 child: Container(
//                   width: 80, height: 80,
//                   decoration: BoxDecoration(
//                     gradient: LinearGradient(
//                       colors: speaking
//                           ? [const Color(0xFF2E7D32), const Color(0xFF4CAF50)]
//                           : listening
//                               ? [const Color(0xFFE53935), const Color(0xFFB71C1C)]
//                               : [const Color(0xFF4CAF50), const Color(0xFF2E7D32)],
//                       begin: Alignment.topLeft,
//                       end: Alignment.bottomRight,
//                     ),
//                     shape: BoxShape.circle,
//                     boxShadow: [
//                       BoxShadow(
//                         color: (listening
//                                 ? const Color(0xFFE53935)
//                                 : const Color(0xFF4CAF50))
//                             .withOpacity(0.45),
//                         blurRadius: listening ? 28 : 14,
//                         spreadRadius: listening ? 5 : 2,
//                       ),
//                     ],
//                   ),
//                   child: Icon(
//                     speaking ? Icons.volume_up_rounded
//                         : listening ? Icons.mic_rounded
//                         : Icons.mic_none_rounded,
//                     color: Colors.white, size: 36,
//                   ),
//                 ),
//               );
//             }),
//           ),
//           const SizedBox(height: 10),
//           Obx(() => Text(
//             _isListening
//                 ? 'روکنے کے لیے ٹیپ کریں'
//                 : _agent.isSpeaking.value
//                     ? 'روکنے کے لیے ٹیپ کریں'
//                     : 'بولنے کے لیے ٹیپ کریں',
//             style: const TextStyle(color: Colors.white54, fontSize: 12),
//           )),
//         ],
//       ),
//     );
//   }

//   Widget _quickBtn(String label, VoidCallback onTap) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         margin: const EdgeInsets.only(right: 8),
//         padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
//         decoration: BoxDecoration(
//           color: Colors.white.withOpacity(0.08),
//           borderRadius: BorderRadius.circular(20),
//           border: Border.all(color: Colors.white.withOpacity(0.15)),
//         ),
//         child: Text(label,
//             style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500)),
//       ),
//     );
//   }
// }

// class _Message {
//   final String text;
//   final bool   isUser;
//   _Message({required this.text, required this.isUser});
// }