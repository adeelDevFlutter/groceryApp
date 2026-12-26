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

  @override
Widget build(BuildContext context) {
  // CHHOTI DECODE: tasveer card ke size ke mutabiq decode ho,
  // poori bari nahi — scroll smooth, memory kam. LayoutBuilder
  // se asal jagah napte hain; product detail jaisi bari jagah
  // par size khud bara ho jata hai, tasveer saaf rehti hai.
  return LayoutBuilder(
    builder: (context, constraints) {
      final dpr = MediaQuery.of(context).devicePixelRatio;
      // width/height double.infinity bhi ho sakta hai (card
      // mein aisa hai) — tab constraints wala size lo.
      final boxWidth =
          (widget.width != null && widget.width!.isFinite)
              ? widget.width!
              : (constraints.maxWidth.isFinite
                  ? constraints.maxWidth
                  : 400.0);
      final boxHeight =
          (widget.height != null && widget.height!.isFinite)
              ? widget.height!
              : (constraints.maxHeight.isFinite
                  ? constraints.maxHeight
                  : boxWidth);
      // Bohat chhoti decode se tasveer dhundli na ho, is liye
      // kam-az-kam 200px, zyada-se-zyada 1200px.
      final memWidth =
          (boxWidth * dpr).round().clamp(200, 1200);
      final memHeight =
          (boxHeight * dpr).round().clamp(200, 1200);

      final bool isAsset = widget.imageUrl.startsWith('assets/');

      Widget image;

      if (isAsset) {
        image = Image.asset(
          widget.imageUrl,
          key: ValueKey(widget.imageUrl),
          width: widget.width,
          height: widget.height,
          fit: widget.fit,
          cacheWidth: memWidth,
          cacheHeight: memHeight,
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
          memCacheWidth: memWidth,
          memCacheHeight: memHeight,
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
    },
  );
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
    return LayoutBuilder(
      builder: (context, constraints) {
        final h = height ?? constraints.maxHeight;
        final w = width ?? constraints.maxWidth;
        // OVERFLOW FIX (2026-12-11): the full icon (26) + gap
        // (6) + Retry button (~26) is 58px tall — in a 56x56
        // order thumbnail (order_view.dart) that overflowed by
        // 2px (RenderFlex overflow on /orders) whenever an
        // item image failed to load. In a small box show only
        // a smaller icon; the whole widget stays tappable so
        // Retry still works. Large boxes keep the old layout.
        final compact =
            (h.isFinite && h < 64) || (w.isFinite && w < 64);
        final iconSize = compact
            ? (h.isFinite ? (h * 0.4).clamp(12.0, 20.0).toDouble() : 20.0)
            : 26.0;
        final content = compact
            ? Icon(
                Icons.image_not_supported_outlined,
                color: Colors.grey,
                size: iconSize,
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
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
              );
        return GestureDetector(
          onTap: onRetry,
          child: Container(
            width: width,
            height: height,
            color: const Color(0xFFF0F0F0),
            alignment: Alignment.center,
            child: content,
          ),
        );
      },
    );
  }
}