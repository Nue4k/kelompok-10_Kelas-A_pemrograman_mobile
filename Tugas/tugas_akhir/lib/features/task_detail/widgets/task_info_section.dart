import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/task_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/models.dart';
import '../../../shared/widgets/linkified_text.dart';
import '../../../shared/widgets/user_avatar.dart';

/// Warna latar kotak deskripsi & nilai info (biru sangat muda).
const _boxColor = Color(0xFFEEF3FC);

/// Bagian atas Detail Tugas: judul besar, kotak deskripsi, dan baris info
/// (Start Date, Deadline, Tags, Status, PIC) dengan nilai di dalam kotak.
class TaskInfoSection extends StatelessWidget {
  const TaskInfoSection({
    super.key,
    required this.task,
    required this.assignees,
  });

  final Task task;
  final List<AppUser> assignees;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            task.title,
            style: TextStyle(
              fontSize: 26,
              height: 1.2,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryDark,
              decoration: task.status == TaskStatus.cancelled
                  ? TextDecoration.lineThrough
                  : null,
            ),
          ),
          const SizedBox(height: 12),
          _DescriptionBox(text: task.description),
          const SizedBox(height: 16),
          _InfoRow(
            icon: Icons.calendar_month_rounded,
            label: 'Start Date',
            child: _ValuePill(text: AppFormatters.date(task.startDate)),
          ),
          _InfoRow(
            icon: Icons.event_rounded,
            label: 'Deadline',
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _ValuePill(
                  text: AppFormatters.date(task.deadline),
                  color: task.isOverdue ? AppColors.danger : null,
                ),
                _ValuePill(
                  text: AppFormatters.time(task.deadline),
                  color: task.isOverdue ? AppColors.danger : null,
                ),
              ],
            ),
          ),
          _InfoRow(
            icon: Icons.new_releases_rounded,
            label: 'Tags',
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _ValuePill(
                  text: task.priority.label,
                  color: task.priority.color,
                ),
                _ValuePill(text: task.category),
              ],
            ),
          ),
          _InfoRow(
            icon: Icons.contrast_rounded,
            label: 'Status',
            child: Row(
              children: [
                _StatusChip(task: task),
                const SizedBox(width: 8),
                Text(
                  AppFormatters.percent(task.progress),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          _InfoRow(
            icon: Icons.person_rounded,
            label: 'PIC',
            child: assignees.isEmpty
                ? const _ValuePill(text: '-')
                : Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final u in assignees)
                        _ValuePill(
                          leading: UserAvatar(user: u, size: 16),
                          text: u.firstName,
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _DescriptionBox extends StatelessWidget {
  const _DescriptionBox({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final empty = text.trim().isEmpty;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: _boxColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: empty
          ? const Text(
              'Tidak ada deskripsi.',
              style: TextStyle(
                fontSize: 12.5,
                fontStyle: FontStyle.italic,
                color: AppColors.textSecondary,
              ),
            )
          : LinkifiedText(
              text.trim(),
              style: const TextStyle(
                fontSize: 12.5,
                height: 1.45,
                color: AppColors.textPrimary,
              ),
            ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.child,
  });

  final IconData icon;
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.primaryDark),
          const SizedBox(width: 12),
          SizedBox(
            width: 88,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Align(alignment: Alignment.centerLeft, child: child),
          ),
        ],
      ),
    );
  }
}

/// Kotak nilai biru muda (tanggal, prioritas, kategori, nama).
class _ValuePill extends StatelessWidget {
  const _ValuePill({required this.text, this.color, this.leading});

  final String text;
  final Color? color;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: _boxColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 6)],
          // Flexible: di layar sempit teks dipotong "…" alih-alih meluap.
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: color ?? AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Chip tahap (Brief/Design/Review/Selesai) atau "Batal".
class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.task});

  final Task task;

  @override
  Widget build(BuildContext context) {
    final cancelled = task.status == TaskStatus.cancelled;
    final color = cancelled ? AppColors.textSecondary : task.stage.color;
    final background = cancelled
        ? const Color(0xFFF1F3F5)
        : task.stage.background;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color),
      ),
      child: Text(
        cancelled ? 'Batal' : task.stage.label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: color,
        ),
      ),
    );
  }
}
