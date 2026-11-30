import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Latar gradasi lembut yang dipakai di hampir semua halaman.
class AppBackground extends StatelessWidget {
  const AppBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
      child: SizedBox.expand(child: child),
    );
  }
}
