import 'package:creaflow/app.dart';
import 'package:creaflow/data/models/models.dart';
import 'package:creaflow/features/home/home_page.dart';
import 'package:creaflow/providers/project_provider.dart';
import 'package:creaflow/providers/session_provider.dart';
import 'package:flutter/widgets.dart';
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
