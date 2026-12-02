import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/models.dart';
import '../../providers/project_provider.dart';
import '../../providers/session_provider.dart';
import '../../shared/widgets/app_background.dart';
import '../../shared/widgets/app_search_field.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/gradient_header.dart';
import '../../shared/widgets/pill_chip.dart';
import '../../shared/widgets/section_title.dart';
import 'widgets/calendar_sheet.dart';
import 'widgets/task_timeline_tile.dart';
import 'widgets/week_strip.dart';

/// Daftar tugas dalam satu workspace, dikelompokkan per hari tenggat.
/// - Pilih hari lewat strip minggu atau tombol Kalender.
/// - Saat mencari, hasil diambil dari semua tanggal.
class TaskOverviewPage extends StatefulWidget {
  const TaskOverviewPage({super.key, required this.workspaceId});

  final String workspaceId;

  @override
  State<TaskOverviewPage> createState() => _TaskOverviewPageState();
}

class _TaskOverviewPageState extends State<TaskOverviewPage> {
  final _searchController = TextEditingController();
  late DateTime _selectedDay;
  String _query = '';

  _StageFilter _stageFilter = _StageFilter.all;

  /// null = semua prioritas.
  TaskPriority? _priority;

  @override
  void initState() {
    super.initState();
    _selectedDay = _initialDay();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Hari tenggat aktif terdekat (mulai hari ini), atau hari ini jika tidak ada.
  DateTime _initialDay() {
    final today = DateTime.now().dateOnly;
    final next = _workspaceTasks(context.read<ProjectProvider>())
        .where((t) => t.status.isActive && !t.deadline.isBefore(today))
        .map((t) => t.deadline.dateOnly)
        .fold<DateTime?>(
          null,
          (min, d) => min == null || d.isBefore(min) ? d : min,
        );
    return next ?? today;
  }

  /// Tugas di workspace ini yang boleh dilihat pengguna saat ini.
  List<Task> _workspaceTasks(ProjectProvider project) {
    final user = context.read<SessionProvider>().currentUser;
    final visibleIds = project.tasksVisibleTo(user).map((t) => t.id).toSet();
    return project
        .tasksInWorkspace(widget.workspaceId)
        .where((t) => visibleIds.contains(t.id))
        .toList();
  }

  bool _matchesFilters(Task t) =>
      _stageFilter.matches(t) && (_priority == null || t.priority == _priority);

  /// Buka form Tambah Tugas; setelah dibuat, lompat ke tanggal tenggatnya
  /// dan reset filter agar tugas baru langsung terlihat.
  Future<void> _openNewTask() async {
    final task = await context.push<Task>(
      AppRoutes.newTask(widget.workspaceId),
    );
    if (task == null || !mounted) return;
    _searchController.clear();
    setState(() {
      _query = '';
      _stageFilter = _StageFilter.all;
      _priority = null;
      _selectedDay = task.deadline.dateOnly;
    });
  }

  Future<void> _openCalendar(List<Task> tasks) async {
    final picked = await showCalendarSheet(
      context,
      initial: _selectedDay,
      eventCount: (d) => tasks.where((t) => t.deadline.isSameDay(d)).length,
    );
    if (picked != null) setState(() => _selectedDay = picked.dateOnly);
  }

  Future<void> _pickPriority() async {
    const all = 'all';
    final picked = await showModalBottomSheet<Object>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (context) => SafeArea(
        child: RadioGroup<Object>(
          groupValue: _priority ?? all,
          onChanged: (v) => Navigator.of(context).pop(v),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Filter prioritas',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const RadioListTile<Object>(
                value: all,
                title: Text('Semua prioritas'),
              ),
              for (final p in TaskPriority.values.reversed)
                RadioListTile<Object>(value: p, title: Text(p.label)),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
    if (picked == null) return;
    setState(() => _priority = picked is TaskPriority ? picked : null);
  }

  @override
  Widget build(BuildContext context) {
    final project = context.watch<ProjectProvider>();
    final session = context.watch<SessionProvider>();
    final workspace = project.workspaceById(widget.workspaceId);

    if (workspace == null) {
      return const AppBackground(
        child: Column(
          children: [
            GradientHeader(title: 'Workspace', showBack: true),
            Expanded(
              child: EmptyState(
                icon: Icons.work_off_outlined,
                message: 'Workspace tidak ditemukan.',
              ),
            ),
          ],
        ),
      );
    }

    final tasks = _workspaceTasks(project);
    final isSearching = _query.trim().isNotEmpty;
    final q = _query.trim().toLowerCase();
    final shown =
        tasks
            .where(
              (t) => isSearching
                  ? t.title.toLowerCase().contains(q) ||
                        t.category.toLowerCase().contains(q)
                  : t.deadline.isSameDay(_selectedDay),
            )
            .where(_matchesFilters)
            .toList()
          ..sort((a, b) => a.deadline.compareTo(b.deadline));

    return AppBackground(
      child: Column(
        children: [
          GradientHeader(title: '${workspace.name} Workspace', showBack: true),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => context.read<ProjectProvider>().refresh(),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                children: [
                SectionTitle(
                  title: 'Tugas Overview',
                  addTooltip: 'Tambah tugas',
                  onAdd: session.isProjectManager ? _openNewTask : null,
                ),
                const SizedBox(height: 12),
                AppSearchField(
                  hint: 'Tugas',
                  controller: _searchController,
                  onChanged: (v) => setState(() => _query = v),
                  onFilterTap: _pickPriority,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        isSearching
                            ? 'Hasil pencarian di semua tanggal'
                            : AppFormatters.date(_selectedDay),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => _openCalendar(tasks),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.textPrimary,
                        visualDensity: VisualDensity.compact,
                      ),
                      icon: const Icon(Icons.calendar_month_rounded, size: 20),
                      label: const Text(
                        'Kalender',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
                if (!isSearching) ...[
                  const SizedBox(height: 4),
                  WeekStrip(
                    selected: _selectedDay,
                    onSelected: (d) => setState(() => _selectedDay = d),
                    hasTasks: (d) => tasks.any((t) => t.deadline.isSameDay(d)),
                  ),
                ],
                const SizedBox(height: 14),
                _StageFilterBar(
                  selected: _stageFilter,
                  onSelected: (f) => setState(() => _stageFilter = f),
                ),
                if (_priority != null) ...[
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: PillChip(
                      label: 'Prioritas: ${_priority!.label}',
                      color: AppColors.primary,
                      onDeleted: () => setState(() => _priority = null),
                      fontSize: 11,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                if (shown.isEmpty)
                  EmptyState(
                    icon: Icons.event_available_rounded,
                    message: isSearching
                        ? 'Tidak ada tugas yang cocok dengan "$_query".'
                        : 'Tidak ada tugas dengan tenggat\n'
                              '${AppFormatters.date(_selectedDay)}.',
                  )
                else
                  for (final task in shown)
                    TaskTimelineTile(
                      task: task,
                      assignees: task.assigneeIds
                          .map(session.userById)
                          .nonNulls
                          .toList(),
                      showDate: isSearching,
                      onTap: () => context.push(AppRoutes.taskDetail(task.id)),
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

/// Filter berdasarkan tahap progres. "Batal" memakai status tugas,
/// sedangkan filter tahap lain tidak menyertakan tugas yang dibatalkan.
enum _StageFilter {
  all('Semua', null),
  brief('Brief', TaskStage.brief),
  design('Design', TaskStage.design),
  review('Review', TaskStage.review),
  done('Selesai', TaskStage.done),
  cancelled('Batal', null);

  const _StageFilter(this.label, this.stage);
  final String label;
  final TaskStage? stage;

  bool matches(Task t) {
    final isCancelled = t.status == TaskStatus.cancelled;
    return switch (this) {
      _StageFilter.all => true,
      _StageFilter.cancelled => isCancelled,
      _ => !isCancelled && t.stage == stage,
    };
  }
}

class _StageFilterBar extends StatelessWidget {
  const _StageFilterBar({required this.selected, required this.onSelected});

  final _StageFilter selected;
  final ValueChanged<_StageFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final f in _StageFilter.values)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Semantics(
                selected: f == selected,
                button: true,
                child: PillChip(
                  label: f.label,
                  fontSize: 11,
                  outlined: true,
                  color: f == selected
                      ? AppColors.primary
                      : AppColors.textSecondary,
                  background: f == selected
                      ? AppColors.inProgressBg
                      : Colors.white.withValues(alpha: 0.7),
                  onTap: () => onSelected(f),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
