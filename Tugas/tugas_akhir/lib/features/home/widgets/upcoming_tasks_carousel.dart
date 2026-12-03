import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/models.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/task_progress_bar.dart';

/// Kartu "Tugas Terdekat" yang bisa digeser ke samping, dengan indikator titik.
class UpcomingTasksCarousel extends StatefulWidget {
  const UpcomingTasksCarousel({super.key, required this.tasks, this.onTaskTap});

  final List<Task> tasks;
  final ValueChanged<Task>? onTaskTap;

  @override
  State<UpcomingTasksCarousel> createState() => _UpcomingTasksCarouselState();
}

class _UpcomingTasksCarouselState extends State<UpcomingTasksCarousel> {
  final _controller = PageController(viewportFraction: 0.9);
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.tasks.isEmpty) {
      return const AppCard(
        child: Row(
          children: [
            Icon(Icons.task_alt_rounded, color: AppColors.done),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Tidak ada tugas aktif. Saatnya istirahat sejenak!',
                style: AppTextStyles.body,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        SizedBox(
          height: 128,
          child: PageView.builder(
            controller: _controller,
            padEnds: false,
            itemCount: widget.tasks.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (context, i) {
              final task = widget.tasks[i];
              return Padding(
                // Jarak antar kartu + ruang untuk bayangan.
                padding: const EdgeInsets.fromLTRB(0, 2, 12, 8),
                child: _UpcomingTaskCard(
                  task: task,
                  onTap: widget.onTaskTap == null
                      ? null
                      : () => widget.onTaskTap!(task),
                ),
              );
            },
          ),
        ),
        if (widget.tasks.length > 1) ...[
          const SizedBox(height: 4),
          _PageDots(count: widget.tasks.length, current: _page),
        ],
      ],
    );
  }
}

class _UpcomingTaskCard extends StatelessWidget {
  const _UpcomingTaskCard({required this.task, this.onTap});

  final Task task;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final overdue = task.isOverdue;
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 3,
                height: 30,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      task.category,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Divider(),
          ),
          Row(
            children: [
              const Icon(
                Icons.calendar_today_rounded,
                size: 14,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 6),
              // Tanggal boleh terpotong "…" di layar sempit, jam tidak.
              Expanded(
                child: Text(
                  AppFormatters.date(task.deadline),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: overdue ? AppColors.danger : AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.access_time_filled_rounded,
                size: 14,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Text(
                AppFormatters.time(task.deadline),
                style: TextStyle(
                  fontSize: 11,
                  color: overdue ? AppColors.danger : AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TaskProgressBar(value: task.progress),
        ],
      ),
    );
  }
}

class _PageDots extends StatelessWidget {
  const _PageDots({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Kartu ${current + 1} dari $count',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < count; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 2.5),
              width: i == current ? 14 : 5,
              height: 5,
              decoration: BoxDecoration(
                color: i == current
                    ? AppColors.primary
                    : AppColors.textHint.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
        ],
      ),
    );
  }
}
