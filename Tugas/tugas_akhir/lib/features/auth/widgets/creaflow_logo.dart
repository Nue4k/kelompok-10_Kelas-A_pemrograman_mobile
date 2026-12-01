import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Warna lambang merek, hanya dipakai oleh logo.
const _logoViolet = Color(0xFF5B5BD6);
const _logoTeal = Color(0xFF2FC6A4);

/// Logo CreaFlow: lambang dua panah melingkar + tulisan "CreaFlow".
/// Dipakai di Splash dan Login.
class CreaFlowLogo extends StatelessWidget {
  const CreaFlowLogo({super.key, this.markSize = 54, this.fontSize = 34});

  final double markSize;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    // Diperkecil otomatis agar tetap utuh di layar sempit.
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CreaFlowMark(size: markSize),
            SizedBox(width: markSize * 0.22),
            Text(
              'CreaFlow',
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.w700,
                color: _logoTeal,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lambang CreaFlow tanpa tulisan.
class CreaFlowMark extends StatelessWidget {
  const CreaFlowMark({super.key, this.size = 54});

  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.square(size), painter: const _MarkPainter());
  }
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.19;
    final arcRect = (Offset.zero & size).deflate(stroke * 1.1);

    _arrowArc(canvas, arcRect, stroke, _logoTeal, -115, 150);
    _arrowArc(canvas, arcRect, stroke, _logoViolet, 65, 150);
  }

  /// Satu busur dengan kepala panah segitiga di ujungnya.
  void _arrowArc(
    Canvas canvas,
    Rect rect,
    double stroke,
    Color color,
    double startDeg,
    double sweepDeg,
  ) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    final start = startDeg * math.pi / 180;
    final sweep = sweepDeg * math.pi / 180;
    canvas.drawArc(rect, start, sweep, false, paint);

    final end = start + sweep;
    final radius = rect.width / 2;
    final tip = rect.center + Offset(math.cos(end), math.sin(end)) * radius;
    final tangent = Offset(-math.sin(end), math.cos(end));
    final normal = Offset(math.cos(end), math.sin(end));
    final head = stroke * 1.05;

    final path = Path()
      ..moveTo(tip.dx + tangent.dx * head, tip.dy + tangent.dy * head)
      ..lineTo(tip.dx + normal.dx * head, tip.dy + normal.dy * head)
      ..lineTo(tip.dx - normal.dx * head, tip.dy - normal.dy * head)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _MarkPainter oldDelegate) => false;
}
