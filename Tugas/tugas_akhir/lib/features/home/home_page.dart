import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/models.dart';
import '../../providers/project_provider.dart';
import '../../providers/session_provider.dart';
import '../../shared/widgets/activity_tile.dart';
import '../../shared/widgets/app_background.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/section_title.dart';
import 'widgets/agency_info_sheet.dart';
import 'widgets/home_header.dart';
import 'widgets/task_stats_grid.dart';
import 'widgets/upcoming_tasks_carousel.dart';

/// Beranda: ringkasan tugas, tugas terdekat, dan aktivitas terbaru.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static const _maxUpcoming = 5;
  static const _maxActivities = 5;

  void _openNotifications(BuildContext context) =>
      context.push(AppRoutes.notifications);

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>();
    final project = context.watch<ProjectProvider>();
    final user = session.currentUser;

    final myTasks = project.tasksVisibleTo(user);
    final upcoming = myTasks.where((t) => t.status.isActive).toList()
      ..sort((a, b) => a.deadline.compareTo(b.deadline));
    final activities = project.activitiesVisibleTo(user);

    return AppBackground(
      child: Column(
        children: [
          HomeHeader(
            agency: session.agency,
            unreadCount: project.unreadCountFor(user),
            onAgencyTap: () => showAgencyInfoSheet(context),
            onNotificationTap: () => _openNotifications(context),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                TaskStatsGrid(tasks: myTasks),
                const SizedBox(height: 20),
                const Text('Tugas Terdekat', style: AppTextStyles.sectionTitle),
                const SizedBox(height: 10),
                UpcomingTasksCarousel(
                  tasks: upcoming.take(_maxUpcoming).toList(),
                  onTaskTap: (t) => context.push(AppRoutes.taskDetail(t.id)),
                ),
                const SizedBox(height: 20),
                SectionTitle(
                  title: 'Aktivitas Terbaru',
                  trailing: activities.length > _maxActivities
                      ? TextButton(
                          onPressed: () => _openNotifications(context),
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            textStyle: const TextStyle(fontSize: 12),
                          ),
                          child: const Text('Lihat semua'),
                        )
                      : null,
                ),
                const SizedBox(height: 6),
                _RecentActivities(
                  activities: activities.take(_maxActivities).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentActivities extends StatelessWidget {
  const _RecentActivities({required this.activities});

  final List<Activity> activities;

  @override
  Widget build(BuildContext context) {
    if (activities.isEmpty) {
      return const AppCard(
        child: Text(
          'Belum ada aktivitas.',
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
      );
    }

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < activities.length; i++) ...[
            if (i > 0) const Divider(indent: 12, endIndent: 12),
            ActivityTile(
              activity: activities[i],
              trailing: _ActivityMenu(activity: activities[i]),
              onTap: () => context.read<ProjectProvider>().markActivityRead(
                activities[i].id,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

enum _ActivityAction { markRead }

class _ActivityMenu extends StatelessWidget {
  const _ActivityMenu({required this.activity});

  final Activity activity;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 28,
      height: 34,
      child: PopupMenuButton<_ActivityAction>(
        tooltip: 'Opsi aktivitas',
        padding: EdgeInsets.zero,
        icon: const Icon(Icons.more_vert_rounded, size: 20),
        onSelected: (action) {
          switch (action) {
            case _ActivityAction.markRead:
              context.read<ProjectProvider>().markActivityRead(activity.id);
          }
        },
        itemBuilder: (_) => [
          PopupMenuItem(
            value: _ActivityAction.markRead,
            enabled: !activity.isRead,
            child: const Text('Tandai sudah dibaca'),
          ),
        ],
      ),
    );
  }
}
