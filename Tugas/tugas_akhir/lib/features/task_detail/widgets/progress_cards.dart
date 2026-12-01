import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/task_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/links.dart';
import '../../../data/models/models.dart';
import '../../../shared/widgets/user_avatar.dart';

/// Bingkai kartu pada linimasa Progress: avatar, tanggal • waktu relatif,
/// nama pengirim, lalu isi kartu.
class ProgressCardFrame extends StatelessWidget {
  const ProgressCardFrame({
    super.key,
    required this.user,
    required this.time,
    required this.children,
    this.highlighted = false,
  });

  final AppUser? user;
  final DateTime time;
  final List<Widget> children;

  /// Garis tepi tosca tebal untuk kartu yang butuh tindakan.
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: highlighted ? AppColors.primary : AppColors.inputBorder,
          width: highlighted ? 1.6 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              UserAvatar(user: user, size: 32),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${AppFormatters.date(time)}  •  '
                      '${AppFormatters.relative(time)}',
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.textHint,
                      ),
                    ),
                    Text(
                      user?.name ?? 'Tidak diketahui',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }
}

/// Baris "Label : isi" seperti di desain (Judul, Tautan, Status, Pesan).
class LabeledValue extends StatelessWidget {
  const LabeledValue({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 52,
            child: Text(label, style: const TextStyle(fontSize: 12)),
          ),
          const Text(':  ', style: TextStyle(fontSize: 12)),
          Expanded(child: child),
        ],
      ),
    );
  }
}

/// Kotak bergaris tipis berisi nilai (read-only).
class ValueBox extends StatelessWidget {
  const ValueBox({super.key, required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
          child: child,
        ),
      ),
    );
  }
}

/// Isi kiriman: Judul + Tautan (bisa diketuk untuk dibuka).
class SubmissionFields extends StatelessWidget {
  const SubmissionFields({super.key, required this.submission});

  final Submission submission;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        LabeledValue(
          label: 'Judul',
          child: ValueBox(
            child: Text(submission.title, style: const TextStyle(fontSize: 12)),
          ),
        ),
        LabeledValue(
          label: 'Tautan',
          child: Tooltip(
            message: 'Buka tautan',
            child: ValueBox(
              onTap: () => openLink(context, submission.link),
              child: Row(
                children: [
                  const Icon(
                    Icons.description_rounded,
                    size: 16,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      submission.link,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.primaryDark,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Kartu tinjauan dari PM: Status (Revisi / Disetujui) + Pesan.
class ReviewCard extends StatelessWidget {
  const ReviewCard({
    super.key,
    required this.submission,
    required this.reviewer,
  });

  final Submission submission;
  final AppUser? reviewer;

  @override
  Widget build(BuildContext context) {
    final message = submission.reviewMessage ?? '';
    return ProgressCardFrame(
      user: reviewer,
      time: submission.reviewedAt ?? submission.createdAt,
      children: [
        LabeledValue(
          label: 'Untuk',
          child: Text(
            submission.title,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
          ),
        ),
        LabeledValue(
          label: 'Status',
          child: Text(
            submission.reviewStatus.label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: submission.reviewStatus.color,
            ),
          ),
        ),
        LabeledValue(
          label: 'Pesan',
          child: ValueBox(
            child: Text(
              message.isEmpty ? '-' : message,
              style: const TextStyle(fontSize: 12, height: 1.35),
            ),
          ),
        ),
      ],
    );
  }
}

/// Tombol lebar biru ("Tinjau") atau abu-abu nonaktif ("Telah Ditinjau").
class WideButton extends StatelessWidget {
  const WideButton({super.key, required this.label, this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 38,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          disabledBackgroundColor: const Color(0xFFEDEFF2),
          disabledForegroundColor: AppColors.textSecondary,
          minimumSize: const Size.fromHeight(38),
        ),
        child: Text(label, style: const TextStyle(fontSize: 12.5)),
      ),
    );
  }
}
