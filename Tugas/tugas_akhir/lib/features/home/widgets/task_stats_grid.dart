import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/models/models.dart';

/// Ringkasan status tugas di Beranda: 4 kartu (Dikerjakan, Draf, Selesai, Batal)
/// untuk Project Manager, atau 2 kartu (Dikerjakan, Selesai) untuk Anggota Tim.
class TaskStatsGrid extends StatelessWidget {
  const TaskStatsGrid({
    super.key,
    required this.tasks,
    this.isProjectManager = true,
  });

  /// Tugas yang terlihat oleh pengguna saat ini.
  final List<Task> tasks;
  final bool isProjectManager;

  int _count(bool Function(TaskStatus s) test) =>
      tasks.where((t) => test(t.status)).length;

  @override
  Widget build(BuildContext context) {
    // "Dikerjakan" mencakup tugas yang sedang berjalan maupun menunggu review.
    final inProgress = _count(
      (s) => s == TaskStatus.inProgress || s == TaskStatus.review,
    );
    final draft = _count((s) => s == TaskStatus.draft);
    final done = _count((s) => s == TaskStatus.done);
    final cancelled = _count((s) => s == TaskStatus.cancelled);

    if (!isProjectManager) {
      return Row(
        children: [
          Expanded(
            child: _StatCard(
              label: 'Tugas Dikerjakan',
              value: inProgress,
              color: AppColors.inProgress,
              background: AppColors.inProgressBg,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _StatCard(
              label: 'Selesai',
              value: done,
              color: AppColors.done,
              background: AppColors.doneBg,
            ),
          ),
        ],
      );
    }

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: 'Tugas Dikerjakan',
                value: inProgress,
                color: AppColors.inProgress,
                background: AppColors.inProgressBg,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatCard(
                label: 'Draf',
                value: draft,
                color: AppColors.draft,
                background: AppColors.draftBg,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: 'Selesai',
                value: done,
                color: AppColors.done,
                background: AppColors.doneBg,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatCard(
                label: 'Batal',
                value: cancelled,
                color: AppColors.cancelled,
                background: AppColors.cancelledBg,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
    required this.background,
  });

  final String label;
  final int value;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$label: $value',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Icon(
                Icons.checklist_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 10.5, color: color),
                  ),
                  Text(
                    '$value',
                    style: TextStyle(
                      fontSize: 22,
                      height: 1.1,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
