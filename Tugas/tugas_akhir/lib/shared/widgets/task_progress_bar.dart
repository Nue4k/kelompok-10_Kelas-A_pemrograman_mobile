import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';

/// Progress bar bergaris miring dengan label persen, sesuai desain.
class TaskProgressBar extends StatelessWidget {
  const TaskProgressBar({super.key, required this.value, this.height = 14});

  /// 0.0 - 1.0
  final double value;
  final double height;

  @override
  Widget build(BuildContext context) {
    final v = value.clamp(0.0, 1.0);
    final label = Text(
      AppFormatters.percent(v),
      style: TextStyle(
        fontSize: height * 0.6,
        fontWeight: FontWeight.w700,
        color: v >= 0.2 ? Colors.white : AppColors.textSecondary,
      ),
    );

    return Semantics(
      label: 'Progres ${AppFormatters.percent(v)}',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(height / 2),
        child: SizedBox(
          height: height,
          child: Stack(
            children: [
              const Positioned.fill(
                child: ColoredBox(color: AppColors.progressTrack),
              ),
              FractionallySizedBox(
                widthFactor: v,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    gradient: AppColors.progressGradient,
                  ),
                  child: CustomPaint(painter: _StripePainter()),
                ),
              ),
              Positioned.fill(
                child: Align(
                  alignment: v >= 0.2
                      ? Alignment(v * 2 - 1, 0) // ujung kanan isian
                      : Alignment.centerLeft,
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: v >= 0.2 ? 0 : 6,
                      right: v >= 0.2 ? 6 : 0,
                    ),
                    child: label,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StripePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..strokeWidth = 2.5;
    const gap = 8.0;
    for (double x = -size.height; x < size.width; x += gap) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
