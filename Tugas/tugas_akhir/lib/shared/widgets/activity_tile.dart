import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/models.dart';
import '../../providers/project_provider.dart';
import '../../providers/session_provider.dart';
import 'user_avatar.dart';

/// Satu baris aktivitas: avatar, kalimat aktivitas, dan waktu relatif.
/// Dipakai di "Aktivitas Terbaru" (Beranda) dan halaman Notifikasi.
class ActivityTile extends StatelessWidget {
  const ActivityTile({
    super.key,
    required this.activity,
    this.trailing,
    this.onTap,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
  });

  final Activity activity;
  final Widget? trailing;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>();
    final project = context.watch<ProjectProvider>();
    final currentUser = session.currentUser;
    final actor = session.userById(activity.actorId);
    final taskTitle = activity.taskId == null
        ? null
        : project.taskById(activity.taskId!)?.title;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: padding,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            UserAvatar(user: actor, size: 34),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    describeActivity(activity, actor, taskTitle),
                    style: const TextStyle(
                      fontSize: 11.5,
                      height: 1.35,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      if (!activity.isReadBy(currentUser.id)) ...[
                        const _UnreadDot(),
                        const SizedBox(width: 6),
                      ],
                      Text(
                        AppFormatters.relative(activity.createdAt),
                        style: const TextStyle(
                          fontSize: 10.5,
                          color: AppColors.textHint,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

/// Menyusun kalimat aktivitas, bagian penting dicetak tebal.
/// Contoh: Zilfany baru saja mengirim **“DRAF LOGO”** pada **“Logo Paskib”**
TextSpan describeActivity(Activity a, AppUser? actor, String? taskTitle) {
  const bold = TextStyle(fontWeight: FontWeight.w700);
  final name = actor?.firstName ?? 'Seseorang';
  TextSpan quoted(String text) => TextSpan(text: '“$text”', style: bold);
  final onTask = taskTitle == null
      ? const <InlineSpan>[]
      : [const TextSpan(text: ' pada '), quoted(taskTitle)];

  return TextSpan(
    children: switch (a.type) {
      ActivityType.submissionSent => [
        TextSpan(text: '$name baru saja mengirim '),
        quoted(a.subject),
        ...onTask,
      ],
      ActivityType.submissionReviewed => [
        TextSpan(text: '$name meninjau '),
        quoted(a.subject),
        ...onTask,
      ],
      ActivityType.taskCreated => [
        TextSpan(text: '$name membuat tugas baru '),
        quoted(a.subject),
      ],
      ActivityType.workspaceCreated => [
        TextSpan(text: '$name menambahkan workspace '),
        quoted(a.subject),
      ],
    },
  );
}

class _UnreadDot extends StatelessWidget {
  const _UnreadDot();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Belum dibaca',
      child: Container(
        width: 6,
        height: 6,
        decoration: const BoxDecoration(
          color: AppColors.primary,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
