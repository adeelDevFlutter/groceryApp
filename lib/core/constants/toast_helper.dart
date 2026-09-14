// // lib/core/helpers/toast_helper.dart
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';

// class ToastHelper {
//   /// Shows a toast that survives Get.back() by using a raw OverlayEntry
//   /// above the navigator — not tied to any route.
//   static void show({
//     required String message,
//     required String title,
//     required Color  color,
//     required IconData icon,
//     Duration duration = const Duration(seconds: 3),
//   }) {
//     final overlay = Get.overlayContext == null
//         ? null
//         : Overlay.of(Get.overlayContext!);

//     if (overlay == null) {
//       // Safety fallback — won't happen in normal app flow
//       Get.snackbar(title, message,
//           backgroundColor: color,
//           colorText: Colors.white,
//           snackPosition: SnackPosition.TOP,
//           margin: const EdgeInsets.all(16),
//           borderRadius: 16);
//       return;
//     }

//     late OverlayEntry entry;
//     entry = OverlayEntry(
//       builder: (_) => _Toast(
//         title:    title,
//         message:  message,
//         color:    color,
//         icon:     icon,
//         duration: duration,
//         onDone:   () => entry.remove(),
//       ),
//     );
//     overlay.insert(entry);
//   }

//   // ── Shorthand methods ────────────────────────────────

//   static void success(String message, {String title = '✅ Success'}) => show(
//     title: title, message: message,
//     color: const Color(0xFF4CAF50),
//     icon:  Icons.check_circle_outline_rounded,
//   );

//   static void error(String message, {String title = '❌ Error'}) => show(
//     title: title, message: message,
//     color: const Color(0xFFE53935),
//     icon:  Icons.error_outline_rounded,
//   );

//   static void warning(String message, {String title = '⚠️ Warning'}) => show(
//     title: title, message: message,
//     color: const Color(0xFFFF9800),
//     icon:  Icons.warning_amber_rounded,
//   );
// }

// // ── Private self-dismissing toast widget ─────────────────
// class _Toast extends StatefulWidget {
//   final String    title;
//   final String    message;
//   final Color     color;
//   final IconData  icon;
//   final Duration  duration;
//   final VoidCallback onDone;

//   const _Toast({
//     required this.title,
//     required this.message,
//     required this.color,
//     required this.icon,
//     required this.duration,
//     required this.onDone,
//   });

//   @override
//   State<_Toast> createState() => _ToastState();
// }

// class _ToastState extends State<_Toast> with SingleTickerProviderStateMixin {
//   late final AnimationController _ctrl;
//   late final Animation<Offset>   _slide;
//   late final Animation<double>   _fade;

//   @override
//   void initState() {
//     super.initState();
//     _ctrl = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 350),
//     );
//     _slide = Tween<Offset>(
//       begin: const Offset(0, -1.5),
//       end:   Offset.zero,
//     ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutBack));

//     _fade = Tween<double>(begin: 0, end: 1)
//         .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));

//     _ctrl.forward();
//     Future.delayed(widget.duration, _dismiss);
//   }

//   Future<void> _dismiss() async {
//     if (!mounted) return;
//     await _ctrl.reverse();
//     widget.onDone();
//   }

//   @override
//   void dispose() {
//     _ctrl.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final top = MediaQuery.of(context).padding.top;
//     return Positioned(
//       top: top + 12,
//       left: 16,
//       right: 16,
//       child: SlideTransition(
//         position: _slide,
//         child: FadeTransition(
//           opacity: _fade,
//           child: Material(
//             color: Colors.transparent,
//             child: GestureDetector(
//               onTap: _dismiss,
//               child: Container(
//                 padding: const EdgeInsets.symmetric(
//                     horizontal: 16, vertical: 14),
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(16),
//                   border: Border.all(
//                       color: widget.color.withOpacity(0.3), width: 1.5),
//                   boxShadow: [
//                     BoxShadow(
//                       color:  widget.color.withOpacity(0.15),
//                       blurRadius: 16,
//                       offset: const Offset(0, 4),
//                     ),
//                     BoxShadow(
//                       color:  Colors.black.withOpacity(0.06),
//                       blurRadius: 10,
//                       offset: const Offset(0, 2),
//                     ),
//                   ],
//                 ),
//                 child: Row(
//                   children: [
//                     Container(
//                       width: 40, height: 40,
//                       decoration: BoxDecoration(
//                         color: widget.color.withOpacity(0.1),
//                         shape: BoxShape.circle,
//                       ),
//                       child: Icon(widget.icon,
//                           color: widget.color, size: 22),
//                     ),
//                     const SizedBox(width: 12),
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           Text(widget.title,
//                               style: TextStyle(
//                                   fontSize: 13,
//                                   fontWeight: FontWeight.w700,
//                                   color: widget.color)),
//                           if (widget.message.isNotEmpty) ...[
//                             const SizedBox(height: 2),
//                             Text(widget.message,
//                                 style: TextStyle(
//                                     fontSize: 12,
//                                     color: Colors.grey[600],
//                                     height: 1.3)),
//                           ],
//                         ],
//                       ),
//                     ),
//                     Icon(Icons.close_rounded,
//                         color: Colors.grey[400], size: 16),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }