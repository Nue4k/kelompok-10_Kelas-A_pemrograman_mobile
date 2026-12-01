import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../providers/project_provider.dart';
import '../../../providers/session_provider.dart';

/// Bottom sheet profil agensi: banner, identitas, statistik, dan kode
/// bergabung untuk dibagikan ke anggota.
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
    final project = context.watch<ProjectProvider>();
    final agency = session.agency;

    final workspaces = project.workspaces;
    final activeCount = workspaces
        .where((w) => project.activeTaskCount(w.id) > 0)
        .length;
    final description = agency.description.trim();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _AgencyBanner(),
            const SizedBox(height: 12),
            Text(
              agency.name,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 2),
            Text(agency.tagline, style: AppTextStyles.body),
            const SizedBox(height: 12),
            Text(
              description.isEmpty ? 'Belum ada deskripsi agensi.' : description,
              style: const TextStyle(
                fontSize: 12.5,
                height: 1.45,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    icon: Icons.grid_view_rounded,
                    label: 'Total Project',
                    value: workspaces.length,
                    color: AppColors.done,
                    background: AppColors.doneBg,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatCard(
                    icon: Icons.folder_copy_rounded,
                    label: 'Project Selesai',
                    value: workspaces.length - activeCount,
                    color: AppColors.priorityLow,
                    background: AppColors.priorityLowBg,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    icon: Icons.check_circle_rounded,
                    label: 'Project Aktif',
                    value: activeCount,
                    color: AppColors.draft,
                    background: AppColors.draftBg,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatCard(
                    icon: Icons.groups_rounded,
                    label: 'Anggota',
                    value: session.members.length,
                    color: AppColors.inProgress,
                    background: AppColors.inProgressBg,
                  ),
                ),
              ],
            ),
            if (session.isProjectManager) ...[
              const SizedBox(height: 18),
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
                'Bagikan kode ini ke anggota tim agar mereka dapat bergabung.',
                style: AppTextStyles.caption,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Banner agensi. Gambar belum ada di model, jadi dipakai blok gradasi
/// dengan ikon agensi di sudut kiri bawah.
class _AgencyBanner extends StatelessWidget {
  const _AgencyBanner();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 150,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: double.infinity,
            height: 130,
            decoration: BoxDecoration(
              gradient: AppColors.headerGradient,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          Positioned(
            left: 12,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border),
              ),
              child: const CircleAvatar(
                radius: 26,
                backgroundColor: Colors.white,
                child: Icon(
                  Icons.apartment_rounded,
                  color: AppColors.primary,
                  size: 30,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.background,
  });

  final IconData icon;
  final String label;
  final int value;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
                Text(
                  '$value',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: color,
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
