import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../data/models/enums.dart';
import '../../data/models/task_model.dart';
import '../theme/app_colors.dart';
import 'priority_badge.dart';
import 'status_badge.dart';

class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.picName,
    this.onTap,
  });

  final TaskModel task;
  final String picName;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isOverdue = task.isOverdue;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isOverdue ? AppColors.error.withAlpha(80) : AppColors.border,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Left accent bar
              Container(
                width: 4,
                decoration: BoxDecoration(
                  gradient: _statusGradient(task.status),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    bottomLeft: Radius.circular(16),
                  ),
                ),
              ),
              // Content
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title row
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              task.title,
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          StatusBadge(status: task.status),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Description
                      if (task.description != null &&
                          task.description!.isNotEmpty) ...[
                        Text(
                          task.description!,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                      ],
                      // Meta row
                      Row(
                        children: [
                          // PIC
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.statGreen,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.person_outline,
                                  size: 12,
                                  color: AppColors.statGreenFg,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  picName,
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.statGreenFg,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          PriorityBadge(priority: task.priority),
                          const Spacer(),
                          // Deadline
                          if (task.deadline != null)
                            Row(
                              children: [
                                Icon(
                                  Icons.calendar_today_outlined,
                                  size: 12,
                                  color: isOverdue
                                      ? AppColors.error
                                      : AppColors.textSecondary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  DateFormat('d MMM', 'id_ID')
                                      .format(task.deadline!),
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    color: isOverdue
                                        ? AppColors.error
                                        : AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              // Arrow
              const Padding(
                padding: EdgeInsets.only(right: 12),
                child: Icon(
                  Icons.chevron_right,
                  color: AppColors.textHint,
                  size: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  LinearGradient _statusGradient(TaskStatus status) {
    switch (status) {
      case TaskStatus.todo:
        return const LinearGradient(
          colors: [AppColors.statusTodo, AppColors.statusTodo],
        );
      case TaskStatus.inProgress:
        return const LinearGradient(
          colors: [AppColors.secondary, AppColors.primary],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        );
      case TaskStatus.inReview:
        return LinearGradient(
          colors: [
            AppColors.statusInReview,
            AppColors.statusInReview.withAlpha(180)
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        );
      case TaskStatus.revision:
        return LinearGradient(
          colors: [
            AppColors.statusRevision,
            AppColors.statusRevision.withAlpha(180)
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        );
      case TaskStatus.done:
        return const LinearGradient(
          colors: [AppColors.statusDone, AppColors.primary],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        );
    }
  }
}
