import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../providers/session_provider.dart';
import '../../../shared/widgets/user_avatar.dart';

/// Bottom sheet info agensi: kode bergabung untuk dibagikan ke anggota,
/// akun yang sedang dipakai, dan tombol ganti peran (mode demo).
Future<void> showAgencyInfoSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    // Tinggi sheet mengikuti isi, tidak dibatasi 9/16 layar.
    isScrollControlled: true,
    backgroundColor: Colors.white,
    builder: (_) => const _AgencyInfoSheet(),
  );
}

class _AgencyInfoSheet extends StatelessWidget {
  const _AgencyInfoSheet();

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>();
    final agency = session.agency;
    final user = session.currentUser;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              agency.name,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            Text(agency.tagline, style: AppTextStyles.caption),
            const SizedBox(height: 16),

            // Kode bergabung
            const Text('Kode Bergabung Agensi', style: AppTextStyles.label),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.fromLTRB(14, 4, 4, 4),
              decoration: BoxDecoration(
                color: AppColors.inProgressBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: SelectableText(
                      agency.joinCode,
                      style: const TextStyle(
                        fontSize: 18,
                        letterSpacing: 2,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Salin kode',
                    icon: const Icon(
                      Icons.copy_rounded,
                      color: AppColors.primary,
                    ),
                    onPressed: () async {
                      await Clipboard.setData(
                        ClipboardData(text: agency.joinCode),
                      );
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Kode agensi disalin')),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Bagikan kode ini ke anggota tim agar mereka bisa bergabung.',
              style: AppTextStyles.caption,
            ),
            const SizedBox(height: 20),

            // Akun aktif
            const Text('Masuk sebagai', style: AppTextStyles.label),
            const SizedBox(height: 8),
            Row(
              children: [
                UserAvatar(user: user, size: 40),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user.name, style: AppTextStyles.cardTitle),
                      Text(user.role.label, style: AppTextStyles.caption),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Mode demo: sebelum ada login, peran bisa diganti dari sini.
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.swap_horiz_rounded),
                label: Text(
                  session.isProjectManager
                      ? 'Lihat sebagai Anggota Tim (demo)'
                      : 'Lihat sebagai Project Manager (demo)',
                ),
                onPressed: () {
                  session.switchRole();
                  Navigator.of(context).pop();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
