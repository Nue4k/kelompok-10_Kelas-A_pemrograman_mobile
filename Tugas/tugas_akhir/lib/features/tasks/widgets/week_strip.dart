import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';

/// Strip 7 hari (Senin–Minggu) dari minggu tanggal terpilih.
/// Geser kiri/kanan untuk pindah minggu. Titik kecil = ada tenggat tugas.
class WeekStrip extends StatelessWidget {
  const WeekStrip({
    super.key,
    required this.selected,
    required this.onSelected,
    required this.hasTasks,
  });

  final DateTime selected;
  final ValueChanged<DateTime> onSelected;
  final bool Function(DateTime day) hasTasks;

  DateTime get _monday =>
      selected.dateOnly.subtract(Duration(days: selected.weekday - 1));

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    return GestureDetector(
      onHorizontalDragEnd: (details) {
        final v = details.primaryVelocity ?? 0;
        if (v.abs() < 200) return;
        onSelected(selected.add(Duration(days: v < 0 ? 7 : -7)));
      },
      child: Row(
        children: [
          for (var i = 0; i < 7; i++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2.5),
                child: _DayPill(
                  day: _monday.add(Duration(days: i)),
                  isSelected: _monday
                      .add(Duration(days: i))
                      .isSameDay(selected),
                  isToday: _monday.add(Duration(days: i)).isSameDay(today),
                  hasTasks: hasTasks(_monday.add(Duration(days: i))),
                  onTap: () => onSelected(_monday.add(Duration(days: i))),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DayPill extends StatelessWidget {
  const _DayPill({
    required this.day,
    required this.isSelected,
    required this.isToday,
    required this.hasTasks,
    required this.onTap,
  });

  final DateTime day;
  final bool isSelected;
  final bool isToday;
  final bool hasTasks;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      label:
          '${AppFormatters.dayLong(day)} ${AppFormatters.date(day)}'
          '${hasTasks ? ', ada tugas' : ''}',
      excludeSemantics: true,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        elevation: 1.5,
        shadowColor: Colors.black12,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(0, 10, 0, 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  AppFormatters.dayShort(day),
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: isToday ? AppColors.primary : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isSelected
                        ? AppColors.textPrimary
                        : const Color(0xFFEFF3F8),
                  ),
                  child: Text(
                    '${day.day}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  width: 4,
                  height: 4,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: hasTasks ? AppColors.primary : Colors.transparent,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
