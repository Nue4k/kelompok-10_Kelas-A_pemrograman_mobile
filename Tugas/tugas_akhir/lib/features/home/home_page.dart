import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/app_result.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/models.dart';
import '../../data/services/quote_service.dart';
import '../../providers/project_provider.dart';
import '../../providers/session_provider.dart';
import '../../shared/widgets/activity_tile.dart';
import '../../shared/widgets/app_background.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/pill_chip.dart';
import '../../shared/widgets/section_title.dart';
import 'widgets/agency_info_sheet.dart';
import 'widgets/home_header.dart';
import 'widgets/task_stats_grid.dart';
import 'widgets/upcoming_tasks_carousel.dart';

/// Beranda: ringkasan tugas, tugas terdekat, dan aktivitas terbaru.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const _maxUpcoming = 5;
  static const _maxActivities = 5;

  String? _remoteQuote;

  @override
  void initState() {
    super.initState();
    _loadQuote();
  }

  Future<void> _loadQuote() async {
    final result = await context.read<QuoteService>().fetchRandomQuote();
    if (!mounted) return;
    if (result case AppSuccess(:final data)) {
      setState(() => _remoteQuote = data.formatted);
    }
  }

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
    final reviewTasks = user.isProjectManager
        ? (myTasks.where((t) => t.status == TaskStatus.review).toList()
            ..sort((a, b) => a.deadline.compareTo(b.deadline)))
        : const <Task>[];
    final activities = project.activitiesVisibleTo(user);

    return AppBackground(
      child: Column(
        children: [
          HomeHeader(
            agency: session.agency,
            user: user,
            unreadCount: project.unreadCountFor(user),
            quote: _remoteQuote,
            onAgencyTap: () => showAgencyInfoSheet(context),
            onNotificationTap: () => _openNotifications(context),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => Future.wait([
                context.read<ProjectProvider>().refresh(),
                _loadQuote(),
              ]),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                children: [
                TaskStatsGrid(
                  tasks: myTasks,
                  isProjectManager: user.isProjectManager,
                ),
                if (user.isProjectManager && reviewTasks.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  SectionTitle(
                    title: 'Menunggu Tinjauan',
                    trailing: PillChip(
                      label: '${reviewTasks.length}',
                      color: AppColors.review,
                      background: AppColors.reviewBg,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _ReviewQueue(
                    tasks: reviewTasks,
                    onTaskTap: (t) => context.push(AppRoutes.taskDetail(t.id)),
                  ),
                ],
                const SizedBox(height: 20),
                Text(
                  user.isProjectManager ? 'Tugas Terdekat' : 'Tugas Saya',
                  style: AppTextStyles.sectionTitle,
                ),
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
                  userId: user.id,
                ),
              ],
            ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewQueue extends StatelessWidget {
  const _ReviewQueue({required this.tasks, required this.onTaskTap});

  final List<Task> tasks;
  final ValueChanged<Task> onTaskTap;

  @override
  Widget build(BuildContext context) {
    final project = context.watch<ProjectProvider>();
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < tasks.length; i++) ...[
            if (i > 0) const Divider(indent: 12, endIndent: 12),
            InkWell(
              onTap: () => onTaskTap(tasks[i]),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 3,
                      height: 30,
                      decoration: BoxDecoration(
                        color: AppColors.review,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tasks[i].title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            [
                              if (project.workspaceById(tasks[i].workspaceId) !=
                                  null)
                                project
                                    .workspaceById(tasks[i].workspaceId)!
                                    .name,
                              AppFormatters.shortDate(tasks[i].deadline),
                            ].join(' · '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    const PillChip(
                      label: 'Review',
                      color: AppColors.review,
                      background: AppColors.reviewBg,
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: AppColors.textHint,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _RecentActivities extends StatelessWidget {
  const _RecentActivities({required this.activities, required this.userId});

  final List<Activity> activities;
  final String userId;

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
              trailing: _ActivityMenu(activity: activities[i], userId: userId),
              onTap: () => context.read<ProjectProvider>().markActivityRead(
                activities[i].id,
                userId,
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
  const _ActivityMenu({required this.activity, required this.userId});

  final Activity activity;
  final String userId;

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
              context.read<ProjectProvider>().markActivityRead(
                activity.id,
                userId,
              );
          }
        },
        itemBuilder: (_) => [
          PopupMenuItem(
            value: _ActivityAction.markRead,
            enabled: !activity.isReadBy(userId),
            child: const Text('Tandai sudah dibaca'),
          ),
        ],
      ),
    );
  }
}
