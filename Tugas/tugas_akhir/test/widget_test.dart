import 'package:creaflow/app.dart';
import 'package:creaflow/data/models/models.dart';
import 'package:creaflow/features/home/home_page.dart';
import 'package:creaflow/features/notifications/notifications_page.dart';
import 'package:creaflow/features/task_detail/task_detail_page.dart';
import 'package:creaflow/features/task_detail/widgets/progress_cards.dart';
import 'package:creaflow/features/task_detail/widgets/send_progress_form.dart';
import 'package:creaflow/features/task_detail/widgets/submission_card.dart';
import 'package:creaflow/features/tasks/new_task_page.dart';
import 'package:creaflow/features/tasks/task_overview_page.dart';
import 'package:creaflow/features/tasks/widgets/task_timeline_tile.dart';
import 'package:creaflow/features/tasks/widgets/week_strip.dart';
import 'package:creaflow/features/workspace/new_workspace_page.dart';
import 'package:creaflow/features/workspace/widgets/workspace_card.dart';
import 'package:creaflow/features/workspace/workspace_list_page.dart';
import 'package:creaflow/shared/widgets/activity_tile.dart';
import 'package:creaflow/shared/widgets/linkified_text.dart';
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

  group('Tambah Tugas', () {
    Future<void> openNewTask(WidgetTester tester) async {
      await tester.pumpWidget(const CreaFlowApp(useGoogleFonts: false));
      await tester.pumpAndSettle();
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
      await tester.tap(find.text('Tim'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text("Zilfany Nur A'Athifa"));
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
  });

  group('Detail Tugas', () {
    Future<void> tapVisible(WidgetTester tester, Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Future<void> openPamfletAsPm(WidgetTester tester) async {
      await tester.pumpWidget(const CreaFlowApp(useGoogleFonts: false));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Workspace'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rice Project'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pamflet Idul Fitri'));
      await tester.pumpAndSettle();
    }

    testWidgets('dibuka dari overview, riwayat terbaru di atas', (
      tester,
    ) async {
      await openPamfletAsPm(tester);
      expect(find.byType(TaskDetailPage), findsOneWidget);
      expect(find.byTooltip('Workspace'), findsNothing); // layar penuh
      // Judul di header + judul besar, nama workspace sebagai subjudul.
      expect(find.text('Pamflet Idul Fitri'), findsNWidgets(2));
      expect(find.text('Rice Project'), findsOneWidget);
      expect(find.text('Review'), findsOneWidget);
      expect(find.text('75%'), findsOneWidget);

      // Preview 02 (menunggu) → tinjauan Revisi → Preview 01 (ditinjau)
      final cards = tester
          .widgetList(
            find.byWidgetPredicate(
              (w) => w is SubmissionCard || w is ReviewCard,
            ),
          )
          .map((w) => w is SubmissionCard ? w.submission.title : 'review')
          .toList();
      expect(cards, ['Preview 02 - TCL', 'review', 'Preview 01 - TCL']);
      expect(find.text('Tinjau'), findsOneWidget);
      expect(find.text('Telah Ditinjau'), findsOneWidget);
      expect(find.byType(SendProgressForm), findsNothing); // PM tidak kirim
    });

    testWidgets('PM ACC preview → tugas Selesai 100%', (tester) async {
      await openPamfletAsPm(tester);
      await tapVisible(tester, find.text('Tinjau'));

      await tapVisible(
        tester,
        find.byType(DropdownButtonFormField<ReviewStatus>),
      );
      await tester.tap(find.text('Disetujui (ACC)').last);
      await tester.pumpAndSettle();
      await tapVisible(tester, find.byTooltip('Kirim tinjauan'));

      expect(find.textContaining('disetujui dan ditandai selesai'), findsOne);
      expect(find.text('Telah Ditinjau'), findsNWidgets(2));
      await tester.drag(find.byType(CustomScrollView), const Offset(0, 2000));
      await tester.pumpAndSettle();
      expect(find.text('Selesai'), findsOneWidget);
      expect(find.text('100%'), findsOneWidget);
      expect(find.text('Tugas telah disetujui dan selesai.'), findsOneWidget);
      expect(find.byTooltip('Opsi tugas'), findsNothing);
    });

    testWidgets('revisi wajib menyertakan pesan', (tester) async {
      await openPamfletAsPm(tester);
      await tapVisible(tester, find.text('Tinjau'));
      await tapVisible(
        tester,
        find.byType(DropdownButtonFormField<ReviewStatus>),
      );
      await tester.tap(find.text('Revisi').last);
      await tester.pumpAndSettle();
      await tapVisible(tester, find.byTooltip('Kirim tinjauan'));

      expect(find.text('Tuliskan catatan revisi'), findsOneWidget);
    });

    testWidgets('anggota mengirim progres dari Beranda', (tester) async {
      await tester.pumpWidget(const CreaFlowApp(useGoogleFonts: false));
      await tester.pumpAndSettle();
      tester
          .element(find.byType(HomePage))
          .read<SessionProvider>()
          .switchRole();
      await tester.pumpAndSettle();

      // Kartu pertama Tugas Terdekat = Logo Paskib (tahap Design 50%).
      await tester.tap(find.text('Logo Paskib'));
      await tester.pumpAndSettle();
      expect(find.byType(TaskDetailPage), findsOneWidget);
      expect(find.byType(SendProgressForm), findsNothing);
      // Tautan di deskripsi tampil sebagai teks yang bisa diketuk.
      expect(find.byType(LinkifiedText), findsOneWidget);

      // Deskripsi panjang: gulir ke bagian Progress.
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -800));
      await tester.pumpAndSettle();
      expect(find.text('Menunggu Tinjauan'), findsOneWidget);

      await tapVisible(tester, find.text('Kirim Pembaruan'));
      expect(find.byType(SendProgressForm), findsOneWidget);
      expect(find.text('Tinjau'), findsNothing);

      final fields = find.descendant(
        of: find.byType(SendProgressForm),
        matching: find.byType(TextField),
      );
      await tester.enterText(fields.at(0), 'Logo Final');
      await tester.enterText(fields.at(1), 'docs.google.com/abc');
      await tapVisible(tester, find.text('Kirim'));
      expect(find.textContaining('harus diawali http'), findsOneWidget);

      await tester.enterText(fields.at(1), 'https://docs.google.com/abc');
      await tapVisible(tester, find.text('Kirim'));
      expect(find.textContaining('Progres terkirim'), findsOneWidget);
      expect(find.byType(SendProgressForm), findsNothing); // sheet tertutup
      expect(find.text('Logo Final'), findsOneWidget);
      expect(find.text('Menunggu Tinjauan'), findsNWidgets(2));
    });

    testWidgets('notifikasi membuka detail tugas terkait', (tester) async {
      await tester.pumpWidget(const CreaFlowApp(useGoogleFonts: false));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Notifikasi'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(ActivityTile).first);
      await tester.pumpAndSettle();

      expect(find.byType(TaskDetailPage), findsOneWidget);
      expect(find.text('Pamflet Idul Fitri'), findsNWidgets(2));
    });

    testWidgets('PM membatalkan tugas lewat menu', (tester) async {
      await openPamfletAsPm(tester);
      await tester.tap(find.byTooltip('Opsi tugas'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Batalkan tugas'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Batalkan tugas').last);
      await tester.pumpAndSettle();

      expect(find.text('Tugas ini dibatalkan.'), findsOneWidget);
      expect(find.text('Tinjau'), findsNothing);
    });
  });
}
