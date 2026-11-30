import 'package:flutter/material.dart';

/// Label kecil berbentuk pil. Dipakai untuk prioritas, status, kategori,
/// filter, dan nama penanggung jawab (dengan tombol hapus).
class PillChip extends StatelessWidget {
  const PillChip({
    super.key,
    required this.label,
    required this.color,
    this.background,
    this.outlined = false,
    this.onTap,
    this.onDeleted,
    this.fontSize = 10,
  });

  final String label;
  final Color color;
  final Color? background;

  /// true = garis tepi berwarna, latar transparan/[background].
  final bool outlined;
  final VoidCallback? onTap;
  final VoidCallback? onDeleted;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: EdgeInsets.symmetric(
        horizontal: 10,
        vertical: fontSize >= 12 ? 5 : 3,
      ),
      decoration: BoxDecoration(
        color:
            background ??
            (outlined ? Colors.transparent : color.withValues(alpha: 0.12)),
        borderRadius: BorderRadius.circular(999),
        border: outlined ? Border.all(color: color, width: 1) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (onDeleted != null) ...[
            GestureDetector(
              onTap: onDeleted,
              child: Icon(
                Icons.close_rounded,
                size: fontSize + 3,
                color: color,
              ),
            ),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: fontSize,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return content;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: content,
    );
  }
}
