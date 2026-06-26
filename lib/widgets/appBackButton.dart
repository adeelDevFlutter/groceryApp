import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AppBackButton extends StatelessWidget {
  final VoidCallback? onTap;
  final Color backgroundColor;
  final Color iconColor;
  final double iconSize;
  final EdgeInsetsGeometry margin;
  final bool showShadow;

  const AppBackButton({
    super.key,
    this.onTap,
    this.backgroundColor = Colors.white,
    this.iconColor = const Color(0xFF1A1A2E),
    this.iconSize = 16,
    this.margin = const EdgeInsets.all(8),
    this.showShadow = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap ?? () => Get.back(),
      child: Container(
        margin: margin,
        decoration: BoxDecoration(
          color: backgroundColor,
          shape: BoxShape.circle,
          boxShadow: showShadow
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.07),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Icon(
          Icons.arrow_back_ios_new_rounded,
          size: iconSize,
          color: iconColor,
        ),
      ),
    );
  }
}