// FIX (muse branch, search Fix 1): search fires ONCE per pause in
// typing — only the 300ms-debounced controller listener below calls
// widget.onChanged. The TextField's own onChanged used to fire
// immediately on every keystroke AND the listener fired again after
// the debounce, so every letter searched twice (double Appwrite
// reads). Do NOT re-add onChanged to the TextField.
import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/language_controller.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class AppSearchBar extends StatefulWidget {
  final String hintText;
  final VoidCallback? onTap;
  final ValueChanged<String>? onChanged;
  final TextEditingController? controller;
  final bool readOnly;
  final EdgeInsetsGeometry? margin;
  final bool showMic;

  const AppSearchBar({
    super.key,
    this.hintText = "Search...",
    this.onTap,
    this.onChanged,
    this.controller,
    this.readOnly = false,
    this.margin,
    this.showMic = true,
  });

  @override
  State<AppSearchBar> createState() => _AppSearchBarState();
}

class _AppSearchBarState extends State<AppSearchBar>
    with SingleTickerProviderStateMixin {
  late final stt.SpeechToText _speech;
  late final TextEditingController _controller;
  late final AnimationController _pulseCtrl;

  bool _speechAvailable = false;
  bool _isListening = false;
  bool _isInitializing = false;
  Timer? _speechTimer;
  Timer? _debounceTimer;
  double _soundLevel = 0.0;

  // Last text already sent to widget.onChanged. The debounced
  // listener and the clear button can both fire for the same text;
  // this stops the same query from searching twice.
  String _lastFiredText = '';

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController();
    _controller.addListener(_handleTextChange);

    _speech = stt.SpeechToText();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..repeat(reverse: true);

    _initSpeech();
  }

  void _handleTextChange() {
    if (mounted) setState(() {});

    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      _fireChanged(_controller.text);
    });
  }

  /// Single place that reports a search query to the parent.
  /// Fires only when the text actually changed, so the debounced
  /// listener, the clear button and voice input can never cause
  /// the same search to run twice.
  void _fireChanged(String text) {
    if (text == _lastFiredText) return;
    _lastFiredText = text;
    widget.onChanged?.call(text);
  }

  Future<void> _initSpeech() async {
    if (_isInitializing) return;
    _isInitializing = true;

    try {
      debugPrint('🎤 Initializing speech...');
      
      final available = await _speech.initialize(
        onStatus: _onSpeechStatus,
        onError: (error) {
          debugPrint('❌ Speech error: ${error.errorMsg}');
          if (mounted) {
            setState(() {
              _isListening = false;
              _speechAvailable = false;
            });
          }
        },
        debugLogging: true,
      );
      
      debugPrint('🎤 Speech initialized: $available');
      
      if (mounted) {
        setState(() => _speechAvailable = available);
      }
    } catch (e) {
      debugPrint('❌ Speech init error: $e');
      if (mounted) {
        setState(() => _speechAvailable = false);
      }
    } finally {
      _isInitializing = false;
    }
  }

  void _onSpeechStatus(String status) {
    debugPrint("🎤 Speech Status: $status");

    if (status == 'done' ||
        status == 'notListening' ||
        status == 'doneNoResult') {
      _speechTimer?.cancel();

      if (mounted) {
        setState(() {
          _isListening = false;
          _soundLevel = 0.0;
        });
      }
    }
  }

  String _getLocale() {
    try {
      final isUrdu = Get.find<LanguageController>().isUrdu.value;
      return isUrdu ? 'ur_PK' : 'en_US';
    } catch (e) {
      return 'en_US';
    }
  }

  Future<void> _toggleListening() async {
    if (!_speechAvailable) {
      _showSnack('Initializing voice search...');
      await _initSpeech();
      
      if (!_speechAvailable) {
        _showSnack('Voice search isn\'t available on this device.');
        return;
      }
    }

    if (_isListening) {
      _speechTimer?.cancel();
      await _speech.stop();

      if (mounted) {
        setState(() {
          _isListening = false;
          _soundLevel = 0.0;
        });
      }
      return;
    }

    final locale = _getLocale();
    debugPrint('🎤 Starting speech with locale: $locale');

    setState(() {
      _isListening = true;
      _soundLevel = 0.0;
    });

    _speechTimer?.cancel();
    _speechTimer = Timer(const Duration(seconds: 10), () async {
      if (_speech.isListening) {
        debugPrint('⏰ Auto-stopping speech recognition');
        await _speech.stop();
        if (mounted) {
          setState(() {
            _isListening = false;
            _soundLevel = 0.0;
          });
        }
      }
    });

    try {
      await _speech.listen(
        onResult: (result) {
          debugPrint('🎤 Result: ${result.recognizedWords} (final: ${result.finalResult})');
          
          final recognizedWords = result.recognizedWords;
          
          if (recognizedWords.isNotEmpty) {
            _controller.text = recognizedWords;
            _controller.selection = TextSelection.fromPosition(
              TextPosition(offset: _controller.text.length),
            );

            // No direct onChanged call here: setting
            // _controller.text fires the listener above, which
            // reports the words once after the 300ms debounce.
            // Calling onChanged here too would search twice.
          }

          if (result.finalResult) {
            _speechTimer?.cancel();
            _speech.stop();
            if (mounted) {
              setState(() {
                _isListening = false;
                _soundLevel = 0.0;
              });
            }
          }
        },
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 5),
        cancelOnError: true,
        partialResults: true,
        localeId: locale,
        onSoundLevelChange: (level) {
          if (mounted) {
            setState(() {
              _soundLevel = level;
            });
          }
        },
      );
    } catch (e) {
      debugPrint('❌ Speech listen error: $e');
      if (mounted) {
        setState(() {
          _isListening = false;
          _soundLevel = 0.0;
        });
        _showSnack('Voice search failed. Please try again.');
      }
    }
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _speechTimer?.cancel();
    _controller.removeListener(_handleTextChange);
    _pulseCtrl.dispose();
    if (widget.controller == null) _controller.dispose();
    _speech.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TapRegion(
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Material(
          elevation: 2,
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(10),
          child: TextField(
            controller: _controller,
            readOnly: widget.readOnly,
            onTap: widget.onTap,
            // FIX (muse branch, search Fix 1): NO onChanged here.
            // The debounced controller listener above is the only
            // path that reports text changes — otherwise every
            // keystroke searched twice (immediately + after 300ms).
            decoration: InputDecoration(
              hintText: _isListening ? 'Listening...' : widget.hintText,
              filled: true,
              fillColor: Theme.of(context).colorScheme.surface,
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 15),
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_controller.text.isNotEmpty)
                    GestureDetector(
                      onTap: () {
                        _controller.clear();
                        // The listener will also fire for the
                        // cleared text, but _fireChanged dedupes
                        // it, so the empty search runs once.
                        _fireChanged('');
                      },
                      child: const Icon(Icons.close_rounded),
                    ),
                  if (widget.showMic) const SizedBox(width: 4),
                  if (widget.showMic) _buildMicButton(),
                  const SizedBox(width: 8),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMicButton() {
    final isUrdu = Get.find<LanguageController>().isUrdu.value;
    final tooltip = isUrdu ? 'آواز سے تلاش کریں' : 'Voice search';
    
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _toggleListening,
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            // Only show background when listening
            color: _isListening
                ? Colors.green.withOpacity(0.15)
                : Colors.transparent,
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Icon(
              _isListening ? Icons.mic : Icons.mic_none,
              key: ValueKey<bool>(_isListening),
              color: _isListening 
                  ? Colors.green 
                  : Colors.grey.shade400,
              size: 22,
            ),
          ),
        ),
      ),
    );
  }
}

