import 'package:creaflow/shared/widgets/role_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../../helpers/fake_backend.dart';

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  group('Beranda', () {
    testWidgets('menampilkan agensi, statistik, role badge, dan aktivitas', (
      tester,
    ) async {
      await pumpCreaFlowApp(tester);

      expect(find.text('Rice Project'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(RoleBadge),
          matching: find.text('Project Manager'),
        ),
        findsOneWidget,
      );
      expect(find.text('Menunggu Tinjauan'), findsOneWidget);
      expect(find.text('Tugas Terdekat'), findsOneWidget);

      // PM melihat semua tugas dummy.
      expect(statCard('Tugas Dikerjakan: 3'), findsOneWidget);
      expect(statCard('Draf: 1'), findsOneWidget);
      expect(statCard('Selesai: 1'), findsOneWidget);
      expect(statCard('Batal: 1'), findsOneWidget);

      // Logo Paskib tampil di antrean Menunggu Tinjauan & Tugas Terdekat.
      expect(find.text('Logo Paskib'), findsWidgets);

      await tester.scrollUntilVisible(
        find.text('Aktivitas Terbaru'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Aktivitas Terbaru'), findsOneWidget);
    });

    testWidgets('anggota hanya melihat tugas miliknya', (tester) async {
      await pumpCreaFlowApp(tester, asPm: false);

      expect(
        find.descendant(
          of: find.byType(RoleBadge),
          matching: find.text('Anggota Tim'),
        ),
        findsOneWidget,
      );
      expect(find.text('Tugas Saya'), findsOneWidget);
      expect(find.text('Menunggu Tinjauan'), findsNothing);

      // Zilfany: Pamflet (dikerjakan), Logo Paskib (review); Draf & Batal disembunyikan.
      expect(statCard('Tugas Dikerjakan: 2'), findsOneWidget);
      expect(statCard('Selesai: 0'), findsOneWidget);
      expect(find.text('Draf'), findsNothing);
      expect(find.text('Batal'), findsNothing);
    });

    testWidgets('sheet agensi menampilkan kode bergabung untuk PM', (
      tester,
    ) async {
      await pumpCreaFlowApp(tester);

      await tester.tap(find.text('Rice Project'));
      await tester.pumpAndSettle();

      expect(find.text('RICE-7K2Q'), findsOneWidget);
    });

    testWidgets(
      'sheet agensi tidak menampilkan kode bergabung untuk anggota',
      (tester) async {
        await pumpCreaFlowApp(tester, asPm: false);

        await tester.tap(find.text('Rice Project'));
        await tester.pumpAndSettle();

        expect(find.text('Kode Bergabung Agensi'), findsNothing);
        expect(find.text('RICE-7K2Q'), findsNothing);
      },
    );
  });
}
