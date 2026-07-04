import 'dart:async';

import 'package:flutter/material.dart';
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
  Timer? _speechTimer;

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
    if (mounted) setState(() {}); // rebuild so clear/mic icons update live
  }

  Future<void> _initSpeech() async {
    final available = await _speech.initialize(
      onStatus: _onSpeechStatus,
      onError: (error) {
        debugPrint('Speech error: ${error.errorMsg}');
        if (mounted) setState(() => _isListening = false);
      },
    );
    if (mounted) setState(() => _speechAvailable = available);
  }

  void _onSpeechStatus(String status) {
  debugPrint("Speech Status: $status");

  if (status == 'done' ||
      status == 'notListening' ||
      status == 'doneNoResult') {
    _speechTimer?.cancel();

    if (mounted) {
      setState(() => _isListening = false);
    }
  }
}

  // void _onSpeechStatus(String status) {
  //   if (status == 'notListening' || status == 'done') {
  //     if (mounted) setState(() => _isListening = false);
  //   }
  // }

  // Future<void> _toggleListening() async {
  //   if (!_speechAvailable) {
  //     _showSnack('Voice search isn\'t available on this device.');
  //     return;
  //   }

  //   if (_isListening) {
  //     await _speech.stop();
  //     setState(() => _isListening = false);
  //     return;
  //   }

  //   setState(() => _isListening = true);
  //   await _speech.listen(
  //     onResult: (result) {
  //       _controller.text = result.recognizedWords;
  //       _controller.selection = TextSelection.fromPosition(
  //         TextPosition(offset: _controller.text.length),
  //       );
  //       // 🔑 This is what actually triggers the search — make sure
  //       // whatever screen uses this bar passes a real onChanged.
  //       widget.onChanged?.call(result.recognizedWords);

  //       if (result.finalResult) {
  //         setState(() => _isListening = false);
  //       }
  //     },
  //     listenFor: const Duration(seconds: 15),
  //     pauseFor: const Duration(seconds: 3),
  //     localeId: 'en_US',
  //     cancelOnError: true,
  //   );
  // }


  Future<void> _toggleListening() async {
  if (!_speechAvailable) {
    _showSnack('Voice search isn\'t available on this device.');
    return;
  }

  // Stop if already listening
  if (_isListening) {
    _speechTimer?.cancel();
    await _speech.stop();

    if (mounted) {
      setState(() => _isListening = false);
    }
    return;
  }

  setState(() => _isListening = true);

  // Auto stop after 8 seconds
  _speechTimer?.cancel();
  _speechTimer = Timer(const Duration(seconds: 8), () async {
    if (_speech.isListening) {
      await _speech.stop();

      if (mounted) {
        setState(() => _isListening = false);
      }
    }
  });

  await _speech.listen(
    onResult: (result) {
      _controller.text = result.recognizedWords;
      _controller.selection = TextSelection.fromPosition(
        TextPosition(offset: _controller.text.length),
      );

      widget.onChanged?.call(result.recognizedWords);

      if (result.finalResult) {
        _speechTimer?.cancel();

        _speech.stop();

        if (mounted) {
          setState(() => _isListening = false);
        }
      }
    },
    listenFor: const Duration(seconds: 15),
    pauseFor: const Duration(seconds: 4),
    cancelOnError: true,
    partialResults: true,
    localeId: 'en_US',
  );
}

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  void dispose() {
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
      child: Container(
        margin: widget.margin,
        height: 50,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: TextField(
          controller: _controller,
          readOnly: widget.readOnly,
          onTap: widget.onTap,
          onChanged: widget.onChanged,
          decoration: InputDecoration(
            hintText: _isListening ? 'Listening...' : widget.hintText,
            border: InputBorder.none,
            prefixIcon: Icon(Icons.search, color: Colors.grey.shade400),
            suffixIcon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_controller.text.isNotEmpty)
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      _controller.clear();
                      widget.onChanged?.call('');
                    },
                    child: Icon(Icons.close_rounded,
                        color: Colors.grey.shade400, size: 18),
                  ),
                if (widget.showMic) const SizedBox(width: 4),
                if (widget.showMic) _buildMicButton(),
                const SizedBox(width: 6),
              ],
            ),
            contentPadding: const EdgeInsets.symmetric(vertical: 15),
          ),
        ),
      ),
    );
  }

  Widget _buildMicButton() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque, // ← stops tap from bubbling to onTap
      onTap: _toggleListening,
      child: AnimatedBuilder(
        animation: _pulseCtrl,
        builder: (context, child) {
          final scale = _isListening ? 1.0 + (_pulseCtrl.value * 0.15) : 1.0;
          return Transform.scale(
            scale: scale,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _isListening
                    ? const Color(0xFF4CAF50).withOpacity(0.12)
                    : Colors.transparent,
              ),
              child: Icon(
                _isListening ? Icons.mic : Icons.mic_none,
                color:
                    _isListening ? const Color(0xFF4CAF50) : Colors.grey.shade400,
                size: 22,
              ),
            ),
          );
        },
      ),
    );
  }
}