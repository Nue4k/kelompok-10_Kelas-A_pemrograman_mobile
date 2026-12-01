import 'package:creaflow/app.dart';
import 'package:creaflow/data/models/models.dart';
import 'package:creaflow/features/home/home_page.dart';
import 'package:creaflow/features/notifications/notifications_page.dart';
import 'package:creaflow/features/tasks/task_overview_page.dart';
import 'package:creaflow/features/tasks/widgets/task_timeline_tile.dart';
import 'package:creaflow/features/tasks/widgets/week_strip.dart';
import 'package:creaflow/features/workspace/new_workspace_page.dart';
import 'package:creaflow/features/workspace/widgets/workspace_card.dart';
import 'package:creaflow/features/workspace/workspace_list_page.dart';
import 'package:creaflow/shared/widgets/activity_tile.dart';
import 'package:creaflow/shared/widgets/pill_chip.dart';
import 'package:creaflow/providers/project_provider.dart';
import 'package:creaflow/providers/session_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';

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
    expect(find.byType(WorkspaceListPage), findsOneWidget);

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

  group('Workspace', () {
    Future<void> openWorkspaceTab(WidgetTester tester) async {
      await tester.pumpWidget(const CreaFlowApp(useGoogleFonts: false));
      await tester.pumpAndSettle();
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
      await tester.pumpWidget(const CreaFlowApp(useGoogleFonts: false));
      await tester.pumpAndSettle();
      tester
          .element(find.byType(HomePage))
          .read<SessionProvider>()
          .switchRole();
      await tester.tap(find.byTooltip('Workspace'));
      await tester.pumpAndSettle();

      expect(find.byTooltip('Tambah workspace'), findsNothing);
    });
  });

  group('Tugas Overview', () {
    Future<void> openRiceProject(
      WidgetTester tester, {
      bool asMember = false,
    }) async {
      await tester.pumpWidget(const CreaFlowApp(useGoogleFonts: false));
      await tester.pumpAndSettle();
      if (asMember) {
        tester
            .element(find.byType(HomePage))
            .read<SessionProvider>()
            .switchRole();
      }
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

    test('progres mengikuti 4 tahap: 25 → 50 → 75 → 100%', () {
      final p = ProjectProvider();
      final task = p.addTask(
        workspaceId: 'ws-rice',
        title: 'Poster Natal',
        deadline: DateTime.now().add(const Duration(days: 7)),
        creatorId: 'u-pm',
      );
      double progress() => p.taskById(task.id)!.progress;

      // PM membuat tugas → Brief 25%
      expect(p.taskById(task.id)!.stage, TaskStage.brief);
      expect(progress(), 0.25);

      // Tim kirim preview pertama → Design 50%
      final s1 = p.addSubmission(
        taskId: task.id,
        authorId: 'u-zilfany',
        title: 'Preview 01',
        link: 'https://example.com/1',
      );
      expect(progress(), 0.5);

      // PM memberi review (revisi) → Review 75%
      p.reviewSubmission(
        submissionId: s1.id,
        reviewerId: 'u-pm',
        status: ReviewStatus.revision,
        message: 'Perbesar judul',
      );
      expect(progress(), 0.75);

      // Preview kedua tidak menurunkan tahap → tetap 75%
      final s2 = p.addSubmission(
        taskId: task.id,
        authorId: 'u-zilfany',
        title: 'Preview 02',
        link: 'https://example.com/2',
      );
      expect(progress(), 0.75);

      // PM ACC → Selesai 100%
      p.reviewSubmission(
        submissionId: s2.id,
        reviewerId: 'u-pm',
        status: ReviewStatus.approved,
      );
      expect(p.taskById(task.id)!.stage, TaskStage.done);
      expect(progress(), 1);
    });
  });

  testWidgets('kartu tugas menampilkan persentase dan chip tahap', (
    tester,
  ) async {
    await tester.pumpWidget(const CreaFlowApp(useGoogleFonts: false));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Workspace'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rice Project'));
    await tester.pumpAndSettle();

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
}
