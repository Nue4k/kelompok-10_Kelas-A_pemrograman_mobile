import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../data/models/enums.dart';
import '../theme/app_colors.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status, this.small = false});

  final TaskStatus status;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final config = _config(status);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: small ? 7 : 10,
        vertical: small ? 2 : 4,
      ),
      decoration: BoxDecoration(
        color: config.bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        config.label,
        style: GoogleFonts.poppins(
          fontSize: small ? 10 : 11,
          fontWeight: FontWeight.w600,
          color: config.fg,
        ),
      ),
    );
  }

  _StatusConfig _config(TaskStatus status) {
    switch (status) {
      case TaskStatus.todo:
        return _StatusConfig(
          label: 'To Do',
          bg: const Color(0xFFF3F4F6),
          fg: AppColors.statusTodo,
        );
      case TaskStatus.inProgress:
        return _StatusConfig(
          label: 'On Progress',
          bg: AppColors.statBlue,
          fg: AppColors.statBlueFg,
        );
      case TaskStatus.inReview:
        return _StatusConfig(
          label: 'Review',
          bg: const Color(0xFFFFF8E1),
          fg: AppColors.statusInReview,
        );
      case TaskStatus.revision:
        return _StatusConfig(
          label: 'Revisi',
          bg: const Color(0xFFFFEBEB),
          fg: AppColors.statusRevision,
        );
      case TaskStatus.done:
        return _StatusConfig(
          label: 'Selesai',
          bg: const Color(0xFFE6FAF4),
          fg: AppColors.statusDone,
        );
    }
  }
}

class _StatusConfig {
  final String label;
  final Color bg;
  final Color fg;
  const _StatusConfig({required this.label, required this.bg, required this.fg});
}
