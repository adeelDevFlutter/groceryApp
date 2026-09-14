// lib/shared/widgets/app_network_image.dart
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class AppNetworkImage extends StatefulWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  const AppNetworkImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  @override
  State<AppNetworkImage> createState() => _AppNetworkImageState();
}

class _AppNetworkImageState extends State<AppNetworkImage> {
  int _retryKey = 0;

  // @override
  // Widget build(BuildContext context) {
  //   Widget image = CachedNetworkImage(
  //     key: ValueKey('${widget.imageUrl}_$_retryKey'),
  //     imageUrl: widget.imageUrl,
  //     width: widget.width,
  //     height: widget.height,
  //     fit: widget.fit,
  //     // ── shown while downloading first time ────────────
  //     placeholder: (_, __) => _Shimmer(
  //       width: widget.width,
  //       height: widget.height,
  //     ),
  //     // ── shown if download fails ────────────────────────
  //     errorWidget: (_, __, ___) => _RetryWidget(
  //       width: widget.width,
  //       height: widget.height,
  //       onRetry: () => setState(() => _retryKey++),
  //     ),
  //   );

  //   if (widget.borderRadius != null) {
  //     return ClipRRect(
  //       borderRadius: widget.borderRadius!,
  //       child: image,
  //     );
  //   }
  //   return image;
  // }

  @override
Widget build(BuildContext context) {
  final bool isAsset = widget.imageUrl.startsWith('assets/');

  Widget image;

  if (isAsset) {
    image = Image.asset(
      widget.imageUrl,
      key: ValueKey(widget.imageUrl),
      width: widget.width,
      height: widget.height,
      fit: widget.fit,
      errorBuilder: (_, __, ___) => _RetryWidget(
        width: widget.width,
        height: widget.height,
        onRetry: () {},
      ),
    );
  } else {
    image = CachedNetworkImage(
      key: ValueKey('${widget.imageUrl}_$_retryKey'),
      imageUrl: widget.imageUrl,
      width: widget.width,
      height: widget.height,
      fit: widget.fit,
      placeholder: (_, __) => _Shimmer(
        width: widget.width,
        height: widget.height,
      ),
      errorWidget: (_, __, ___) => _RetryWidget(
        width: widget.width,
        height: widget.height,
        onRetry: () => setState(() => _retryKey++),
      ),
    );
  }

  if (widget.borderRadius != null) {
    return ClipRRect(
      borderRadius: widget.borderRadius!,
      child: image,
    );
  }

  return image;
}
}

// ── SHIMMER ───────────────────────────────────────────────────
class _Shimmer extends StatefulWidget {
  final double? width;
  final double? height;
  const _Shimmer({this.width, this.height});

  @override
  State<_Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<_Shimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
    _anim = Tween(begin: 0.2, end: 0.5).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Container(
        width: widget.width,
        height: widget.height,
        color: Colors.grey.withOpacity(_anim.value),
      ),
    );
  }
}

// ── RETRY ─────────────────────────────────────────────────────
class _RetryWidget extends StatelessWidget {
  final double? width;
  final double? height;
  final VoidCallback onRetry;

  const _RetryWidget({
    this.width,
    this.height,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      color: const Color(0xFFF0F0F0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.image_not_supported_outlined,
            color: Colors.grey,
            size: 26,
          ),
          const SizedBox(height: 6),
          GestureDetector(
            onTap: onRetry,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFF4CAF50),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Retry',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}