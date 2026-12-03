import 'package:creaflow/features/tasks/task_overview_page.dart';
import 'package:creaflow/features/tasks/widgets/task_timeline_tile.dart';
import 'package:creaflow/features/tasks/widgets/week_strip.dart';
import 'package:creaflow/shared/widgets/pill_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../helpers/fake_backend.dart';

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  group('Tugas Overview', () {
    Future<void> openRiceProject(
      WidgetTester tester, {
      bool asMember = false,
    }) async {
      await pumpCreaFlowApp(tester, asPm: !asMember);
      await tester.tap(find.byTooltip('Workspace'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rice Project'));
      await tester.pumpAndSettle();
    }

    Finder searchField() => find.descendant(
      of: find.byType(TaskOverviewPage),
      matching: find.byType(TextField),
    );

    testWidgets('dibuka dari workspace, langsung ke tenggat terdekat', (
      tester,
    ) async {
      await openRiceProject(tester);

      expect(find.byType(TaskOverviewPage), findsOneWidget);
      expect(find.text('Rice Project Workspace'), findsOneWidget);
      expect(find.byType(WeekStrip), findsOneWidget);
      expect(find.byType(TaskTimelineTile), findsOneWidget);
      expect(find.text('Pamflet Idul Fitri'), findsOneWidget);
    });

    testWidgets('pencarian lintas tanggal + filter status', (tester) async {
      await openRiceProject(tester);

      await tester.enterText(searchField(), 'video');
      await tester.pumpAndSettle();
      expect(find.byType(WeekStrip), findsNothing);
      expect(find.text('Video Reels Teaser'), findsOneWidget);

      await tester.tap(find.widgetWithText(PillChip, 'Batal'));
      await tester.pumpAndSettle();
      expect(find.text('Video Reels Teaser'), findsOneWidget);

      await tester.tap(find.widgetWithText(PillChip, 'Selesai'));
      await tester.pumpAndSettle();
      expect(find.byType(TaskTimelineTile), findsNothing);
      expect(find.textContaining('Tidak ada tugas yang cocok'), findsOneWidget);
    });

    testWidgets('tombol Kalender membuka kalender bulanan', (tester) async {
      await openRiceProject(tester);
      await tester.tap(find.text('Kalender'));
      await tester.pumpAndSettle();
      expect(find.byType(TableCalendar<int>), findsOneWidget);

      await tester.tap(find.text('Hari ini'));
      await tester.pumpAndSettle();
      expect(find.byType(TableCalendar<int>), findsNothing);
    });

    testWidgets('anggota hanya melihat tugas yang melibatkannya', (
      tester,
    ) async {
      await openRiceProject(tester, asMember: true);
      expect(find.text('Pamflet Idul Fitri'), findsOneWidget);
      expect(find.byTooltip('Tambah tugas'), findsNothing);

      // Video Reels milik Rafi, tidak terlihat oleh Zilfany.
      await tester.enterText(searchField(), 'video');
      await tester.pumpAndSettle();
      expect(find.byType(TaskTimelineTile), findsNothing);
    });

    testWidgets('kartu tugas menampilkan persentase dan chip tahap', (
      tester,
    ) async {
      await openRiceProject(tester);

      // Pamflet Idul Fitri sudah direview PM → 75% / Review.
      final card = find.byType(TaskTimelineTile);
      expect(
        find.descendant(of: card, matching: find.text('75%')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: card, matching: find.text('Review')),
        findsOneWidget,
      );

      // Filter "Design" menyembunyikan Pamflet (tahap Review).
      await tester.tap(find.widgetWithText(PillChip, 'Design'));
      await tester.pumpAndSettle();
      expect(find.byType(TaskTimelineTile), findsNothing);
    });
  });
}
