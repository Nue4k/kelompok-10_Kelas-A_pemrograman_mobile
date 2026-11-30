import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../data/models/enums.dart';
import '../../../data/models/task_model.dart';
import '../../../data/models/workspace_member_model.dart';
import '../../../data/models/workspace_model.dart';
import '../../../services/task_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/task_card.dart';
import 'create_task_screen.dart';
import 'task_detail_screen.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({
    super.key,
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
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  String _searchQuery = '';
  TaskStatus? _filterStatus;
  DateTime _selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final isPm = widget.currentMember.role == MemberRole.pm;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // Gradient header
          _buildHeader(),
          // Filters
          _buildFilters(),
          // List
          Expanded(
            child: StreamBuilder<List<TaskModel>>(
              stream: TaskService().watchTasks(widget.workspace.id),
              builder: (ctx, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation(AppColors.primary),
                    ),
                  );
                }
                if (snap.hasError) {
                  return Center(
                    child: Text(
                      'Gagal memuat tugas',
                      style: GoogleFonts.poppins(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  );
                }

                var tasks = snap.data ?? [];
                // Member: show only own tasks
                if (!isPm) {
                  tasks = tasks
                      .where(
                        (t) =>
                            t.picMemberId == widget.currentMember.userId,
                      )
                      .toList();
                }
                // Filter by status
                if (_filterStatus != null) {
                  tasks = tasks
                      .where((t) => t.status == _filterStatus)
                      .toList();
                }
                // Filter by search
                if (_searchQuery.isNotEmpty) {
                  tasks = tasks
                      .where(
                        (t) => t.title.toLowerCase().contains(
                          _searchQuery.toLowerCase(),
                        ),
                      )
                      .toList();
                }
                // Exclude archived
                tasks = tasks.where((t) => !t.isArchived).toList();
                // Sort by deadline
                tasks.sort((a, b) {
                  if (a.deadline == null && b.deadline == null) return 0;
                  if (a.deadline == null) return 1;
                  if (b.deadline == null) return -1;
                  return a.deadline!.compareTo(b.deadline!);
                });

                if (tasks.isEmpty) {
                  return _buildEmpty();
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                  itemCount: tasks.length,
                  itemBuilder: (_, i) {
                    final task = tasks[i];
                    final picName = widget.memberNames[task.picMemberId] ??
                        'Anggota';
                    return TaskCard(
                      task: task,
                      picName: picName,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => TaskDetailScreen(
                            workspace: widget.workspace,
                            task: task,
                            currentMember: widget.currentMember,
                            memberNames: widget.memberNames,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: isPm
          ? FloatingActionButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => CreateTaskScreen(
                    workspace: widget.workspace,
                  ),
                ),
              ),
              backgroundColor: AppColors.primary,
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
    );
  }

  Widget _buildHeader() {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppColors.headerGradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tugas',
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              // Search bar
              Container(
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(30),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withAlpha(60)),
                ),
                child: TextField(
                  onChanged: (v) => setState(() => _searchQuery = v),
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 13,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Cari tugas...',
                    hintStyle: GoogleFonts.poppins(
                      color: Colors.white.withAlpha(160),
                      fontSize: 13,
                    ),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: Colors.white,
                      size: 20,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    filled: false,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              // Week calendar
              _buildWeekCalendar(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWeekCalendar() {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final days = List.generate(6, (i) => startOfWeek.add(Duration(days: i)));
    final dayNames = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab'];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(6, (i) {
        final day = days[i];
        final isSelected = day.day == _selectedDate.day &&
            day.month == _selectedDate.month &&
            day.year == _selectedDate.year;
        final isToday = day.day == now.day &&
            day.month == now.month &&
            day.year == now.year;

        return GestureDetector(
          onTap: () => setState(() => _selectedDate = day),
          child: Container(
            width: 44,
            padding: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              color: isSelected
                  ? Colors.white
                  : Colors.white.withAlpha(20),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                Text(
                  dayNames[i],
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: isSelected
                        ? AppColors.primary
                        : Colors.white.withAlpha(200),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${day.day}',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: isSelected
                        ? AppColors.primary
                        : isToday
                            ? Colors.white
                            : Colors.white.withAlpha(220),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildFilters() {
    final filters = [
      (null, 'Semua'),
      (TaskStatus.todo, 'To Do'),
      (TaskStatus.inProgress, 'On Progress'),
      (TaskStatus.inReview, 'Review'),
      (TaskStatus.done, 'Selesai'),
    ];

    return Container(
      height: 48,
      color: AppColors.background,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final (status, label) = filters[i];
          final isActive = _filterStatus == status;
          return GestureDetector(
            onTap: () => setState(() => _filterStatus = status),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                gradient: isActive ? AppColors.primaryGradient : null,
                color: isActive ? null : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isActive ? Colors.transparent : AppColors.border,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: isActive ? Colors.white : AppColors.textSecondary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.task_outlined,
            size: 72,
            color: AppColors.textHint,
          ),
          const SizedBox(height: 16),
          Text(
            'Belum ada tugas',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          if (widget.currentMember.role == MemberRole.pm) ...[
            const SizedBox(height: 8),
            Text(
              'Tambah tugas baru dengan tombol +',
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: AppColors.textHint,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
