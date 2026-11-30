import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../data/models/dashboard_summary_model.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/task_model.dart';
import '../../../data/models/workspace_member_model.dart';
import '../../../data/models/workspace_model.dart';
import '../../../services/auth_service.dart';
import '../../../services/dashboard_service.dart';
import '../../../services/task_service.dart';
import '../../../services/workspace_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/priority_badge.dart';
import '../../widgets/status_badge.dart';
import '../auth/login_screen.dart';
import '../notifications/notification_screen.dart';
import '../tasks/task_detail_screen.dart';
import '../tasks/task_list_screen.dart';

class MemberHomeScreen extends StatefulWidget {
  const MemberHomeScreen({
    super.key,
    required this.workspace,
    required this.currentMember,
    required this.currentUserFullName,
  });

  final WorkspaceModel workspace;
  final WorkspaceMemberModel currentMember;
  final String currentUserFullName;

  @override
  State<MemberHomeScreen> createState() => _MemberHomeScreenState();
}

class _MemberHomeScreenState extends State<MemberHomeScreen> {
  int _selectedTab = 0;
  Map<String, String> _memberNames = {};

  @override
  void initState() {
    super.initState();
    _loadMemberNames();
  }

  Future<void> _loadMemberNames() async {
    try {
      final members =
          await WorkspaceService().getMembers(widget.workspace.id);
      final map = <String, String>{};
      for (final m in members) {
        map[m.userId] = m.userId;
      }
      if (mounted) setState(() => _memberNames = map);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedTab,
        children: [
          _MemberDashboardTab(
            workspace: widget.workspace,
            currentMember: widget.currentMember,
            currentUserFullName: widget.currentUserFullName,
            memberNames: _memberNames,
          ),
          TaskListScreen(
            workspace: widget.workspace,
            currentMember: widget.currentMember,
            currentUserFullName: widget.currentUserFullName,
            memberNames: _memberNames,
          ),
          _MemberProfileTab(
            fullName: widget.currentUserFullName,
            workspaceName: widget.workspace.name,
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Color(0x14000000),
              blurRadius: 16,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedTab,
          onTap: (i) => setState(() => _selectedTab = i),
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.textSecondary,
          selectedLabelStyle: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: GoogleFonts.poppins(fontSize: 11),
          backgroundColor: Colors.transparent,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home_rounded),
              label: 'Beranda',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.task_outlined),
              activeIcon: Icon(Icons.task_rounded),
              label: 'Tugas',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person_rounded),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}

class _MemberDashboardTab extends StatelessWidget {
  const _MemberDashboardTab({
    required this.workspace,
    required this.currentMember,
    required this.currentUserFullName,
    required this.memberNames,
  });

  final WorkspaceModel workspace;
  final WorkspaceMemberModel currentMember;
  final String currentUserFullName;
  final Map<String, String> memberNames;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _buildHeader(context)),
        SliverToBoxAdapter(
          child: StreamBuilder<DashboardSummaryModel>(
            stream: DashboardService().watchWorkspaceDashboard(
              workspace.id,
              onlyMyTasks: true,
            ),
            builder: (ctx, snap) {
              final summary = snap.data ?? const DashboardSummaryModel();
              return _buildStats(summary);
            },
          ),
        ),
        SliverToBoxAdapter(child: _buildMyTasks(context)),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppColors.headerGradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(30),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withAlpha(80),
                        width: 1.5,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        currentUserFullName.isNotEmpty
                            ? currentUserFullName[0].toUpperCase()
                            : 'A',
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          workspace.name,
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          '#Anggota Tim',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.white.withAlpha(200),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const NotificationScreen(),
                        ),
                      );
                    },
                    icon: const Icon(
                      Icons.notifications_outlined,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                'Hai, $currentUserFullName 👋',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              Text(
                'Semangat menyelesaikan tugasmu!',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: Colors.white.withAlpha(200),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStats(DashboardSummaryModel summary) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.6,
        children: [
          _StatCard(
            label: 'Dikerjakan',
            count: summary.inProgressCount,
            icon: Icons.pending_actions_rounded,
            bgColor: AppColors.statBlue,
            fgColor: AppColors.statBlueFg,
          ),
          _StatCard(
            label: 'Draft',
            count: summary.todoCount,
            icon: Icons.edit_note_rounded,
            bgColor: AppColors.statPurple,
            fgColor: AppColors.statPurpleFg,
          ),
          _StatCard(
            label: 'Selesai',
            count: summary.doneCount,
            icon: Icons.check_circle_outline_rounded,
            bgColor: AppColors.statGreen,
            fgColor: AppColors.statGreenFg,
          ),
          _StatCard(
            label: 'Butuh Review',
            count: summary.inReviewCount + summary.revisionCount,
            icon: Icons.rate_review_outlined,
            bgColor: AppColors.statOrange,
            fgColor: AppColors.statOrangeFg,
          ),
        ],
      ),
    );
  }

  Widget _buildMyTasks(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 0, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Text(
              'Tugas Saya',
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 12),
          StreamBuilder<List<TaskModel>>(
            stream: TaskService().watchTasks(workspace.id),
            builder: (ctx, snap) {
              final allTasks = snap.data ?? [];
              final myTasks = allTasks
                  .where(
                    (t) =>
                        t.picMemberId == currentMember.userId && !t.isArchived,
                  )
                  .toList()
                ..sort((a, b) {
                  if (a.deadline == null && b.deadline == null) return 0;
                  if (a.deadline == null) return 1;
                  if (b.deadline == null) return -1;
                  return a.deadline!.compareTo(b.deadline!);
                });

              if (myTasks.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.statGreen,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.check_circle_outline,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Tidak ada tugas aktif',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return SizedBox(
                height: 140,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.only(right: 16),
                  itemCount: myTasks.take(10).length,
                  itemBuilder: (_, i) {
                    final task = myTasks[i];
                    return GestureDetector(
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => TaskDetailScreen(
                            workspace: workspace,
                            task: task,
                            currentMember: currentMember,
                            memberNames: memberNames,
                          ),
                        ),
                      ),
                      child: Container(
                        width: 190,
                        margin: const EdgeInsets.only(right: 12),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.shadow,
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            StatusBadge(status: task.status, small: true),
                            const SizedBox(height: 8),
                            Text(
                              task.title,
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const Spacer(),
                            if (task.deadline != null)
                              Row(
                                children: [
                                  Icon(
                                    Icons.calendar_today_outlined,
                                    size: 12,
                                    color: task.isOverdue
                                        ? AppColors.error
                                        : AppColors.textSecondary,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    DateFormat('d MMM', 'id_ID')
                                        .format(task.deadline!),
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      color: task.isOverdue
                                          ? AppColors.error
                                          : AppColors.textSecondary,
                                    ),
                                  ),
                                  const Spacer(),
                                  PriorityBadge(
                                    priority: task.priority,
                                    small: true,
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.count,
    required this.icon,
    required this.bgColor,
    required this.fgColor,
  });

  final String label;
  final int count;
  final IconData icon;
  final Color bgColor;
  final Color fgColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$count',
                  style: GoogleFonts.poppins(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: fgColor,
                    height: 1.1,
                  ),
                ),
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: fgColor.withAlpha(200),
                  ),
                ),
              ],
            ),
          ),
          Icon(icon, color: fgColor.withAlpha(180), size: 28),
        ],
      ),
    );
  }
}

class _MemberProfileTab extends StatelessWidget {
  const _MemberProfileTab({
    required this.fullName,
    required this.workspaceName,
  });

  final String fullName;
  final String workspaceName;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Container(
            decoration: const BoxDecoration(
              gradient: AppColors.headerGradient,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(28),
                bottomRight: Radius.circular(28),
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
                child: Column(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(30),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withAlpha(80),
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          fullName.isNotEmpty
                              ? fullName[0].toUpperCase()
                              : 'A',
                          style: GoogleFonts.poppins(
                            fontSize: 32,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      fullName,
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(30),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Anggota Tim',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _InfoItem(
                  icon: Icons.workspaces_outline,
                  label: 'Workspace',
                  value: workspaceName,
                ),
                const SizedBox(height: 12),
                _InfoItem(
                  icon: Icons.shield_outlined,
                  label: 'Peran',
                  value: 'Anggota Tim',
                ),
                const SizedBox(height: 32),
                OutlinedButton.icon(
                  onPressed: () async {
                    await AuthService().logout();
                    if (context.mounted) {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                        (_) => false,
                      );
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: const BorderSide(color: AppColors.error),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.logout),
                  label: Text(
                    'Keluar',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoItem extends StatelessWidget {
  const _InfoItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 22),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
