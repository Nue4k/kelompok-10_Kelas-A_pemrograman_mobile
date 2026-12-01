import 'package:creaflow/features/tasks/new_task_page.dart';
import 'package:creaflow/features/tasks/widgets/task_timeline_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../../helpers/fake_backend.dart';

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  group('Tambah Tugas', () {
    Future<void> openNewTask(WidgetTester tester) async {
      await pumpCreaFlowApp(tester);
      await tester.tap(find.byTooltip('Workspace'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rice Project'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Tambah tugas'));
      await tester.pumpAndSettle();
    }

    Future<void> tapUnggah(WidgetTester tester) async {
      await tester.scrollUntilVisible(
        find.text('Unggah'),
        200,
        scrollable: find
            .descendant(
              of: find.byType(NewTaskPage),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Unggah'));
      await tester.pumpAndSettle();
    }

    testWidgets('layar penuh dan validasi isian wajib', (tester) async {
      await openNewTask(tester);
      expect(find.byType(NewTaskPage), findsOneWidget);
      expect(find.byTooltip('Workspace'), findsNothing); // tanpa bottom nav

      await tapUnggah(tester);
      expect(find.byType(NewTaskPage), findsOneWidget);
      expect(find.text('Nama tugas wajib diisi'), findsOneWidget);
      expect(find.text('Pilih tanggal'), findsOneWidget);
      expect(find.text('Pilih jam'), findsOneWidget);
      expect(find.text('Pilih minimal satu penanggung jawab'), findsOneWidget);
    });

    testWidgets('PM membuat tugas, muncul di overview sebagai Brief 25%', (
      tester,
    ) async {
      await openNewTask(tester);
      final fields = find.descendant(
        of: find.byType(NewTaskPage),
        matching: find.byType(TextField),
      );
      await tester.enterText(fields.at(0), 'Poster Natal');

      // Tanggal: besok (pindah bulan jika besok sudah bulan berikutnya).
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      await tester.tap(fields.at(3));
      await tester.pumpAndSettle();
      if (tomorrow.month != DateTime.now().month) {
        await tester.tap(find.byIcon(Icons.chevron_right));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('${tomorrow.day}'));
      final ok = MaterialLocalizations.of(
        tester.element(find.byType(DatePickerDialog)),
      ).okButtonLabel;
      await tester.tap(find.text(ok));
      await tester.pumpAndSettle();

      // Jam: bawaan 17.00.
      await tester.tap(fields.at(4));
      await tester.pumpAndSettle();
      await tester.tap(find.text(ok));
      await tester.pumpAndSettle();
      expect(find.text('17.00 WITA'), findsOneWidget);

      // Penanggung jawab.
      await tester.ensureVisible(find.text('Tim'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tim'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text("Zilfany Nur A'Athifa"));
      await tester.pumpAndSettle();
      await tester.tap(find.text("Zilfany Nur A'Athifa"));
      await tester.pumpAndSettle();

      await tapUnggah(tester);

      expect(find.byType(NewTaskPage), findsNothing);
      expect(find.textContaining('berhasil dibuat'), findsOneWidget);
      final card = find.widgetWithText(TaskTimelineTile, 'Poster Natal');
      expect(card, findsOneWidget);
      expect(
        find.descendant(of: card, matching: find.text('25%')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: card, matching: find.text('Brief')),
        findsOneWidget,
      );
    });

    testWidgets('keluar saat form terisi meminta konfirmasi', (tester) async {
      await openNewTask(tester);
      await tester.enterText(
        find
            .descendant(
              of: find.byType(NewTaskPage),
              matching: find.byType(TextField),
            )
            .first,
        'Draft tugas',
      );
      await tester.pump();
      await tester.tap(find.byTooltip('Kembali'));
      await tester.pumpAndSettle();
      expect(find.text('Buang perubahan?'), findsOneWidget);

      await tester.tap(find.text('Lanjut mengisi'));
      await tester.pumpAndSettle();
      expect(find.byType(NewTaskPage), findsOneWidget);
    });

    testWidgets('PM menyimpan tugas sebagai draf tanpa penanggung jawab', (
      tester,
    ) async {
      await openNewTask(tester);

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Draf Kampanye');

      final tomorrow = DateTime.now().add(const Duration(days: 1));
      await tester.tap(fields.at(3));
      await tester.pumpAndSettle();
      if (tomorrow.month != DateTime.now().month) {
        await tester.tap(find.byTooltip('Next month'));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('${tomorrow.day}'));
      final ok = MaterialLocalizations.of(
        tester.element(find.byType(DatePickerDialog)),
      ).okButtonLabel;
      await tester.tap(find.text(ok));
      await tester.pumpAndSettle();

      await tester.tap(fields.at(4));
      await tester.pumpAndSettle();
      await tester.tap(find.text(ok));
      await tester.pumpAndSettle();

      final draftButton = find.widgetWithText(OutlinedButton, 'Simpan Draf');
      await tester.scrollUntilVisible(
        draftButton,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(draftButton);
      await tester.pumpAndSettle();

      expect(find.byType(NewTaskPage), findsNothing);
      expect(find.textContaining('disimpan sebagai draf'), findsOneWidget);
    });
  });
}
