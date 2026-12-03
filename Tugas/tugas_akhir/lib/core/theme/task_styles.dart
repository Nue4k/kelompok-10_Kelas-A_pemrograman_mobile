import 'package:flutter/material.dart';

import '../../data/models/models.dart';
import 'app_colors.dart';

/// Warna untuk setiap status tugas.
extension TaskStatusStyle on TaskStatus {
  Color get color => switch (this) {
    TaskStatus.draft => AppColors.draft,
    TaskStatus.inProgress => AppColors.inProgress,
    TaskStatus.review => AppColors.review,
    TaskStatus.done => AppColors.done,
    TaskStatus.cancelled => AppColors.cancelled,
  };

  Color get background => switch (this) {
    TaskStatus.draft => AppColors.draftBg,
    TaskStatus.inProgress => AppColors.inProgressBg,
    TaskStatus.review => AppColors.reviewBg,
    TaskStatus.done => AppColors.doneBg,
    TaskStatus.cancelled => AppColors.cancelledBg,
  };
}

/// Warna chip tahap pada kartu tugas (Brief, Design, Review, Selesai).
extension TaskStageStyle on TaskStage {
  Color get color => switch (this) {
    TaskStage.brief => AppColors.draft,
    TaskStage.design => AppColors.priorityMedium,
    TaskStage.review => AppColors.cancelled,
    TaskStage.done => AppColors.tealDark,
  };

  Color get background => switch (this) {
    TaskStage.brief => AppColors.draftBg,
    TaskStage.design => AppColors.priorityMediumBg,
    TaskStage.review => AppColors.cancelledBg,
    TaskStage.done => const Color(0xFFE6FAF7),
  };
}

/// Warna untuk setiap tingkat prioritas.
extension TaskPriorityStyle on TaskPriority {
  Color get color => switch (this) {
    TaskPriority.low => AppColors.priorityLow,
    TaskPriority.medium => AppColors.priorityMedium,
    TaskPriority.high => AppColors.priorityHigh,
  };

  Color get background => switch (this) {
    TaskPriority.low => AppColors.priorityLowBg,
    TaskPriority.medium => AppColors.priorityMediumBg,
    TaskPriority.high => AppColors.priorityHighBg,
  };
}

/// Warna untuk status tinjauan progres.
extension ReviewStatusStyle on ReviewStatus {
  Color get color => switch (this) {
    ReviewStatus.pending => AppColors.textSecondary,
    ReviewStatus.revision => AppColors.danger,
    ReviewStatus.approved => AppColors.done,
  };
}
