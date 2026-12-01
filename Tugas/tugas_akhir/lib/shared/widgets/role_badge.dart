import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/models.dart';

/// Badge peran pengguna ("Project Manager" atau "Anggota Tim").
class RoleBadge extends StatelessWidget {
  const RoleBadge({super.key, required this.role, this.onDark = false});

  final UserRole role;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final isPm = role == UserRole.projectManager;

    final Color background;
    final Color foreground;
    final Color? borderColor;

    if (onDark) {
      background = isPm
          ? AppColors.reviewBg
          : const Color(0xFFE6FAF7);
      foreground = isPm
          ? const Color(0xFF854D0E)
          : const Color(0xFF0F766E);
      borderColor = null;
    } else {
      background = isPm ? AppColors.inProgressBg : AppColors.doneBg;
      foreground = isPm ? AppColors.primaryDark : const Color(0xFF0F766E);
      borderColor = (isPm ? AppColors.primary : AppColors.done).withValues(
        alpha: 0.25,
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
        border: borderColor == null ? null : Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isPm ? Icons.workspace_premium_rounded : Icons.person_rounded,
            size: 12,
            color: foreground,
          ),
          const SizedBox(width: 4),
          Text(
            role.label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: foreground,
            ),
          ),
        ],
      ),
    );
  }
}
