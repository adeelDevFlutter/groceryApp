// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:grocery_app/core/theme/app_colors.dart';

// class AppTextField extends StatefulWidget {
//   final TextEditingController controller;
//   final String label;
//   final String hint;
//   final IconData prefixIcon;
//   final bool isPassword;
//   final TextInputType keyboardType;
//   final List<TextInputFormatter>? inputFormatters;
//   final TextCapitalization textCapitalization;
//   final String? Function(String?)? validator;
//   final TextInputAction textInputAction;
//   final FocusNode? focusNode;
//   final FocusNode? nextFocusNode;
//   final int maxLines;

//   const AppTextField({
//     super.key,
//     required this.controller,
//     required this.label,
//     required this.hint,
//     required this.prefixIcon,
//     this.isPassword = false,
//     this.keyboardType = TextInputType.text,
//     this.inputFormatters,
//     this.textCapitalization = TextCapitalization.none,
//     this.validator,
//     this.textInputAction = TextInputAction.next,
//     this.focusNode,
//     this.nextFocusNode,
//     this.maxLines = 1,
//   });

//   @override
//   State<AppTextField> createState() => AppTextFieldState(); // ← public now
// }

// // ── Made public (no leading underscore) so screens can call
// //    .validate() on it via a GlobalKey<AppTextFieldState> ──
// class AppTextFieldState extends State<AppTextField> {
//   bool _obscure = true;
//   bool _isFocused = false;
//   String? _errorText;
//   bool _hasBeenSubmitted = false; // ← only true after first submit attempt

//   late final FocusNode _focus;

//   @override
//   void initState() {
//     super.initState();
//     _focus = widget.focusNode ?? FocusNode();
//     _focus.addListener(() {
//       setState(() => _isFocused = _focus.hasFocus);

//       // Only show an error on blur if the form has already been
//       // submitted once. Tabbing through empty fields before that
//       // shouldn't show any red errors.
//       if (!_focus.hasFocus && widget.validator != null && _hasBeenSubmitted) {
//         setState(() {
//           _errorText = widget.validator!(widget.controller.text);
//         });
//       }
//     });
//     widget.controller.addListener(_onTextChanged);
//   }

//   void _onTextChanged() {
//     // After a submit attempt, give live feedback as the user fixes things.
//     // Before a submit attempt, just stay silent.
//     if (_hasBeenSubmitted && widget.validator != null) {
//       setState(() {
//         _errorText = widget.validator!(widget.controller.text);
//       });
//     } else if (_errorText != null) {
//       setState(() => _errorText = null);
//     }
//   }

//   @override
//   void dispose() {
//     widget.controller.removeListener(_onTextChanged);
//     if (widget.focusNode == null) _focus.dispose();
//     super.dispose();
//   }

//   /// Called by the parent screen's submit button.
//   /// This is the ONLY place that flips _hasBeenSubmitted to true.
//   String? validate() {
//     _hasBeenSubmitted = true;
//     final error = widget.validator?.call(widget.controller.text);
//     setState(() => _errorText = error);
//     return error;
//   }

//   bool get hasError => _errorText != null;

//   @override
//   Widget build(BuildContext context) {
//     final hasError = _errorText != null;

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         // ── LABEL ──────────────────────────────────────
//         Text(
//           widget.label,
//           style: TextStyle(
//             fontSize: 13,
//             fontWeight: FontWeight.w700,
//             color: hasError
//                 ? const Color(0xFFE53935)
//                 : _isFocused
//                     ? const Color(0xFF4CAF50)
//                     : const Color(0xFF1A1A2E),
//           ),
//         ),
//         const SizedBox(height: 8),

//         // ── FIELD ──────────────────────────────────────
//         AnimatedContainer(
//           duration: const Duration(milliseconds: 200),
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(14),
//             boxShadow: _isFocused && !hasError
//                 ? [
//                     BoxShadow(
//                       color: const Color(0xFF4CAF50).withOpacity(0.12),
//                       blurRadius: 8,
//                       spreadRadius: 1,
//                     ),
//                   ]
//                 : [],
//           ),
//           child: TextFormField(
//             controller: widget.controller,
//             focusNode: _focus,
//             obscureText: widget.isPassword && _obscure,
//             keyboardType: widget.keyboardType,
//             inputFormatters: widget.inputFormatters,
//             textCapitalization: widget.textCapitalization,
//             textInputAction: widget.textInputAction,
//             maxLines: widget.isPassword ? 1 : widget.maxLines,
//             style: const TextStyle(
//               fontSize: 14,
//               fontWeight: FontWeight.w500,
//               color: Color(0xFF1A1A2E),
//             ),
//             onFieldSubmitted: (_) {
//               if (widget.nextFocusNode != null) {
//                 FocusScope.of(context).requestFocus(widget.nextFocusNode);
//               } else {
//                 _focus.unfocus();
//               }
//             },
//             validator: (v) {
//               // We handle display ourselves — Form.validate() alone won't
//               // surface anything; screens must call AppTextFieldState.validate().
//               return null;
//             },
//             decoration: InputDecoration(
//               hintText: widget.hint,
//               hintStyle: TextStyle(
//                 color: Colors.grey.shade400,
//                 fontSize: 13,
//                 fontWeight: FontWeight.w400,
//               ),
//               prefixIcon: Icon(
//                 widget.prefixIcon,
//                 color: hasError
//                     ? const Color(0xFFE53935)
//                     : _isFocused
//                         ? const Color(0xFF4CAF50)
//                         : Colors.grey.shade400,
//                 size: 20,
//               ),
//               suffixIcon: widget.isPassword
//                   ? IconButton(
//                       icon: Icon(
//                         _obscure
//                             ? Icons.visibility_outlined
//                             : Icons.visibility_off_outlined,
//                         color: Colors.grey.shade400,
//                         size: 20,
//                       ),
//                       onPressed: () => setState(() => _obscure = !_obscure),
//                     )
//                   : (widget.controller.text.isNotEmpty && _isFocused)
//                       ? IconButton(
//                           icon: Icon(Icons.close_rounded,
//                               color: Colors.grey.shade400, size: 18),
//                           onPressed: () => widget.controller.clear(),
//                         )
//                       : null,
//               filled: true,
//               fillColor: hasError
//                   ? const Color(0xFFFFF5F5)
//                   : AppColors.cardLight,
//               contentPadding:
//                   const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(14),
//                 borderSide: BorderSide.none,
//               ),
//               enabledBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(14),
//                 borderSide: BorderSide(
//                   color: hasError
//                       ? const Color(0xFFE53935).withOpacity(0.4)
//                       : Colors.grey.shade200,
//                   width: 1.5,
//                 ),
//               ),
//               focusedBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(14),
//                 borderSide: BorderSide(
//                   color: hasError
//                       ? const Color(0xFFE53935)
//                       : const Color(0xFF4CAF50),
//                   width: 2,
//                 ),
//               ),
//               errorBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(14),
//                 borderSide:
//                     const BorderSide(color: Color(0xFFE53935), width: 1.5),
//               ),
//               errorStyle: const TextStyle(height: 0, fontSize: 0),
//             ),
//           ),
//         ),

//         // ── ERROR MESSAGE ──────────────────────────────
//         AnimatedSize(
//           duration: const Duration(milliseconds: 200),
//           child: hasError
//               ? Padding(
//                   padding: const EdgeInsets.only(top: 6, left: 4),
//                   child: Row(
//                     children: [
//                       const Icon(Icons.error_outline_rounded,
//                           size: 13, color: Color(0xFFE53935)),
//                       const SizedBox(width: 4),
//                       Expanded(
//                         child: Text(
//                           _errorText!,
//                           style: const TextStyle(
//                             fontSize: 11,
//                             color: Color(0xFFE53935),
//                             fontWeight: FontWeight.w500,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 )
//               : const SizedBox.shrink(),
//         ),
//       ],
//     );
//   }
// }



import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppTextField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData prefixIcon;
  final bool isPassword;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final TextCapitalization textCapitalization;
  final String? Function(String?)? validator;
  final TextInputAction textInputAction;
  final FocusNode? focusNode;
  final FocusNode? nextFocusNode;
  final int maxLines;
  final Widget? suffix;

  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.prefixIcon,
    this.isPassword = false,
    this.keyboardType = TextInputType.text,
    this.inputFormatters,
    this.textCapitalization = TextCapitalization.none,
    this.validator,
    this.textInputAction = TextInputAction.next,
    this.focusNode,
    this.nextFocusNode,
    this.maxLines = 1,
    this.suffix,
  });

  @override
  State<AppTextField> createState() => AppTextFieldState();
}

class AppTextFieldState extends State<AppTextField> {
  bool _obscure = true;
  bool _isFocused = false;
  bool _hasBeenSubmitted = false;
  String? _errorText;

  late final FocusNode _focus;

  @override
  void initState() {
    super.initState();

    _focus = widget.focusNode ?? FocusNode();

    _focus.addListener(() {
      setState(() {
        _isFocused = _focus.hasFocus;
      });

      if (!_focus.hasFocus &&
          widget.validator != null &&
          _hasBeenSubmitted) {
        setState(() {
          _errorText = widget.validator!(widget.controller.text);
        });
      }
    });

    widget.controller.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    if (_hasBeenSubmitted && widget.validator != null) {
      setState(() {
        _errorText = widget.validator!(widget.controller.text);
      });
    } else if (_errorText != null) {
      setState(() {
        _errorText = null;
      });
    }

    setState(() {});
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);

    if (widget.focusNode == null) {
      _focus.dispose();
    }

    super.dispose();
  }

  String? validate() {
    _hasBeenSubmitted = true;

    final error = widget.validator?.call(widget.controller.text);

    setState(() {
      _errorText = error;
    });

    return error;
  }

  bool get hasError => _errorText != null;

  @override
  Widget build(BuildContext context) {
    final hasError = _errorText != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: hasError
                ? const Color(0xFFE53935)
                :
               _isFocused
                    ? const Color(0xFF4CAF50)
                    :
                 const Color(0xFF1A1A2E),
          ),
        ),

        const SizedBox(height: 8),

        AnimatedContainer(
  duration: const Duration(milliseconds: 200),
  decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(14),
    boxShadow: _isFocused && !hasError
        ? [
            BoxShadow(
              color: const Color(0xFF4CAF50).withOpacity(0.12),
              blurRadius: 8,
              spreadRadius: 1,
            ),
          ]
        : [],
  ),
          child: TextFormField(
            controller: widget.controller,
            focusNode: _focus,
            obscureText: widget.isPassword && _obscure,
            keyboardType: widget.keyboardType,
            inputFormatters: widget.inputFormatters,
            textCapitalization: widget.textCapitalization,
            textInputAction: widget.textInputAction,
            maxLines: widget.isPassword ? 1 : widget.maxLines,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF1A1A2E),
            ),
            onFieldSubmitted: (_) {
              if (widget.nextFocusNode != null) {
                FocusScope.of(context).requestFocus(widget.nextFocusNode);
              } else {
                _focus.unfocus();
              }
            },
            validator: (_) => null,
            decoration: InputDecoration(
              hintText: widget.hint,
              hintStyle: const TextStyle(
                color: Colors.grey,
                fontSize: 14,
              ),
          
              prefixIcon: Icon(
                widget.prefixIcon,
                color: Colors.grey,
                size: 20,
              ),
          
              suffixIcon: widget.isPassword
                  ? IconButton(
                      icon: Icon(
                        _obscure
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: Colors.grey,
                        size: 20,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscure = !_obscure;
                        });
                      },
                    )
                  : widget.suffix,
          
              filled: true,
              fillColor: Colors.white,
          
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 16,
              ),
          
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: hasError
                      ? const Color(0xFFE53935)
                      : const Color(0xFFE0E0E0),
                ),
              ),
          
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: hasError
                      ? const Color(0xFFE53935)
                      : const Color(0xFFE0E0E0),
                ),
              ),
          
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: hasError
                      ? const Color(0xFFE53935)
                      : const Color(0xFF4CAF50),
                  width: 1.5,
                ),
              ),
          
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: Color(0xFFE53935),
                  width: 1.5,
                ),
              ),
          
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: Color(0xFFE53935),
                  width: 1.5,
                ),
              ),
          
              errorStyle: const TextStyle(
                height: 0,
                fontSize: 0,
              ),
            ),
          ),
        ),

        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          child: hasError
              ? Padding(
                  padding: const EdgeInsets.only(
                    top: 6,
                    left: 4,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        size: 13,
                        color: Color(0xFFE53935),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          _errorText!,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFFE53935),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}