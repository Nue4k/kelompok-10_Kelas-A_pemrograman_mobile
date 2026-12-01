import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/project_provider.dart';
import '../../providers/session_provider.dart';
import '../../shared/widgets/activity_tile.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/gradient_header.dart';

/// Daftar semua aktivitas yang relevan untuk pengguna saat ini.
/// Aktivitas belum dibaca diberi latar biru muda; ketuk untuk menandai dibaca.
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<SessionProvider>().currentUser;
    final project = context.watch<ProjectProvider>();
    final activities = project.activitiesVisibleTo(user);
    final unread = project.unreadCountFor(user);

    return ColoredBox(
      color: Colors.white,
      child: Column(
        children: [
          GradientHeader(
            title: 'Notifikasi',
            variant: HeaderVariant.sky,
            showBack: true,
            trailing: IconButton(
              tooltip: 'Tandai semua dibaca',
              onPressed: unread == 0
                  ? null
                  : () => project.markAllActivitiesRead(user.id),
              icon: Icon(
                Icons.done_all_rounded,
                color: Colors.white.withValues(alpha: unread == 0 ? 0.4 : 1),
              ),
            ),
          ),
          Expanded(
            child: activities.isEmpty
                ? const EmptyState(
                    icon: Icons.notifications_none_rounded,
                    message: 'Belum ada notifikasi.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: activities.length,
                    separatorBuilder: (_, _) =>
                        const Divider(indent: 16, endIndent: 16),
                    itemBuilder: (context, i) {
                      final activity = activities[i];
                      return ColoredBox(
                        color: activity.isReadBy(user.id)
                            ? Colors.transparent
                            : AppColors.inProgressBg.withValues(alpha: 0.6),
                        child: ActivityTile(
                          activity: activity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          onTap: () {
                            project.markActivityRead(activity.id, user.id);
                            final taskId = activity.taskId;
                            if (taskId != null &&
                                project.taskById(taskId) != null) {
                              context.push(AppRoutes.taskDetail(taskId));
                            }
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
