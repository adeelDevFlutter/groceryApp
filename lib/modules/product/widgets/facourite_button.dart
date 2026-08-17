// // lib/shared/widgets/favourite_button.dart
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:grocery_app/controllers/favourate_controller.dart';
// import 'package:grocery_app/data/models/product_model.dart';

// class FavouriteButton extends StatefulWidget {
//   final ProductModel product;

//   /// Fixed-size circle (used in grid cards). If null, uses [padding] instead.
//   final double? size;

//   /// Used when [size] is null — wraps the icon with padding (used in
//   /// detail screen's top action buttons, matching circleButton style).
//   final EdgeInsetsGeometry padding;

//   final double borderRadius;
//   final double iconSize;
//   final Color backgroundColor;
//   final Color favColor;
//   final Color unfavColor;

//   const FavouriteButton({
//     super.key,
//     required this.product,
//     this.size,
//     this.padding = const EdgeInsets.all(12),
//     this.borderRadius = 18,
//     this.iconSize = 20,
//     this.backgroundColor = Colors.white,
//     this.favColor = Colors.red,
//     this.unfavColor = const Color(0xFF1A1A2E),
//   });

//   @override
//   State<FavouriteButton> createState() => _FavouriteButtonState();
// }

// class _FavouriteButtonState extends State<FavouriteButton>
//     with SingleTickerProviderStateMixin {
//   late final AnimationController _bounceCtrl;
//   late final Animation<double> _scaleAnim;

//   @override
//   void initState() {
//     super.initState();
//     _bounceCtrl = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 280),
//     );
//     _scaleAnim = TweenSequence([
//       TweenSequenceItem(
//         tween: Tween(begin: 1.0, end: 1.3)
//             .chain(CurveTween(curve: Curves.easeOut)),
//         weight: 50,
//       ),
//       TweenSequenceItem(
//         tween: Tween(begin: 1.3, end: 1.0)
//             .chain(CurveTween(curve: Curves.easeIn)),
//         weight: 50,
//       ),
//     ]).animate(_bounceCtrl);
//   }

//   @override
//   void dispose() {
//     _bounceCtrl.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return GetBuilder<FavouritesController>(
//       builder: (favCtrl) {
//         final isFav = favCtrl.isFavourite(widget.product.id);

//         return GestureDetector(
//           onTap: () {
//             favCtrl.toggleFavourite(widget.product);
//             _bounceCtrl.forward(from: 0);
//           },
//           child: ScaleTransition(
//             scale: _scaleAnim,
//             child: Container(
//               width: widget.size,
//               height: widget.size,
//               padding: widget.size == null ? widget.padding : null,
//               alignment: Alignment.center,
//               decoration: BoxDecoration(
//                 color: widget.backgroundColor.withOpacity(
//                   widget.backgroundColor == Colors.white ? 0.9 : 1.0,
//                 ),
//                 shape: widget.size != null
//                     ? BoxShape.circle
//                     : BoxShape.rectangle,
//                 borderRadius:
//                     widget.size != null ? null : BorderRadius.circular(widget.borderRadius),
//               ),
//               child: AnimatedSwitcher(
//                 duration: const Duration(milliseconds: 200),
//                 transitionBuilder: (child, anim) =>
//                     ScaleTransition(scale: anim, child: child),
//                 child: Icon(
//                   isFav ? Icons.favorite : Icons.favorite_border,
//                   key: ValueKey(isFav),
//                   size: widget.iconSize,
//                   color: isFav ? widget.favColor : widget.unfavColor,
//                 ),
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }
// }


// lib/shared/widgets/favourite_button.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/controllers/favourate_controller.dart';
import 'package:grocery_app/core/constants/app_colors.dart';
import 'package:grocery_app/core/theme/app_colors.dart';
import 'package:grocery_app/data/models/product_model.dart';

class FavouriteButton extends StatefulWidget {
  final ProductModel product;

  /// Fixed-size circle (used in grid cards). If null, uses [padding] instead.
  final double? size;

  /// Used when [size] is null — wraps the icon with padding (used in
  /// detail screen's top action buttons, matching circleButton style).
  final EdgeInsetsGeometry padding;

  final double borderRadius;
  final double iconSize;
  final Color backgroundColor;
  final Color favColor;
  final Color unfavColor;

  const FavouriteButton({
    super.key,
    required this.product,
    this.size,
    this.padding = const EdgeInsets.all(12),
    this.borderRadius = 18,
    this.iconSize = 20,
    this.backgroundColor = Colors.white,
    this.favColor = AppColors.error,
    this.unfavColor = const Color(0xFF1A1A2E),
  });

  @override
  State<FavouriteButton> createState() => _FavouriteButtonState();
}

class _FavouriteButtonState extends State<FavouriteButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bounceCtrl;
  late final Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _bounceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _scaleAnim = TweenSequence([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 1.3)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.3, end: 1.0)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 50,
      ),
    ]).animate(_bounceCtrl);
  }

  @override
  void dispose() {
    _bounceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return GetBuilder<FavouritesController>(
      builder: (favCtrl) {
        final isFav = favCtrl.isFavourite(widget.product.id);

        return GestureDetector(
          onTap: () {
            favCtrl.toggleFavourite(widget.product);
            _bounceCtrl.forward(from: 0);
          },
          child: ScaleTransition(
            scale: _scaleAnim,
            child: Container(
              width: widget.size,
              height: widget.size,
              padding: widget.size == null ? widget.padding : null,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: widget.backgroundColor == Colors.white
                    ? theme.cardColor.withOpacity(0.9)
                    : widget.backgroundColor,
                shape: widget.size != null
                    ? BoxShape.circle
                    : BoxShape.rectangle,
                borderRadius: widget.size != null
                    ? null
                    : BorderRadius.circular(widget.borderRadius),
                boxShadow: widget.backgroundColor == Colors.white
                    ? [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                transitionBuilder: (child, anim) =>
                    ScaleTransition(scale: anim, child: child),
                child: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  key: ValueKey(isFav),
                  size: widget.iconSize,
                  color: isFav ? widget.favColor : Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}