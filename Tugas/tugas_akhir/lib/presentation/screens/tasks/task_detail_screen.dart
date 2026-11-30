import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../data/models/enums.dart';
import '../../../data/models/task_attachment_model.dart';
import '../../../data/models/task_comment_model.dart';
import '../../../data/models/task_model.dart';
import '../../../data/models/task_review_model.dart';
import '../../../data/models/workspace_member_model.dart';
import '../../../data/models/workspace_model.dart';
import '../../../services/task_collaboration_service.dart';
import '../../../services/task_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/cf_button.dart';
import '../../widgets/priority_badge.dart';
import '../../widgets/status_badge.dart';

class TaskDetailScreen extends StatefulWidget {
  const TaskDetailScreen({
    super.key,
    required this.workspace,
    required this.task,
    required this.currentMember,
    required this.memberNames,
  });

  final WorkspaceModel workspace;
  final TaskModel task;
  final WorkspaceMemberModel currentMember;
  final Map<String, String> memberNames;

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen>
    with SingleTickerProviderStateMixin {
  final _collabSvc = TaskCollaborationService();
  final _taskSvc = TaskService();
  late TabController _tabCtrl;

  final _commentCtrl = TextEditingController();
  final _attachUrlCtrl = TextEditingController();
  final _reviewFeedbackCtrl = TextEditingController();

  bool _submittingComment = false;
  bool _submittingAttach = false;
  bool _submittingReview = false;
  bool _submittingStatus = false;

  late TaskModel _task;

  @override
  void initState() {
    super.initState();
    _task = widget.task;
    _tabCtrl = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _commentCtrl.dispose();
    _attachUrlCtrl.dispose();
    _reviewFeedbackCtrl.dispose();
    super.dispose();
  }

  bool get _isPm => widget.currentMember.role == MemberRole.pm;
  bool get _isPic => _task.picMemberId == widget.currentMember.userId;

  String _memberName(String uid) =>
      widget.memberNames[uid] ?? uid.substring(0, 8);

  void _snack(String msg, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: error ? AppColors.error : null,
      ),
    );
  }

  Future<void> _changeStatus(TaskStatus newStatus) async {
    setState(() => _submittingStatus = true);
    try {
      await _taskSvc.updateTaskStatus(
        workspaceId: widget.workspace.id,
        taskId: _task.id,
        newStatus: newStatus,
      );
      _snack('Status berhasil diperbarui!');
      final updated = await _taskSvc.getTask(widget.workspace.id, _task.id);
      if (mounted && updated != null) setState(() => _task = updated);
    } catch (e) {
      _snack(e.toString().replaceAll('Exception: ', ''), error: true);
    } finally {
      if (mounted) setState(() => _submittingStatus = false);
    }
  }

  Future<void> _submitForReview() async {
    setState(() => _submittingStatus = true);
    try {
      await _collabSvc.submitForReview(
        workspaceId: widget.workspace.id,
        taskId: _task.id,
      );
      _snack('Tugas diajukan untuk review!');
      final updated = await _taskSvc.getTask(widget.workspace.id, _task.id);
      if (mounted && updated != null) setState(() => _task = updated);
    } catch (e) {
      _snack(e.toString().replaceAll('Exception: ', ''), error: true);
    } finally {
      if (mounted) setState(() => _submittingStatus = false);
    }
  }

  Future<void> _reviewTask(String reviewId, ReviewDecision decision) async {
    final feedback = _reviewFeedbackCtrl.text.trim();
    if (decision == ReviewDecision.revision && feedback.isEmpty) {
      _snack('Catatan revisi wajib diisi', error: true);
      return;
    }
    setState(() => _submittingReview = true);
    try {
      await _collabSvc.reviewTask(
        workspaceId: widget.workspace.id,
        taskId: _task.id,
        reviewId: reviewId,
        decision: decision,
        feedback: feedback.isEmpty ? null : feedback,
      );
      _reviewFeedbackCtrl.clear();
      _snack(
        decision == ReviewDecision.approved
            ? 'Tugas disetujui!'
            : 'Revisi diminta.',
      );
      final updated = await _taskSvc.getTask(widget.workspace.id, _task.id);
      if (mounted && updated != null) setState(() => _task = updated);
    } catch (e) {
      _snack(e.toString().replaceAll('Exception: ', ''), error: true);
    } finally {
      if (mounted) setState(() => _submittingReview = false);
    }
  }

  Future<void> _addComment() async {
    final text = _commentCtrl.text.trim();
    if (text.isEmpty) return;
    setState(() => _submittingComment = true);
    try {
      await _collabSvc.addComment(
        workspaceId: widget.workspace.id,
        taskId: _task.id,
        commentText: text,
      );
      _commentCtrl.clear();
    } catch (e) {
      _snack(e.toString().replaceAll('Exception: ', ''), error: true);
    } finally {
      if (mounted) setState(() => _submittingComment = false);
    }
  }

  Future<void> _addAttachment() async {
    final url = _attachUrlCtrl.text.trim();
    if (url.isEmpty) return;
    setState(() => _submittingAttach = true);
    try {
      await _collabSvc.addAttachment(
        workspaceId: widget.workspace.id,
        taskId: _task.id,
        fileUrl: url,
      );
      _attachUrlCtrl.clear();
      _snack('Lampiran ditambahkan!');
    } catch (e) {
      _snack(e.toString().replaceAll('Exception: ', ''), error: true);
    } finally {
      if (mounted) setState(() => _submittingAttach = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Gradient AppBar
          _buildHeader(),
          // Task info card
          _buildInfoCard(),
          // Tab bar
          Container(
            color: Colors.white,
            child: TabBar(
              controller: _tabCtrl,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textSecondary,
              indicatorColor: AppColors.primary,
              indicatorWeight: 2.5,
              labelStyle: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
              unselectedLabelStyle: GoogleFonts.poppins(fontSize: 12),
              tabs: const [
                Tab(text: 'Komentar'),
                Tab(text: 'Lampiran'),
                Tab(text: 'Review'),
              ],
            ),
          ),
          // Tab content
          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: [
                _buildCommentsTab(),
                _buildAttachmentsTab(),
                _buildReviewTab(),
              ],
            ),
          ),
        ],
      ),
      // Bottom action bar
      bottomNavigationBar: _buildActionBar(),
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
          padding: const EdgeInsets.fromLTRB(8, 8, 16, 20),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.of(context).pop(),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _task.title,
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      widget.workspace.name,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: Colors.white.withAlpha(200),
                      ),
                    ),
                  ],
                ),
              ),
              StatusBadge(status: _task.status),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    final dateFormat = DateFormat('d MMM yyyy', 'id_ID');
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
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
          if (_task.description != null && _task.description!.isNotEmpty) ...[
            Text(
              _task.description!,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            const Divider(height: 20),
          ],
          Row(
            children: [
              _infoChip(
                Icons.person_outline,
                _memberName(_task.picMemberId),
                AppColors.statGreen,
                AppColors.statGreenFg,
              ),
              const SizedBox(width: 8),
              PriorityBadge(priority: _task.priority),
            ],
          ),
          if (_task.startDate != null || _task.deadline != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                if (_task.startDate != null)
                  _infoChip(
                    Icons.play_arrow_outlined,
                    dateFormat.format(_task.startDate!),
                    const Color(0xFFF3F4F6),
                    AppColors.textSecondary,
                  ),
                if (_task.startDate != null) const SizedBox(width: 8),
                if (_task.deadline != null)
                  _infoChip(
                    Icons.flag_outlined,
                    dateFormat.format(_task.deadline!),
                    _task.isOverdue
                        ? const Color(0xFFFFEBEB)
                        : const Color(0xFFF3F4F6),
                    _task.isOverdue ? AppColors.error : AppColors.textSecondary,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _infoChip(
    IconData icon,
    String label,
    Color bg,
    Color fg,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }

  // ─── Comments Tab ───────────────────────────────────────────────────────────

  Widget _buildCommentsTab() {
    return Column(
      children: [
        Expanded(
          child: StreamBuilder<List<TaskCommentModel>>(
            stream: _collabSvc.watchComments(
              widget.workspace.id,
              _task.id,
            ),
            builder: (_, snap) {
              final comments = snap.data ?? [];
              if (comments.isEmpty) {
                return _emptyState(
                  Icons.chat_bubble_outline,
                  'Belum ada komentar',
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                itemCount: comments.length,
                itemBuilder: (_, i) => _CommentTile(
                  comment: comments[i],
                  memberName: _memberName(comments[i].userId),
                ),
              );
            },
          ),
        ),
        // Comment input
        Container(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: AppColors.shadow,
                blurRadius: 8,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _commentCtrl,
                  decoration: InputDecoration(
                    hintText: 'Tulis komentar...',
                    hintStyle: GoogleFonts.poppins(
                      fontSize: 13,
                      color: AppColors.textHint,
                    ),
                    filled: true,
                    fillColor: AppColors.background,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                  ),
                  style: GoogleFonts.poppins(fontSize: 13),
                  maxLines: null,
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: _submittingComment ? null : _addComment,
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    shape: BoxShape.circle,
                  ),
                  child: _submittingComment
                      ? const Center(
                          child: SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation(Colors.white),
                            ),
                          ),
                        )
                      : const Icon(
                          Icons.send_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ─── Attachments Tab ────────────────────────────────────────────────────────

  Widget _buildAttachmentsTab() {
    return Column(
      children: [
        Expanded(
          child: StreamBuilder<List<TaskAttachmentModel>>(
            stream: _collabSvc.watchAttachments(
              widget.workspace.id,
              _task.id,
            ),
            builder: (_, snap) {
              final attachments = snap.data ?? [];
              if (attachments.isEmpty) {
                return _emptyState(
                  Icons.attach_file,
                  'Belum ada lampiran',
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                itemCount: attachments.length,
                itemBuilder: (_, i) => _AttachmentTile(
                  attachment: attachments[i],
                  onDelete: (_isPm ||
                          attachments[i].uploadedBy ==
                              widget.currentMember.userId)
                      ? () async {
                          await _collabSvc.deleteAttachment(
                            workspaceId: widget.workspace.id,
                            taskId: _task.id,
                            attachmentId: attachments[i].id,
                          );
                        }
                      : null,
                ),
              );
            },
          ),
        ),
        // Add attachment input
        Container(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: AppColors.shadow,
                blurRadius: 8,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _attachUrlCtrl,
                  decoration: InputDecoration(
                    hintText: 'https://link-lampiran.com',
                    hintStyle: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppColors.textHint,
                    ),
                    filled: true,
                    fillColor: AppColors.background,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    prefixIcon: const Icon(
                      Icons.link,
                      color: AppColors.textSecondary,
                      size: 18,
                    ),
                  ),
                  style: GoogleFonts.poppins(fontSize: 12),
                  keyboardType: TextInputType.url,
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: _submittingAttach ? null : _addAttachment,
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    shape: BoxShape.circle,
                  ),
                  child: _submittingAttach
                      ? const Center(
                          child: SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation(Colors.white),
                            ),
                          ),
                        )
                      : const Icon(
                          Icons.add,
                          color: Colors.white,
                          size: 22,
                        ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ─── Review Tab ─────────────────────────────────────────────────────────────

  Widget _buildReviewTab() {
    return StreamBuilder<List<TaskReviewModel>>(
      stream: _collabSvc.watchReviews(widget.workspace.id, _task.id),
      builder: (_, snap) {
        final reviews = snap.data ?? [];
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
          children: [
            // PM review panel (if in_review and user is PM)
            if (_isPm && _task.status == TaskStatus.inReview) ...[
              _reviewPanel(reviews),
              const SizedBox(height: 16),
            ],
            // History of reviews
            if (reviews.isEmpty)
              _emptyState(
                Icons.rate_review_outlined,
                'Belum ada review',
              )
            else
              ...reviews.map((r) => _ReviewTile(
                    review: r,
                    memberName: _memberName(r.submittedBy),
                    reviewerName:
                        r.reviewedBy != null ? _memberName(r.reviewedBy!) : null,
                  )),
          ],
        );
      },
    );
  }

  Widget _reviewPanel(List<TaskReviewModel> reviews) {
    final pendingReview = reviews.where((r) => r.decision == null).firstOrNull;
    if (pendingReview == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.statusInReview.withAlpha(80)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.rate_review_outlined,
                color: AppColors.statusInReview,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Review Tugas',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.statusInReview,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _reviewFeedbackCtrl,
            decoration: InputDecoration(
              hintText: 'Catatan review (wajib jika revisi)...',
              hintStyle: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColors.textHint,
              ),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 10,
              ),
            ),
            style: GoogleFonts.poppins(fontSize: 13),
            maxLines: 3,
            minLines: 2,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _submittingReview
                      ? null
                      : () => _reviewTask(
                            pendingReview.id,
                            ReviewDecision.revision,
                          ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: const BorderSide(color: AppColors.error),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: const Icon(Icons.undo, size: 16),
                  label: Text(
                    'Revisi',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _submittingReview
                      ? null
                      : () => _reviewTask(
                            pendingReview.id,
                            ReviewDecision.approved,
                          ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.statusDone,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: const Icon(Icons.check, size: 16),
                  label: Text(
                    'Setujui',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Action Bar ─────────────────────────────────────────────────────────────

  Widget? _buildActionBar() {
    // Member PIC: show "Mulai" or "Ajukan Review"
    if (!_isPm && _isPic) {
      if (_task.status == TaskStatus.todo) {
        return _actionBar(
          label: 'Mulai Kerjakan',
          icon: Icons.play_arrow_rounded,
          color: AppColors.secondary,
          onTap: () => _changeStatus(TaskStatus.inProgress),
        );
      }
      if (_task.status == TaskStatus.inProgress) {
        return _actionBar(
          label: 'Ajukan Review',
          icon: Icons.send_outlined,
          color: AppColors.statusInReview,
          onTap: _submitForReview,
        );
      }
      if (_task.status == TaskStatus.revision) {
        return _actionBar(
          label: 'Kerjakan Ulang',
          icon: Icons.replay_rounded,
          color: AppColors.secondary,
          onTap: () => _changeStatus(TaskStatus.inProgress),
        );
      }
    }

    // PM: change status directly
    if (_isPm) {
      if (_task.status == TaskStatus.todo) {
        return _actionBar(
          label: 'Mulai Kerjakan',
          icon: Icons.play_arrow_rounded,
          color: AppColors.secondary,
          onTap: () => _changeStatus(TaskStatus.inProgress),
        );
      }
      if (_task.status == TaskStatus.done && !_task.isArchived) {
        return _actionBar(
          label: 'Arsipkan Tugas',
          icon: Icons.archive_outlined,
          color: AppColors.textSecondary,
          onTap: () async {
            await _taskSvc.archiveTask(
              workspaceId: widget.workspace.id,
              taskId: _task.id,
            );
            if (mounted) Navigator.of(context).pop();
          },
        );
      }
    }

    return null;
  }

  Widget _actionBar({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: CfButton(
        label: label,
        icon: icon,
        onPressed: _submittingStatus ? null : onTap,
        isLoading: _submittingStatus,
        backgroundColor: color,
      ),
    );
  }

  Widget _emptyState(IconData icon, String label) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 56, color: AppColors.textHint),
          const SizedBox(height: 10),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Sub-widgets ─────────────────────────────────────────────────────────────

class _CommentTile extends StatelessWidget {
  const _CommentTile({required this.comment, required this.memberName});

  final TaskCommentModel comment;
  final String memberName;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                memberName.isNotEmpty ? memberName[0].toUpperCase() : 'U',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      memberName,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (comment.createdAt != null)
                      Text(
                        DateFormat('d MMM HH:mm', 'id_ID')
                            .format(comment.createdAt!),
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          color: AppColors.textSecondary,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(12),
                      bottomLeft: Radius.circular(12),
                      bottomRight: Radius.circular(12),
                    ),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    comment.commentText,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: AppColors.textPrimary,
                    ),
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

class _AttachmentTile extends StatelessWidget {
  const _AttachmentTile({required this.attachment, this.onDelete});

  final TaskAttachmentModel attachment;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final uri = Uri.tryParse(attachment.fileUrl);
    final fileName = uri?.pathSegments.lastOrNull ?? 'Lampiran';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.statBlue,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.link_rounded,
              color: AppColors.statBlueFg,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fileName,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  attachment.fileUrl,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: AppColors.secondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (onDelete != null)
            IconButton(
              icon: const Icon(
                Icons.delete_outline,
                color: AppColors.error,
                size: 20,
              ),
              onPressed: onDelete,
            ),
        ],
      ),
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({
    required this.review,
    required this.memberName,
    this.reviewerName,
  });

  final TaskReviewModel review;
  final String memberName;
  final String? reviewerName;

  @override
  Widget build(BuildContext context) {
    final decided = review.decision != null;
    final approved = review.decision == ReviewDecision.approved;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: decided
              ? (approved ? AppColors.statusDone.withAlpha(80) : AppColors.error.withAlpha(80))
              : AppColors.statusInReview.withAlpha(80),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                decided
                    ? (approved ? Icons.check_circle : Icons.undo)
                    : Icons.hourglass_top_rounded,
                size: 18,
                color: decided
                    ? (approved ? AppColors.statusDone : AppColors.error)
                    : AppColors.statusInReview,
              ),
              const SizedBox(width: 6),
              Text(
                decided
                    ? (approved ? 'Disetujui' : 'Revisi Diminta')
                    : 'Menunggu Review',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: decided
                      ? (approved ? AppColors.statusDone : AppColors.error)
                      : AppColors.statusInReview,
                ),
              ),
              const Spacer(),
              if (review.submittedAt != null)
                Text(
                  DateFormat('d MMM', 'id_ID').format(review.submittedAt!),
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Diajukan oleh: $memberName',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          if (reviewerName != null) ...[
            Text(
              'Direview oleh: $reviewerName',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
          if (review.feedback != null && review.feedback!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: approved ? AppColors.statGreen : const Color(0xFFFFEBEB),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.format_quote,
                    size: 16,
                    color: approved ? AppColors.statusDone : AppColors.error,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      review.feedback!,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: approved
                            ? AppColors.statGreenFg
                            : AppColors.error,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
