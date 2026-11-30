import 'package:creaflow/app.dart';
import 'package:creaflow/data/models/models.dart';
import 'package:creaflow/features/home/home_page.dart';
import 'package:creaflow/features/notifications/notifications_page.dart';
import 'package:creaflow/shared/widgets/activity_tile.dart';
import 'package:creaflow/providers/project_provider.dart';
import 'package:creaflow/providers/session_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

/// Mencari kartu statistik Beranda berdasarkan label semantics-nya.
Finder statCard(String label) => find.byWidgetPredicate(
  (w) => w is Semantics && w.properties.label == label,
);

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  testWidgets('Bottom navigation berpindah antar tab', (tester) async {
    await tester.pumpWidget(const CreaFlowApp(useGoogleFonts: false));
    await tester.pumpAndSettle();

    expect(find.byType(HomePage), findsOneWidget);

    await tester.tap(find.byTooltip('Workspace'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Halaman Workspace'), findsOneWidget);

    await tester.tap(find.byTooltip('Tim'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Halaman Tim'), findsOneWidget);
  });

  group('Beranda', () {
    testWidgets('menampilkan agensi, statistik, dan aktivitas', (tester) async {
      await tester.pumpWidget(const CreaFlowApp(useGoogleFonts: false));
      await tester.pumpAndSettle();

      expect(find.text('Rice Project'), findsOneWidget);
      expect(find.text('Tugas Terdekat'), findsOneWidget);
      expect(find.text('Aktivitas Terbaru'), findsOneWidget);

      // PM melihat semua tugas dummy.
      expect(statCard('Tugas Dikerjakan: 3'), findsOneWidget);
      expect(statCard('Draf: 1'), findsOneWidget);
      expect(statCard('Selesai: 1'), findsOneWidget);
      expect(statCard('Batal: 1'), findsOneWidget);

      // Tugas terdekat = Logo Paskib (tenggat besok).
      expect(find.text('Logo Paskib'), findsOneWidget);
    });

    testWidgets('anggota hanya melihat tugas miliknya', (tester) async {
      await tester.pumpWidget(const CreaFlowApp(useGoogleFonts: false));
      await tester.pumpAndSettle();

      tester
          .element(find.byType(HomePage))
          .read<SessionProvider>()
          .switchRole();
      await tester.pumpAndSettle();

      // Zilfany: Pamflet (dikerjakan), Logo Paskib (review), Feeds (draf).
      expect(statCard('Tugas Dikerjakan: 2'), findsOneWidget);
      expect(statCard('Draf: 1'), findsOneWidget);
      expect(statCard('Selesai: 0'), findsOneWidget);
      expect(statCard('Batal: 0'), findsOneWidget);
    });

    testWidgets('sheet agensi menampilkan kode bergabung', (tester) async {
      await tester.pumpWidget(const CreaFlowApp(useGoogleFonts: false));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Rice Project'));
      await tester.pumpAndSettle();

      expect(find.text('RICE-7K2Q'), findsOneWidget);
    });
  });

  group('Notifikasi', () {
    Badge bellBadge(WidgetTester tester) => tester.widget<Badge>(
      find.descendant(
        of: find.byTooltip('Notifikasi'),
        matching: find.byType(Badge),
      ),
    );

    testWidgets('dibuka dari lonceng, tandai semua dibaca, lalu kembali', (
      tester,
    ) async {
      await tester.pumpWidget(const CreaFlowApp(useGoogleFonts: false));
      await tester.pumpAndSettle();
      expect(bellBadge(tester).isLabelVisible, isTrue);

      await tester.tap(find.byTooltip('Notifikasi'));
      await tester.pumpAndSettle();
      expect(find.byType(NotificationsPage), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(NotificationsPage),
          matching: find.byType(ActivityTile),
        ),
        findsNWidgets(5),
      );
      // Bottom nav tetap tampil.
      expect(find.byTooltip('Workspace'), findsOneWidget);

      await tester.tap(find.byTooltip('Tandai semua dibaca'));
      await tester.pumpAndSettle();
      final element = tester.element(find.byType(NotificationsPage));
      expect(element.read<ProjectProvider>().unreadActivityCount, 0);

      await tester.tap(find.byTooltip('Kembali'));
      await tester.pumpAndSettle();
      expect(find.byType(NotificationsPage), findsNothing);
      expect(bellBadge(tester).isLabelVisible, isFalse);
    });
  });

  group('ProjectProvider', () {
    test('kirim progres mengubah status tugas menjadi Review', () {
      final p = ProjectProvider();
      final task = p.tasks.firstWhere((t) => t.status == TaskStatus.inProgress);

      p.addSubmission(
        taskId: task.id,
        authorId: 'u-zilfany',
        title: 'Preview 03',
        link: 'https://example.com',
      );

      expect(p.taskById(task.id)!.status, TaskStatus.review);
      expect(p.activities.first.type, ActivityType.submissionSent);
    });

    test(
      'revisi mengembalikan tugas ke Dikerjakan, disetujui jadi Selesai',
      () {
        final p = ProjectProvider();
        final s = p.addSubmission(
          taskId: 't-pamflet',
          authorId: 'u-zilfany',
          title: 'Preview 03',
          link: 'https://example.com',
        );

        p.reviewSubmission(
          submissionId: s.id,
          reviewerId: 'u-pm',
          status: ReviewStatus.revision,
          message: 'Perbaiki warna',
        );
        expect(p.taskById('t-pamflet')!.status, TaskStatus.inProgress);

        p.reviewSubmission(
          submissionId: s.id,
          reviewerId: 'u-pm',
          status: ReviewStatus.approved,
        );
        final task = p.taskById('t-pamflet')!;
        expect(task.status, TaskStatus.done);
        expect(task.progress, 1);
      },
    );
  });
}
