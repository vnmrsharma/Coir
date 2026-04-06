import 'package:flutter/material.dart';

/// Small brand mark: interconnected nodes suggesting neighbours helping each other.
class CoireLogo extends StatelessWidget {
  const CoireLogo({super.key, this.size = 72});

  final double size;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Semantics(
      label: 'Coire',
      child: CustomPaint(
        size: Size(size, size),
        painter: _CoireLogoPainter(color: color),
      ),
    );
  }
}

class _CoireLogoPainter extends CustomPainter {
  _CoireLogoPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = size.shortestSide / 2;

    final ring = Paint()
      ..color = color.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.08;

    canvas.drawCircle(center, r * 0.92, ring);

    final nodePaint = Paint()..color = color;
    final linePaint = Paint()
      ..color = color.withValues(alpha: 0.45)
      ..strokeWidth = r * 0.06
      ..strokeCap = StrokeCap.round;

    final nr = r * 0.12;
    final d = r * 0.42;
    final top = center + Offset(0, -d);
    final bl = center + Offset(-d * 0.866, d * 0.5);
    final br = center + Offset(d * 0.866, d * 0.5);

    canvas.drawLine(top, bl, linePaint);
    canvas.drawLine(bl, br, linePaint);
    canvas.drawLine(br, top, linePaint);

    for (final p in [top, bl, br]) {
      canvas.drawCircle(p, nr, nodePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _CoireLogoPainter oldDelegate) =>
      oldDelegate.color != color;
}
