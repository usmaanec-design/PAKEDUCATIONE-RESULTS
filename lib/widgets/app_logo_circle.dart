import 'package:flutter/material.dart';

/// Displays the custom Pak Education & Result circular emblem logo cleanly
/// inside a full-circle view without cropping its outer green/gold ring.
class AppLogoCircle extends StatelessWidget {
  final double size;
  final double borderWidth;
  final bool showShadow;

  const AppLogoCircle({
    super.key,
    this.size = 38,
    this.borderWidth = 0,
    this.showShadow = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: showShadow
            ? [
                BoxShadow(
                  color: const Color(0xFF01411C).withValues(alpha: 0.32),
                  blurRadius: size * 0.22,
                  spreadRadius: 1,
                  offset: const Offset(0, 5),
                ),
              ]
            : null,
      ),
      child: ClipOval(
        child: Image.asset(
          'assets/app_logo.png',
          width: size,
          height: size,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => Container(
            color: const Color(0xFF0B5D3B),
            alignment: Alignment.center,
            child: Icon(
              Icons.school,
              color: Colors.white,
              size: size * 0.55,
            ),
          ),
        ),
      ),
    );
  }
}
