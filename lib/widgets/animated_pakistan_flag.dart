import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Smoothly waving Pakistani flag rendered with sine-wave cloth distortion
/// and subtle light/shadow shading.
class AnimatedPakistanFlag extends StatefulWidget {
  final double width;
  final double height;
  final BorderRadius? borderRadius;

  const AnimatedPakistanFlag({
    super.key,
    this.width = 76,
    this.height = 50,
    this.borderRadius,
  });

  @override
  State<AnimatedPakistanFlag> createState() => _AnimatedPakistanFlagState();
}

class _AnimatedPakistanFlagState extends State<AnimatedPakistanFlag>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width,
      height: widget.height + 10,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, __) {
          return CustomPaint(
            painter: _PakistanFlagPainter(
              phase: _controller.value * 2 * math.pi,
            ),
          );
        },
      ),
    );
  }
}

class _PakistanFlagPainter extends CustomPainter {
  final double phase;
  _PakistanFlagPainter({required this.phase});

  static const _pakGreen = Color(0xFF01411C);

  double _waveOffset(double t, double amplitude) {
    // Anchored near the pole (t = 0), waves stronger toward the fly end (t = 1).
    return math.sin(t * 2.2 * math.pi - phase) * amplitude * (0.2 + 0.8 * t);
  }

  @override
  void paint(Canvas canvas, Size size) {
    const poleWidth = 3.5;
    final flagLeft = poleWidth + 1.5;
    final flagWidth = size.width - flagLeft;
    final flagHeight = size.height - 10;
    const baseTop = 5.0;
    final amplitude = math.min(4.2, flagHeight * 0.085);

    // Draw flagpole
    final polePaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFF7D16B), Color(0xFFD49B1A), Color(0xFFF7D16B)],
      ).createShader(Rect.fromLTWH(0, 0, poleWidth, size.height));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0.5, 2, poleWidth, size.height - 2),
        const Radius.circular(2),
      ),
      polePaint,
    );
    // Pole finial ball
    canvas.drawCircle(
      const Offset(2.25, 2.5),
      2.6,
      Paint()..color = const Color(0xFFF2A900),
    );

    // Build waving cloth slices for smooth ripple + shading
    const slices = 32;
    final sliceW = flagWidth / slices;
    final whiteBoundary = 0.25;

    final clipPath = Path();
    for (int i = 0; i <= slices; i++) {
      final t = i / slices;
      final x = flagLeft + t * flagWidth;
      final y = baseTop + _waveOffset(t, amplitude);
      if (i == 0) {
        clipPath.moveTo(x, y);
      } else {
        clipPath.lineTo(x, y);
      }
    }
    for (int i = slices; i >= 0; i--) {
      final t = i / slices;
      final x = flagLeft + t * flagWidth;
      final y = baseTop + flagHeight + _waveOffset(t, amplitude);
      clipPath.lineTo(x, y);
    }
    clipPath.close();

    // Subtle drop shadow under the flag
    canvas.save();
    canvas.translate(0, 2);
    canvas.drawPath(
      clipPath,
      Paint()..color = Colors.black.withValues(alpha: 0.22),
    );
    canvas.restore();

    canvas.save();
    canvas.clipPath(clipPath);

    // Paint vertical strips (white hoist + Pakistan green field + wave shading)
    for (int i = 0; i < slices; i++) {
      final t0 = i / slices;
      final t1 = (i + 1) / slices;
      final x0 = flagLeft + t0 * flagWidth;
      final baseColor = t0 < whiteBoundary ? Colors.white : _pakGreen;

      // Derivative of wave gives light/shadow highlights
      final slope = math.cos(t0 * 2.2 * math.pi - phase);
      final shadeAlpha = (slope.abs() * 0.14).clamp(0.0, 0.14);
      final shadeColor = slope > 0
          ? Colors.white.withValues(alpha: shadeAlpha)
          : Colors.black.withValues(alpha: shadeAlpha * 1.25);

      final rect = Rect.fromLTWH(x0, 0, sliceW + 0.8, size.height);
      canvas.drawRect(rect, Paint()..color = baseColor);
      canvas.drawRect(rect, Paint()..color = shadeColor);

      // Suppress unused warning
      if (t1 < 0) break;
    }

    // Draw crescent and 5-pointed star in the green field, displaced by local wave
    const centerT = 0.625;
    final cx = flagLeft + centerT * flagWidth;
    final cy = baseTop + flagHeight * 0.5 + _waveOffset(centerT, amplitude);
    final outerR = flagHeight * 0.28;

    // Crescent using Path.combine (difference of two circles)
    final outerCircle = Path()
      ..addOval(Rect.fromCircle(center: Offset(cx, cy), radius: outerR));
    final innerCircle = Path()
      ..addOval(Rect.fromCircle(
        center: Offset(cx + outerR * 0.28, cy - outerR * 0.18),
        radius: outerR * 0.84,
      ));
    final crescent = Path.combine(
      PathOperation.difference,
      outerCircle,
      innerCircle,
    );
    canvas.drawPath(crescent, Paint()..color = Colors.white);

    // 5-pointed star
    final starCenter = Offset(cx + outerR * 0.62, cy - outerR * 0.36);
    final starR = outerR * 0.34;
    final starPath = _buildStarPath(starCenter, starR, starR * 0.42);
    canvas.drawPath(starPath, Paint()..color = Colors.white);

    canvas.restore();

    // Subtle crisp border on the waving outline
    canvas.drawPath(
      clipPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7
        ..color = Colors.white.withValues(alpha: 0.35),
    );
  }

  Path _buildStarPath(Offset center, double outerR, double innerR) {
    final path = Path();
    const points = 5;
    final startAngle = -math.pi / 2 + 0.15;
    for (int i = 0; i < points * 2; i++) {
      final r = i.isEven ? outerR : innerR;
      final angle = startAngle + (i * math.pi / points);
      final x = center.dx + r * math.cos(angle);
      final y = center.dy + r * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    return path;
  }

  @override
  bool shouldRepaint(covariant _PakistanFlagPainter oldDelegate) =>
      oldDelegate.phase != phase;
}
