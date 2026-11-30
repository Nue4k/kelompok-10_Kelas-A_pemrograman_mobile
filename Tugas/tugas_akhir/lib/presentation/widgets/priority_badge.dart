import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../data/models/enums.dart';
import '../theme/app_colors.dart';

class PriorityBadge extends StatelessWidget {
  const PriorityBadge({super.key, required this.priority, this.small = false});

  final TaskPriority priority;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final config = _config(priority);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: small ? 6 : 8,
        vertical: small ? 2 : 3,
      ),
      decoration: BoxDecoration(
        color: config.bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.flag_rounded, size: small ? 10 : 12, color: config.fg),
          const SizedBox(width: 3),
          Text(
            config.label,
            style: GoogleFonts.poppins(
              fontSize: small ? 9 : 11,
              fontWeight: FontWeight.w600,
              color: config.fg,
            ),
          ),
        ],
      ),
    );
  }

  _PriorityConfig _config(TaskPriority p) {
    switch (p) {
      case TaskPriority.low:
        return _PriorityConfig(
          label: 'Low',
          bg: const Color(0xFFE6FAF4),
          fg: AppColors.priorityLow,
        );
      case TaskPriority.medium:
        return _PriorityConfig(
          label: 'Medium',
          bg: const Color(0xFFFFF8E1),
          fg: AppColors.priorityMedium,
        );
      case TaskPriority.high:
        return _PriorityConfig(
          label: 'High',
          bg: const Color(0xFFFFEBEB),
          fg: AppColors.priorityHigh,
        );
    }
  }
}

class _PriorityConfig {
  final String label;
  final Color bg;
  final Color fg;
  const _PriorityConfig(
      {required this.label, required this.bg, required this.fg});
}
