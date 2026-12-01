import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/task_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/models.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/pill_chip.dart';
import '../../../shared/widgets/task_progress_bar.dart';
import '../../../shared/widgets/user_avatar.dart';

/// Kartu tugas pada Tugas Overview:
/// jam tenggat (lingkaran + garis) di kiri, lalu judul, prioritas, progres
/// dengan chip tahap (Brief/Design/Review/Selesai), dan penanggung jawab.
class TaskTimelineTile extends StatelessWidget {
  const TaskTimelineTile({
    super.key,
    required this.task,
    required this.assignees,
    this.showDate = false,
    this.onTap,
  });

  final Task task;
  final List<AppUser> assignees;

  /// Tampilkan tanggal di bawah jam (saat hasil pencarian lintas hari).
  final bool showDate;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: AppCard(
        onTap: onTap,
        radius: 12,
        padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _TimeColumn(deadline: task.deadline, showDate: showDate),
              const SizedBox(width: 12),
              Expanded(
                child: _TaskInfo(task: task, assignees: assignees),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimeColumn extends StatelessWidget {
  const _TimeColumn({required this.deadline, required this.showDate});

  final DateTime deadline;
  final bool showDate;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 50,
      child: Column(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border, width: 1.2),
            ),
            child: Text(
              AppFormatters.compactTime(deadline),
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
            ),
          ),
          if (showDate) ...[
            const SizedBox(height: 4),
            Text(
              '${deadline.day}/${deadline.month}',
              style: const TextStyle(
                fontSize: 10,
                color: AppColors.textSecondary,
              ),
            ),
          ],
          Expanded(
            child: Container(
              width: 1,
              margin: const EdgeInsets.only(top: 4),
              color: AppColors.border,
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskInfo extends StatelessWidget {
  const _TaskInfo({required this.task, required this.assignees});

  final Task task;
  final List<AppUser> assignees;

  @override
  Widget build(BuildContext context) {
    final cancelled = task.status == TaskStatus.cancelled;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Judul + prioritas + tombol buka
        Row(
          children: [
            Flexible(
              child: Text(
                task.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  decoration: cancelled ? TextDecoration.lineThrough : null,
                  color: cancelled
                      ? AppColors.textSecondary
                      : AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 6),
            PillChip(
              label: task.priority.label,
              color: task.priority.color,
              background: task.priority.background,
              outlined: true,
            ),
            const SizedBox(width: 6),
            const Spacer(),
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: const Color(0xFFF1F4F8),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.north_east_rounded,
                size: 16,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Progres + chip tahap
        Row(
          children: [
            Expanded(child: TaskProgressBar(value: task.progress, height: 20)),
            const SizedBox(width: 6),
            cancelled
                ? const _StageChip(
                    label: 'Batal',
                    color: AppColors.textSecondary,
                    background: Color(0xFFF1F3F5),
                  )
                : _StageChip(
                    label: task.stage.label,
                    color: task.stage.color,
                    background: task.stage.background,
                  ),
          ],
        ),
        const SizedBox(height: 12),

        // Penanggung jawab
        Row(
          children: [
            if (assignees.isEmpty)
              const Text(
                'Belum ada penanggung jawab',
                style: TextStyle(fontSize: 10.5, color: AppColors.textHint),
              )
            else ...[
              for (final u in assignees.take(3))
                Padding(
                  padding: const EdgeInsets.only(right: 2),
                  child: UserAvatar(user: u, size: 20),
                ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  assignees.length == 1
                      ? assignees.first.firstName
                      : '${assignees.first.firstName} '
                            '+${assignees.length - 1}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// Chip kotak di kanan progress bar.
class _StageChip extends StatelessWidget {
  const _StageChip({
    required this.label,
    required this.color,
    required this.background,
  });

  final String label;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 22,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color, width: 1),
      ),
      child: Text(
        label,
        maxLines: 1,
        style: TextStyle(
          fontSize: 11,
          color: color,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
