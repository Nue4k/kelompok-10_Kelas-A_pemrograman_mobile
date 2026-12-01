import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/models/models.dart';
import 'progress_cards.dart';

/// Kartu kiriman preview dari anggota tim.
/// - PM + belum ditinjau: tombol "Tinjau" membuka form Status + Pesan.
/// - Sudah ditinjau     : tombol abu-abu "Telah Ditinjau".
/// - Anggota + belum    : tombol abu-abu "Menunggu Tinjauan".
class SubmissionCard extends StatefulWidget {
  const SubmissionCard({
    super.key,
    required this.submission,
    required this.author,
    required this.canReview,
    required this.onReview,
    this.showActions = true,
  });

  final Submission submission;
  final AppUser? author;

  /// true jika pengguna saat ini PM dan tugas masih aktif.
  final bool canReview;
  final void Function(ReviewStatus status, String message) onReview;

  /// false = tampilan anggota: kartu tanpa tombol, sesuai desain.
  final bool showActions;

  @override
  State<SubmissionCard> createState() => _SubmissionCardState();
}

class _SubmissionCardState extends State<SubmissionCard> {
  final _formKey = GlobalKey<FormState>();
  final _messageController = TextEditingController();
  bool _reviewing = false;
  ReviewStatus? _status;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _send() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    widget.onReview(_status!, _messageController.text);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.submission;
    final pendingForPm = !s.isReviewed && widget.canReview;

    return ProgressCardFrame(
      user: widget.author,
      time: s.createdAt,
      highlighted: pendingForPm,
      children: [
        SubmissionFields(submission: s),
        if (widget.showActions) const SizedBox(height: 4),
        if (!widget.showActions)
          const SizedBox.shrink()
        else if (s.isReviewed)
          const WideButton(label: 'Telah Ditinjau')
        else if (!widget.canReview)
          const WideButton(label: 'Menunggu Tinjauan')
        else if (!_reviewing)
          WideButton(
            label: 'Tinjau',
            onPressed: () => setState(() => _reviewing = true),
          )
        else
          _buildReviewForm(),
      ],
    );
  }

  Widget _buildReviewForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(height: 16),
          DropdownButtonFormField<ReviewStatus>(
            initialValue: _status,
            hint: const Text('Status', style: TextStyle(fontSize: 13)),
            isExpanded: true,
            icon: const Icon(Icons.keyboard_arrow_down_rounded),
            items: const [
              DropdownMenuItem(
                value: ReviewStatus.revision,
                child: Text(
                  'Revisi',
                  style: TextStyle(color: AppColors.danger, fontSize: 13),
                ),
              ),
              DropdownMenuItem(
                value: ReviewStatus.approved,
                child: Text(
                  'Disetujui (ACC)',
                  style: TextStyle(color: AppColors.done, fontSize: 13),
                ),
              ),
            ],
            onChanged: (v) => setState(() => _status = v),
            validator: (v) => v == null ? 'Pilih status tinjauan' : null,
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _messageController,
            minLines: 1,
            maxLines: 4,
            style: const TextStyle(fontSize: 13),
            decoration: InputDecoration(
              hintText: _status == ReviewStatus.approved
                  ? 'Pesan (opsional)'
                  : 'Pesan',
              filled: true,
              fillColor: const Color(0xFFF5F7FA),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: BorderSide.none,
              ),
              suffixIcon: IconButton(
                tooltip: 'Kirim tinjauan',
                icon: const Icon(Icons.send_rounded, color: AppColors.primary),
                onPressed: _send,
              ),
            ),
            validator: (v) =>
                _status == ReviewStatus.revision && (v?.trim() ?? '').isEmpty
                ? 'Tuliskan catatan revisi'
                : null,
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => setState(() {
                _reviewing = false;
                _status = null;
                _messageController.clear();
              }),
              child: const Text('Batal'),
            ),
          ),
        ],
      ),
    );
  }
}
