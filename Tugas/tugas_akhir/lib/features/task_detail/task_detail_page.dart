import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/models.dart';
import '../../providers/project_provider.dart';
import '../../providers/session_provider.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/gradient_header.dart';
import 'widgets/progress_cards.dart';
import 'widgets/send_progress_form.dart';
import 'widgets/submission_card.dart';
import 'widgets/task_info_section.dart';

/// Detail tugas: info tugas + linimasa Progress (kiriman & tinjauan).
///
/// - Anggota yang terlibat dapat mengirim progres selama tugas aktif.
/// - PM dapat meninjau kiriman (Revisi / ACC) dan membatalkan tugas.
class TaskDetailPage extends StatefulWidget {
  const TaskDetailPage({super.key, required this.taskId});

  final String taskId;

  @override
  State<TaskDetailPage> createState() => _TaskDetailPageState();
}

class _TaskDetailPageState extends State<TaskDetailPage> {
  bool _isProcessing = false;

  @override
  Widget build(BuildContext context) {
    final project = context.watch<ProjectProvider>();
    final session = context.watch<SessionProvider>();
    final task = project.taskById(widget.taskId);

    if (task == null) {
      return const Scaffold(
        body: ColoredBox(
          color: Colors.white,
          child: Column(
            children: [
              GradientHeader(title: 'Detail Tugas', showBack: true),
              Expanded(
                child: EmptyState(
                  icon: Icons.search_off_rounded,
                  message: 'Tugas tidak ditemukan atau sudah dihapus.',
                ),
              ),
            ],
          ),
        ),
      );
    }

    final user = session.currentUser;
    final isPm = session.isProjectManager;
    final isInvolved = task.involvedUserIds.contains(user.id);
    final canSend =
        !isPm &&
        isInvolved &&
        task.status.isActive &&
        task.status != TaskStatus.draft;
    final canReview = isPm && task.status.isActive;
    final submissions = project.submissionsForTask(task.id);

    return Scaffold(
      body: ColoredBox(
        color: Colors.white,
        child: Column(
          children: [
            GradientHeader(
              title: task.title,
              subtitle: project.workspaceById(task.workspaceId)?.name,
              showBack: true,
              trailing: isPm && task.status != TaskStatus.done
                  ? _PmMenu(
                      task: task,
                      enabled: !_isProcessing,
                      onUpdateStatus: (status) =>
                          _updateTaskStatus(task, status),
                    )
                  : null,
            ),
            if (_isProcessing) const LinearProgressIndicator(minHeight: 2),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: TaskInfoSection(
                      task: task,
                      assignees: task.assigneeIds
                          .map(session.userById)
                          .nonNulls
                          .toList(),
                    ),
                  ),
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(16),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.06),
                            blurRadius: 12,
                            offset: const Offset(0, -3),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            height: 48,
                            child: Row(
                              children: [
                                const Expanded(
                                  child: Text(
                                    'Progress',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primaryDark,
                                    ),
                                  ),
                                ),
                                if (canSend)
                                  TextButton.icon(
                                    onPressed: _isProcessing
                                        ? null
                                        : () => showSendProgressSheet(
                                            context,
                                            nextNumber: submissions.length + 1,
                                            onSend: (title, link) =>
                                                _sendProgress(
                                                  task,
                                                  title,
                                                  link,
                                                ),
                                          ),
                                    style: TextButton.styleFrom(
                                      foregroundColor: AppColors.textPrimary,
                                      textStyle: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    icon: const Icon(Icons.add_rounded),
                                    label: const Text('Kirim Pembaruan'),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          _StatusBanner(task: task),
                          ..._timeline(
                            submissions,
                            session,
                            canReview && !_isProcessing,
                          ),
                          if (submissions.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 32),
                              child: Center(
                                child: Column(
                                  children: [
                                    const Icon(
                                      Icons.inbox_outlined,
                                      size: 40,
                                      color: AppColors.textHint,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      canSend
                                          ? 'Belum ada progres.\nTekan '
                                                '"Kirim Pembaruan" untuk '
                                                'mengirim preview pertama.'
                                          : 'Belum ada progres yang '
                                                'dikirim tim.',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        height: 1.4,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Kiriman & tinjauan digabung lalu diurutkan dari yang terbaru.
  List<Widget> _timeline(
    List<Submission> submissions,
    SessionProvider session,
    bool canReview,
  ) {
    final events = <(DateTime, Widget)>[];
    for (final s in submissions) {
      events.add((
        s.createdAt,
        SubmissionCard(
          key: ValueKey('submission-${s.id}'),
          submission: s,
          author: session.userById(s.authorId),
          canReview: canReview,
          onReview: (status, message) => _review(s, status, message),
        ),
      ));
      if (s.isReviewed) {
        events.add((
          s.reviewedAt ?? s.createdAt,
          ReviewCard(
            key: ValueKey('review-${s.id}'),
            submission: s,
            reviewer: s.reviewerId == null
                ? null
                : session.userById(s.reviewerId!),
          ),
        ));
      }
    }
    events.sort((a, b) => b.$1.compareTo(a.$1));
    return [for (final e in events) e.$2];
  }

  Future<void> _sendProgress(Task task, String title, String link) async {
    if (_isProcessing) return;
    setState(() => _isProcessing = true);
    try {
      await context.read<ProjectProvider>().addSubmission(
        taskId: task.id,
        authorId: context.read<SessionProvider>().currentUser.id,
        title: title,
        link: link,
      );
      if (!mounted) return;
      _toast(context, 'Progres terkirim. Menunggu tinjauan PM.');
    } catch (e) {
      if (!mounted) return;
      _toast(context, 'Gagal mengirim progres: $e');
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _review(
    Submission submission,
    ReviewStatus status,
    String message,
  ) async {
    if (_isProcessing) return;
    setState(() => _isProcessing = true);
    try {
      await context.read<ProjectProvider>().reviewSubmission(
        submissionId: submission.id,
        reviewerId: context.read<SessionProvider>().currentUser.id,
        status: status,
        message: message,
      );
      if (!mounted) return;
      _toast(
        context,
        status == ReviewStatus.approved
            ? 'Tugas disetujui dan ditandai selesai.'
            : 'Revisi dikirim ke tim.',
      );
    } catch (e) {
      if (!mounted) return;
      _toast(context, 'Gagal mengirim tinjauan: $e');
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _updateTaskStatus(Task task, TaskStatus status) async {
    if (_isProcessing) return;
    setState(() => _isProcessing = true);
    try {
      await context.read<ProjectProvider>().updateTaskStatus(task.id, status);
    } catch (e) {
      if (!mounted) return;
      _toast(context, 'Gagal memperbarui status tugas: $e');
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  static void _toast(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

/// Info singkat di atas linimasa saat tugas sudah selesai atau dibatalkan.
class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.task});

  final Task task;

  @override
  Widget build(BuildContext context) {
    final (IconData icon, String text, Color color)? info =
        switch (task.status) {
          TaskStatus.draft => (
            Icons.edit_note_rounded,
            'Tugas ini masih berupa draf.',
            AppColors.draft,
          ),
          TaskStatus.done => (
            Icons.verified_rounded,
            'Tugas telah disetujui dan selesai.',
            AppColors.done,
          ),
          TaskStatus.cancelled => (
            Icons.block_rounded,
            'Tugas ini dibatalkan.',
            AppColors.textSecondary,
          ),
          _ => null,
        };
    if (info == null) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: info.$3.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(info.$1, color: info.$3, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              info.$2,
              style: TextStyle(fontSize: 12, color: info.$3),
            ),
          ),
        ],
      ),
    );
  }
}

enum _PmAction { publish, cancel, reactivate }

/// Menu ⋮ khusus PM: mulai kerjakan / batalkan / aktifkan kembali tugas.
class _PmMenu extends StatelessWidget {
  const _PmMenu({
    required this.task,
    required this.enabled,
    required this.onUpdateStatus,
  });

  final Task task;
  final bool enabled;
  final Future<void> Function(TaskStatus status) onUpdateStatus;

  Future<void> _onSelected(BuildContext context, _PmAction action) async {
    switch (action) {
      case _PmAction.publish:
        await onUpdateStatus(TaskStatus.inProgress);
      case _PmAction.cancel:
        final ok = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Batalkan tugas?'),
            content: Text('"${task.title}" akan ditandai Batal.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Tidak'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text(
                  'Batalkan tugas',
                  style: TextStyle(color: AppColors.danger),
                ),
              ),
            ],
          ),
        );
        if (ok == true) {
          await onUpdateStatus(TaskStatus.cancelled);
        }
      case _PmAction.reactivate:
        await onUpdateStatus(TaskStatus.inProgress);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<_PmAction>(
      enabled: enabled,
      tooltip: 'Opsi tugas',
      icon: const Icon(Icons.more_vert_rounded, color: Colors.white),
      onSelected: (a) => _onSelected(context, a),
      itemBuilder: (_) => [
        if (task.status == TaskStatus.draft)
          const PopupMenuItem(
            value: _PmAction.publish,
            child: Text('Mulai Kerjakan'),
          ),
        if (task.status.isActive)
          const PopupMenuItem(
            value: _PmAction.cancel,
            child: Text('Batalkan tugas'),
          ),
        if (task.status == TaskStatus.cancelled)
          const PopupMenuItem(
            value: _PmAction.reactivate,
            child: Text('Aktifkan kembali'),
          ),
      ],
    );
  }
}
