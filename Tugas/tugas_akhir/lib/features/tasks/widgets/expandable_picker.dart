import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Baris dropdown yang bisa dibuka-tutup (contoh: "Tim", "Prioritas").
/// Isi pilihan ditampilkan di bawahnya saat terbuka.
class ExpandablePicker extends StatefulWidget {
  const ExpandablePicker({
    super.key,
    required this.title,
    required this.children,
    this.hasError = false,
  });

  final String title;
  final List<Widget> children;
  final bool hasError;

  @override
  State<ExpandablePicker> createState() => _ExpandablePickerState();
}

class _ExpandablePickerState extends State<ExpandablePicker> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    // Latar putih dari Material (bukan dari decoration) agar efek sentuh
    // pada CheckboxListTile/RadioListTile di dalamnya tetap terlihat.
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(8),
      clipBehavior: Clip.antiAlias,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: widget.hasError
                ? AppColors.danger
                : (_open ? AppColors.inputBorder : AppColors.border),
          ),
        ),
        child: Column(
          children: [
            Semantics(
              button: true,
              expanded: _open,
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => setState(() => _open = !_open),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      AnimatedRotation(
                        turns: _open ? 0.5 : 0,
                        duration: const Duration(milliseconds: 180),
                        child: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: AppColors.inputBorder,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        widget.title,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.tealDark,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 180),
              alignment: Alignment.topCenter,
              child: _open
                  ? Column(
                      children: [const Divider(height: 1), ...widget.children],
                    )
                  : const SizedBox(width: double.infinity),
            ),
          ],
        ),
      ),
    );
  }
}
