import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

/// Judul bagian, dengan tombol "+" opsional di kanan (contoh: "Workspace  [+]").
class SectionTitle extends StatelessWidget {
  const SectionTitle({
    super.key,
    required this.title,
    this.onAdd,
    this.addTooltip = 'Tambah',
    this.trailing,
  });

  final String title;
  final VoidCallback? onAdd;
  final String addTooltip;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(title, style: AppTextStyles.sectionTitle)),
        ?trailing,
        if (onAdd != null)
          AddSquareButton(onPressed: onAdd!, tooltip: addTooltip),
      ],
    );
  }
}

/// Tombol kotak putih berisi ikon "+".
class AddSquareButton extends StatelessWidget {
  const AddSquareButton({
    super.key,
    required this.onPressed,
    this.tooltip = 'Tambah',
  });

  final VoidCallback onPressed;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white,
        elevation: 2,
        shadowColor: Colors.black26,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onPressed,
          child: const SizedBox(
            width: 34,
            height: 34,
            child: Icon(
              Icons.add_rounded,
              color: AppColors.textPrimary,
              size: 24,
            ),
          ),
        ),
      ),
    );
  }
}
