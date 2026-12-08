import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Minimal geometric corner diamond watermark (used on gradient top bars and
/// the clean white login surface, fading out on scroll).
class CornerDiamondsWatermark extends StatelessWidget {
  const CornerDiamondsWatermark({
    super.key,
    this.color = Colors.white,
    this.opacity = 0.16,
    this.alignment = Alignment.topRight,
    this.size = 160,
  });

  final Color color;
  final double opacity;
  final Alignment alignment;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (opacity <= 0.001) return const SizedBox.shrink();
    return IgnorePointer(
      child: Opacity(
        opacity: opacity.clamp(0.0, 1.0),
        child: Align(
          alignment: alignment,
          child: SizedBox(
            width: size,
            height: size,
            child: CustomPaint(
              painter: _DiamondsPainter(
                color: color,
                fromLeft: alignment.x < 0,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DiamondsPainter extends CustomPainter {
  const _DiamondsPainter({required this.color, required this.fromLeft});
  final Color color;
  final bool fromLeft;

  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()..style = PaintingStyle.fill;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = color.withValues(alpha: 0.45);

    void drawDiamond(Offset center, double r, double alpha) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(math.pi / 4);
      final rect = Rect.fromCenter(
        center: Offset.zero,
        width: r * 2,
        height: r * 2,
      );
      final rrect = RRect.fromRectAndRadius(rect, Radius.circular(r * 0.24));
      fill.color = color.withValues(alpha: alpha);
      canvas.drawRRect(rrect, fill);
      canvas.drawRRect(rrect, stroke);
      canvas.restore();
    }

    final anchorX = fromLeft ? size.width * 0.18 : size.width * 0.84;
    final step = fromLeft ? 1.0 : -1.0;

    drawDiamond(Offset(anchorX, size.height * 0.18), size.width * 0.36, 0.22);
    drawDiamond(
      Offset(anchorX + step * size.width * 0.28, size.height * 0.48),
      size.width * 0.22,
      0.34,
    );
    drawDiamond(
      Offset(anchorX + step * size.width * 0.08, size.height * 0.68),
      size.width * 0.12,
      0.48,
    );
  }

  @override
  bool shouldRepaint(_DiamondsPainter old) =>
      old.color != color || old.fromLeft != fromLeft;
}
