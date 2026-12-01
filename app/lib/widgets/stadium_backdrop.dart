import 'package:flutter/material.dart';

import '../theme/usa94_theme.dart';

/// Red/blue night stadium atmosphere behind content.
class StadiumBackdrop extends StatelessWidget {
  const StadiumBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF0A1A3A),
                Usa94Colors.bg,
                Color(0xFF1A0A14),
              ],
            ),
          ),
        ),
        Positioned(
          top: -80,
          left: -40,
          child: IgnorePointer(
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Usa94Colors.royal.withValues(alpha: 0.22),
              ),
            ),
          ),
        ),
        Positioned(
          bottom: -60,
          right: -30,
          child: IgnorePointer(
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Usa94Colors.red.withValues(alpha: 0.14),
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(painter: _PitchLinesPainter()),
          ),
        ),
        child,
      ],
    );
  }
}

class _PitchLinesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Usa94Colors.gold.withValues(alpha: 0.05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final midY = size.height * 0.42;
    canvas.drawLine(Offset(24, midY), Offset(size.width - 24, midY), paint);
    canvas.drawCircle(Offset(size.width / 2, midY), 48, paint);
    canvas.drawRect(
      Rect.fromLTWH(24, 80, size.width - 48, size.height - 160),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
