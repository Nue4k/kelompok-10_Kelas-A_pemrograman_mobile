import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

enum HeaderVariant {
  /// Gradasi tosca ke biru (Workspace, Tugas, Detail).
  teal,

  /// Biru langit polos (Beranda, Notifikasi).
  sky,
}

/// Wadah header berwarna dengan sudut bawah membulat.
/// Dipakai langsung jika isi header custom (misalnya header Beranda).
class AppHeaderContainer extends StatelessWidget {
  const AppHeaderContainer({
    super.key,
    required this.child,
    this.variant = HeaderVariant.teal,
    this.padding = const EdgeInsets.fromLTRB(16, 12, 16, 16),
  });

  final Widget child;
  final HeaderVariant variant;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: variant == HeaderVariant.sky ? AppColors.sky : null,
        gradient: variant == HeaderVariant.teal
            ? AppColors.headerGradient
            : null,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(14)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Header standar: judul di tengah, tombol kembali opsional di kiri.
class GradientHeader extends StatelessWidget {
  const GradientHeader({
    super.key,
    required this.title,
    this.showBack = false,
    this.onBack,
    this.trailing,
    this.variant = HeaderVariant.teal,
  });

  final String title;
  final bool showBack;
  final VoidCallback? onBack;
  final Widget? trailing;
  final HeaderVariant variant;

  @override
  Widget build(BuildContext context) {
    return AppHeaderContainer(
      variant: variant,
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 14),
      child: SizedBox(
        height: 40,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 48),
              child: Text(
                title,
                style: AppTextStyles.headerTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (showBack)
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  tooltip: 'Kembali',
                  icon: const Icon(
                    Icons.chevron_left_rounded,
                    color: Colors.white,
                    size: 30,
                  ),
                  onPressed: onBack ?? () => Navigator.of(context).maybePop(),
                ),
              ),
            if (trailing != null)
              Align(alignment: Alignment.centerRight, child: trailing),
          ],
        ),
      ),
    );
  }
}
