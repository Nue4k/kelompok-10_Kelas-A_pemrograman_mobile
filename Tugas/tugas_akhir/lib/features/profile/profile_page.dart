import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/app_result.dart';
import '../../data/models/models.dart';
import '../../providers/session_provider.dart';
import '../../shared/widgets/app_background.dart';
import '../../shared/widgets/gradient_header.dart';
import '../../shared/widgets/role_badge.dart';
import 'widgets/profile_menu_tile.dart';

// Warna menu Logout, hanya dipakai di halaman ini.
const _logoutBackground = Color(0xFFFEE2E2);
const _logoutForeground = Color(0xFFEF4444);

/// Pengaturan akun pengguna.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Yakin ingin keluar dari akun ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final result = await context.read<SessionProvider>().authService.signOut();
    if (!context.mounted) return;
    if (result case AppFailure(:final message)) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<SessionProvider>().currentUser;

    return AppBackground(
      child: Column(
        children: [
          const GradientHeader(title: 'Profil', variant: HeaderVariant.sky),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
              children: [
                _UserCard(user: user),
                const SizedBox(height: 20),
                const Text('Akun', style: AppTextStyles.sectionTitle),
                const SizedBox(height: 10),
                ProfileMenuTile(
                  icon: Icons.account_circle_outlined,
                  label: 'Kelola Profil',
                  onTap: () => context.push(AppRoutes.manageProfile),
                ),
                ProfileMenuTile(
                  icon: Icons.lock_outline_rounded,
                  label: 'Password & Keamanan',
                  onTap: () => context.push(AppRoutes.passwordSecurity),
                ),
                ProfileMenuTile(
                  icon: Icons.notifications_none_rounded,
                  label: 'Notifikasi',
                  onTap: () => context.push(AppRoutes.notifications),
                ),
                ProfileMenuTile(
                  icon: Icons.translate_rounded,
                  label: 'Bahasa',
                  onTap: () => context.push(AppRoutes.language),
                ),
                ProfileMenuTile(
                  icon: Icons.logout_rounded,
                  label: 'Logout',
                  background: _logoutBackground,
                  foreground: _logoutForeground,
                  onTap: () => _confirmLogout(context),
                ),
                const SizedBox(height: 20),
                const Text('Preferensi', style: AppTextStyles.sectionTitle),
                const SizedBox(height: 10),
                // Isi kedua menu ini belum dikerjakan sesuai permintaan.
                const ProfileMenuTile(
                  icon: Icons.info_outline_rounded,
                  label: 'Tentang Kami',
                ),
                const ProfileMenuTile(
                  icon: Icons.contrast_rounded,
                  label: 'Tema',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  const _UserCard({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 28,
            backgroundColor: AppColors.border,
            child: Icon(
              Icons.person_rounded,
              size: 32,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  user.email.isEmpty ? '-' : user.email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption,
                ),
                const SizedBox(height: 6),
                RoleBadge(role: user.role),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
