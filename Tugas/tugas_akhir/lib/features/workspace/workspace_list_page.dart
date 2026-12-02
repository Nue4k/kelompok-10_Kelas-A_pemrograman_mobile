import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/models.dart';
import '../../providers/project_provider.dart';
import '../../providers/session_provider.dart';
import '../../shared/widgets/app_background.dart';
import '../../shared/widgets/app_search_field.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/gradient_header.dart';
import '../../shared/widgets/section_title.dart';
import 'widgets/workspace_card.dart';

enum WorkspaceSort {
  newest('Terbaru dibuat'),
  name('Nama (A–Z)'),
  mostActive('Tugas aktif terbanyak');

  const WorkspaceSort(this.label);
  final String label;
}

/// Daftar workspace (klien) milik agensi, dengan pencarian dan urutan.
/// Tombol "+" hanya untuk Project Manager.
class WorkspaceListPage extends StatefulWidget {
  const WorkspaceListPage({super.key});

  @override
  State<WorkspaceListPage> createState() => _WorkspaceListPageState();
}

class _WorkspaceListPageState extends State<WorkspaceListPage> {
  final _searchController = TextEditingController();
  String _query = '';
  WorkspaceSort _sort = WorkspaceSort.newest;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Workspace> _visible(ProjectProvider project) {
    final q = _query.trim().toLowerCase();
    final list = project.workspaces
        .where(
          (w) =>
              q.isEmpty ||
              w.name.toLowerCase().contains(q) ||
              w.description.toLowerCase().contains(q),
        )
        .toList();
    switch (_sort) {
      case WorkspaceSort.newest:
        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      case WorkspaceSort.name:
        list.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
      case WorkspaceSort.mostActive:
        list.sort(
          (a, b) => project
              .activeTaskCount(b.id)
              .compareTo(project.activeTaskCount(a.id)),
        );
    }
    return list;
  }

  Future<void> _pickSort() async {
    final picked = await showModalBottomSheet<WorkspaceSort>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (context) => SafeArea(
        child: RadioGroup<WorkspaceSort>(
          groupValue: _sort,
          onChanged: (v) => Navigator.of(context).pop(v),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Urutkan workspace',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              for (final option in WorkspaceSort.values)
                RadioListTile<WorkspaceSort>(
                  value: option,
                  title: Text(option.label),
                ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
    if (picked != null) setState(() => _sort = picked);
  }

  @override
  Widget build(BuildContext context) {
    final isPm = context.watch<SessionProvider>().isProjectManager;
    final project = context.watch<ProjectProvider>();
    final workspaces = _visible(project);

    return AppBackground(
      child: Column(
        children: [
          const GradientHeader(title: 'Workspace'),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => context.read<ProjectProvider>().refresh(),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                children: [
                SectionTitle(
                  title: 'Workspace',
                  addTooltip: 'Tambah workspace',
                  onAdd: isPm
                      ? () => context.push(AppRoutes.newWorkspace)
                      : null,
                ),
                const SizedBox(height: 12),
                AppSearchField(
                  hint: 'Workspace',
                  controller: _searchController,
                  onChanged: (v) => setState(() => _query = v),
                  onFilterTap: _pickSort,
                ),
                const SizedBox(height: 14),
                if (project.workspaces.isEmpty)
                  EmptyState(
                    icon: Icons.work_outline_rounded,
                    message: isPm
                        ? 'Belum ada workspace.\nTambahkan klien pertama agensimu.'
                        : 'Belum ada workspace di agensi ini.',
                  )
                else if (workspaces.isEmpty)
                  EmptyState(
                    icon: Icons.search_off_rounded,
                    message: 'Tidak ada workspace yang cocok dengan "$_query".',
                  )
                else
                  for (final w in workspaces)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: WorkspaceCard(
                        workspace: w,
                        activeTasks: project.activeTaskCount(w.id),
                        onTap: () =>
                            context.push(AppRoutes.workspaceTasks(w.id)),
                      ),
                    ),
                if (_sort != WorkspaceSort.newest && workspaces.isNotEmpty)
                  Text(
                    'Diurutkan: ${_sort.label}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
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
