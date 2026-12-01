import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../core/theme/app_colors.dart';

/// Bottom sheet kalender bulanan. Mengembalikan tanggal yang dipilih.
/// [eventCount] dipakai untuk menampilkan titik pada hari yang punya tenggat.
Future<DateTime?> showCalendarSheet(
  BuildContext context, {
  required DateTime initial,
  required int Function(DateTime day) eventCount,
}) {
  return showModalBottomSheet<DateTime>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    builder: (_) => _CalendarSheet(initial: initial, eventCount: eventCount),
  );
}

class _CalendarSheet extends StatefulWidget {
  const _CalendarSheet({required this.initial, required this.eventCount});

  final DateTime initial;
  final int Function(DateTime day) eventCount;

  @override
  State<_CalendarSheet> createState() => _CalendarSheetState();
}

class _CalendarSheetState extends State<_CalendarSheet> {
  late DateTime _focused = widget.initial;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TableCalendar<int>(
              locale: 'id_ID',
              firstDay: DateTime(now.year - 2),
              lastDay: DateTime(now.year + 3, 12, 31),
              focusedDay: _focused,
              startingDayOfWeek: StartingDayOfWeek.monday,
              availableCalendarFormats: const {CalendarFormat.month: 'Bulan'},
              selectedDayPredicate: (d) => isSameDay(d, widget.initial),
              eventLoader: (d) =>
                  List.filled(widget.eventCount(d).clamp(0, 3), 0),
              onPageChanged: (f) => _focused = f,
              onDaySelected: (selected, _) =>
                  Navigator.of(context).pop(selected),
              headerStyle: const HeaderStyle(
                formatButtonVisible: false,
                titleCentered: true,
                titleTextStyle: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              calendarStyle: CalendarStyle(
                todayDecoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                todayTextStyle: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
                selectedDecoration: const BoxDecoration(
                  color: AppColors.textPrimary,
                  shape: BoxShape.circle,
                ),
                markerDecoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                markerSize: 5,
                markersMaxCount: 3,
              ),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              icon: const Icon(Icons.today_rounded),
              label: const Text('Hari ini'),
              onPressed: () => Navigator.of(context).pop(DateTime.now()),
            ),
          ],
        ),
      ),
    );
  }
}
