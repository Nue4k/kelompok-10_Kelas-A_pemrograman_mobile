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
    this.displayName,
  });

  final AppUser? user;

  /// Ganti nama yang tampil (misalnya "Project Manager" pada kartu review).
  final String? displayName;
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
                      '${AppFormatters.relativeShort(time)}',
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.textHint,
                      ),
                    ),
                    Text(
                      displayName ?? user?.name ?? 'Tidak diketahui',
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
///
/// - Tampilan PM     : menyebut kiriman yang ditinjau ("Untuk").
/// - Tampilan anggota: nama tampil sebagai peran ("Project Manager") dan
///   tombol "Tinjau" untuk membuka detail tinjauan ([onOpen]).
class ReviewCard extends StatelessWidget {
  const ReviewCard({
    super.key,
    required this.submission,
    required this.reviewer,
    this.onOpen,
  });

  final Submission submission;
  final AppUser? reviewer;

  /// Diisi pada tampilan anggota; null = tampilan PM (tanpa tombol).
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final message = submission.reviewMessage ?? '';
    final memberView = onOpen != null;
    return ProgressCardFrame(
      user: reviewer,
      time: submission.reviewedAt ?? submission.createdAt,
      displayName: memberView ? UserRole.projectManager.label : null,
      highlighted: memberView,
      children: [
        if (!memberView)
          LabeledValue(
            label: 'Untuk',
            child: Text(
              submission.title,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ),
        LabeledValue(
          label: 'Status',
          child: ValueBox(
            child: Text(
              submission.reviewStatus.label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: submission.reviewStatus.color,
              ),
            ),
          ),
        ),
        LabeledValue(
          label: 'Pesan',
          child: ValueBox(
            child: Text(
              message.isEmpty ? '-' : message,
              maxLines: memberView ? 2 : null,
              overflow: memberView ? TextOverflow.ellipsis : null,
              style: const TextStyle(fontSize: 12, height: 1.35),
            ),
          ),
        ),
        if (memberView) ...[
          const SizedBox(height: 4),
          WideButton(label: 'Tinjau', onPressed: onOpen),
        ],
      ],
    );
  }
}

/// Detail tinjauan untuk anggota (tampilan "‹ Tinjau"):
/// kiriman yang ditinjau, chip status, dan pesan lengkap dari PM.
class ReviewDetailCard extends StatelessWidget {
  const ReviewDetailCard({
    super.key,
    required this.submission,
    required this.author,
  });

  final Submission submission;
  final AppUser? author;

  @override
  Widget build(BuildContext context) {
    final message = submission.reviewMessage?.trim() ?? '';
    final status = submission.reviewStatus;
    return ProgressCardFrame(
      user: author,
      time: submission.createdAt,
      children: [
        SubmissionFields(submission: submission),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 7),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: AppColors.border),
          ),
          child: Text(
            status.label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: status.color,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF3F4F6),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            message.isEmpty ? 'Tidak ada pesan dari Project Manager.' : message,
            style: TextStyle(
              fontSize: 12,
              height: 1.4,
              color: message.isEmpty
                  ? AppColors.textSecondary
                  : AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

/// Tombol lebar biru ("Tinjau") atau abu-abu nonaktif ("Telah Ditinjau").
class WideButton extends StatelessWidget {
  const WideButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;

  /// Ikon opsional di kiri label (misalnya ikon kirim).
  final IconData? icon;

  /// true = tampilkan indikator putar dan nonaktifkan tombol.
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final text = Text(label, style: const TextStyle(fontSize: 12.5));
    return SizedBox(
      width: double.infinity,
      height: 38,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          disabledBackgroundColor: const Color(0xFFEDEFF2),
          disabledForegroundColor: AppColors.textSecondary,
          minimumSize: const Size.fromHeight(38),
        ),
        child: isLoading
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : icon == null
            ? text
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 18),
                  const SizedBox(width: 8),
                  text,
                ],
              ),
      ),
    );
  }
}
