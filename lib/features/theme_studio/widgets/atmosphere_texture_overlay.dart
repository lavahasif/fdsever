import 'dart:math';
import 'package:flutter/material.dart';

/// Non-interactive atmospheric surface texture overlay (`grid`, `grain`, `scanlines`, `none`).
class AtmosphereTextureOverlay extends StatelessWidget {
  final String texture;
  final Brightness brightness;
  final Widget child;

  const AtmosphereTextureOverlay({
    super.key,
    required this.texture,
    required this.brightness,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    if (texture == 'none') return child;
    return Stack(
      children: [
        child,
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _AtmospherePainter(
                  texture: texture,
                  isDark: brightness == Brightness.dark,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AtmospherePainter extends CustomPainter {
  final String texture;
  final bool isDark;

  _AtmospherePainter({required this.texture, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    if (texture == 'grid') {
      final paint = Paint()
        ..color = (isDark ? Colors.white : Colors.black).withValues(alpha: 0.035)
        ..strokeWidth = 1;
      const step = 28.0;
      for (double x = 0; x < size.width; x += step) {
        canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
      }
      for (double y = 0; y < size.height; y += step) {
        canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
      }
    } else if (texture == 'scanlines') {
      final paint = Paint()
        ..color = (isDark ? Colors.black : Colors.black).withValues(alpha: isDark ? 0.14 : 0.04)
        ..strokeWidth = 1;
      for (double y = 0; y < size.height; y += 4) {
        canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
      }
    } else if (texture == 'grain') {
      final paint = Paint()
        ..color = (isDark ? Colors.white : Colors.black).withValues(alpha: 0.04)
        ..strokeWidth = 1.2;
      final rand = Random(42);
      final count = ((size.width * size.height) / 1400).clamp(150, 900).toInt();
      for (int i = 0; i < count; i++) {
        final dx = rand.nextDouble() * size.width;
        final dy = rand.nextDouble() * size.height;
        canvas.drawCircle(Offset(dx, dy), 0.7, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _AtmospherePainter oldDelegate) {
    return oldDelegate.texture != texture || oldDelegate.isDark != isDark;
  }
}
