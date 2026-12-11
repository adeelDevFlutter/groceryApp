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

