import 'package:creaflow/features/workspace/new_workspace_page.dart';
import 'package:creaflow/features/workspace/widgets/workspace_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../../helpers/fake_backend.dart';

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  group('Workspace', () {
    Future<void> openWorkspaceTab(WidgetTester tester) async {
      await pumpCreaFlowApp(tester);
      await tester.tap(find.byTooltip('Workspace'));
      await tester.pumpAndSettle();
    }

    testWidgets('menampilkan semua workspace dan bisa dicari', (tester) async {
      await openWorkspaceTab(tester);
      expect(find.byType(WorkspaceCard), findsNWidgets(4));

      await tester.enterText(find.byType(TextField), 'sepatu');
      await tester.pumpAndSettle();
      expect(find.byType(WorkspaceCard), findsOneWidget);
      expect(find.text('4am Cays'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'tidak ada');
      await tester.pumpAndSettle();
      expect(find.byType(WorkspaceCard), findsNothing);
      expect(find.textContaining('Tidak ada workspace'), findsOneWidget);
    });

    testWidgets('PM membuat workspace baru', (tester) async {
      await openWorkspaceTab(tester);

      await tester.tap(find.byTooltip('Tambah workspace'));
      await tester.pumpAndSettle();
      expect(find.byType(NewWorkspacePage), findsOneWidget);

      final fields = find.descendant(
        of: find.byType(NewWorkspacePage),
        matching: find.byType(TextField),
      );
      await tester.enterText(fields.at(0), 'Kopi Senja');
      await tester.enterText(fields.at(1), 'Kedai kopi');
      await tester.pump();
      await tester.tap(find.text('Buat'));
      await tester.pumpAndSettle();

      expect(find.byType(NewWorkspacePage), findsNothing);
      expect(find.byType(WorkspaceCard), findsNWidgets(5));
      expect(find.text('Kopi Senja'), findsOneWidget);
      expect(find.textContaining('berhasil dibuat'), findsOneWidget);
    });

    testWidgets('nama workspace tidak boleh duplikat', (tester) async {
      await openWorkspaceTab(tester);
      await tester.tap(find.byTooltip('Tambah workspace'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find
            .descendant(
              of: find.byType(NewWorkspacePage),
              matching: find.byType(TextField),
            )
            .first,
        '  rice project ',
      );
      await tester.pump();
      await tester.tap(find.text('Buat'));
      await tester.pumpAndSettle();

      expect(find.byType(NewWorkspacePage), findsOneWidget);
      expect(find.textContaining('sudah ada'), findsOneWidget);
    });

    testWidgets('keluar saat form terisi meminta konfirmasi', (tester) async {
      await openWorkspaceTab(tester);
      await tester.tap(find.byTooltip('Tambah workspace'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find
            .descendant(
              of: find.byType(NewWorkspacePage),
              matching: find.byType(TextField),
            )
            .first,
        'Draft',
      );
      await tester.pump();
      await tester.tap(find.byTooltip('Kembali'));
      await tester.pumpAndSettle();
      expect(find.text('Buang perubahan?'), findsOneWidget);

      await tester.tap(find.text('Buang'));
      await tester.pumpAndSettle();
      expect(find.byType(NewWorkspacePage), findsNothing);
      expect(find.byType(WorkspaceCard), findsNWidgets(4));
    });

    testWidgets('anggota tim tidak melihat tombol tambah', (tester) async {
      await pumpCreaFlowApp(tester, asPm: false);
      await tester.tap(find.byTooltip('Workspace'));
      await tester.pumpAndSettle();

      expect(find.byTooltip('Tambah workspace'), findsNothing);
    });
  });
}
