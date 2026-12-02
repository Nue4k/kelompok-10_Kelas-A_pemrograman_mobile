import 'package:creaflow/core/theme/app_colors.dart';
import 'package:creaflow/data/dummy/dummy_data.dart';
import 'package:creaflow/data/firestore_paths.dart';
import 'package:creaflow/data/models/models.dart';
import 'package:creaflow/providers/project_provider.dart';
import 'package:creaflow/providers/session_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_backend.dart';

Future<({FakeBackend backend, SessionProvider session, ProjectProvider project})>
_createBoundProject({
  String userId = DummyData.pmId,
  void Function(Activity activity)? onNewActivity,
}) async {
  final backend = await FakeBackend.seeded(userId: userId);
  final session = SessionProvider(
    auth: backend.auth,
    firestore: backend.firestore,
  );
  for (
    var i = 0;
    i < 200 &&
        (!session.isSignedIn ||
            session.members.length < DummyData.users.length);
    i++
  ) {
    await Future<void>.delayed(Duration.zero);
  }
  final project = ProjectProvider(
    firestore: backend.firestore,
    onNewActivity: onNewActivity,
  )..bind(session);
  for (var i = 0; i < 200 && project.isLoading; i++) {
    await Future<void>.delayed(Duration.zero);
  }
  return (backend: backend, session: session, project: project);
}

void main() {
  group('ProjectProvider', () {
    test('kirim progres mengubah status tugas menjadi Review', () async {
      final bound = await _createBoundProject();
      addTearDown(() {
        bound.project.dispose();
        bound.session.dispose();
      });
      final p = bound.project;
      final task = p.tasks.firstWhere((t) => t.status == TaskStatus.inProgress);

      await p.addSubmission(
        taskId: task.id,
        authorId: DummyData.zilfanyId,
        title: 'Preview 03',
        link: 'https://example.com',
      );
      await Future<void>.delayed(Duration.zero);

      expect(p.taskById(task.id)!.status, TaskStatus.review);
      expect(p.activities.first.type, ActivityType.submissionSent);
    });

    test(
      'revisi mengembalikan tugas ke Dikerjakan, disetujui jadi Selesai',
      () async {
        final bound = await _createBoundProject();
        addTearDown(() {
          bound.project.dispose();
          bound.session.dispose();
        });
        final p = bound.project;

        final s = await p.addSubmission(
          taskId: 't-pamflet',
          authorId: DummyData.zilfanyId,
          title: 'Preview 03',
          link: 'https://example.com',
        );
        await Future<void>.delayed(Duration.zero);

        await p.reviewSubmission(
          submissionId: s.id,
          reviewerId: DummyData.pmId,
          status: ReviewStatus.revision,
          message: 'Perbaiki warna',
        );
        await Future<void>.delayed(Duration.zero);
        expect(p.taskById('t-pamflet')!.status, TaskStatus.inProgress);

        await p.reviewSubmission(
          submissionId: s.id,
          reviewerId: DummyData.pmId,
          status: ReviewStatus.approved,
        );
        await Future<void>.delayed(Duration.zero);
        final task = p.taskById('t-pamflet')!;
        expect(task.status, TaskStatus.done);
        expect(task.progress, 1);
      },
    );

    test('progres mengikuti 4 tahap: 25 → 50 → 75 → 100%', () async {
      final bound = await _createBoundProject();
      addTearDown(() {
        bound.project.dispose();
        bound.session.dispose();
      });
      final p = bound.project;

      final task = await p.addTask(
        workspaceId: 'ws-rice',
        title: 'Poster Natal',
        deadline: DateTime.now().add(const Duration(days: 7)),
        creatorId: DummyData.pmId,
      );
      await Future<void>.delayed(Duration.zero);
      double progress() => p.taskById(task.id)!.progress;

      // PM membuat tugas → Brief 25%
      expect(p.taskById(task.id)!.stage, TaskStage.brief);
      expect(progress(), 0.25);

      // Tim kirim preview pertama → Design 50%
      final s1 = await p.addSubmission(
        taskId: task.id,
        authorId: DummyData.zilfanyId,
        title: 'Preview 01',
        link: 'https://example.com/1',
      );
      await Future<void>.delayed(Duration.zero);
      expect(progress(), 0.5);

      // PM memberi review (revisi) → Review 75%
      await p.reviewSubmission(
        submissionId: s1.id,
        reviewerId: DummyData.pmId,
        status: ReviewStatus.revision,
        message: 'Perbesar judul',
      );
      await Future<void>.delayed(Duration.zero);
      expect(progress(), 0.75);

      // Preview kedua tidak menurunkan tahap → tetap 75%
      final s2 = await p.addSubmission(
        taskId: task.id,
        authorId: DummyData.zilfanyId,
        title: 'Preview 02',
        link: 'https://example.com/2',
      );
      await Future<void>.delayed(Duration.zero);
      expect(progress(), 0.75);

      // PM ACC → Selesai 100%
      await p.reviewSubmission(
        submissionId: s2.id,
        reviewerId: DummyData.pmId,
        status: ReviewStatus.approved,
      );
      await Future<void>.delayed(Duration.zero);
      expect(p.taskById(task.id)!.stage, TaskStage.done);
      expect(progress(), 1);
    });

    test('addWorkspace menyimpan workspace baru, cek duplikat, dan catat aktivitas', () async {
      final bound = await _createBoundProject();
      addTearDown(() {
        bound.project.dispose();
        bound.session.dispose();
      });
      final p = bound.project;
      final initialCount = p.workspaces.length;

      final created = await p.addWorkspace(
        name: '  Kopi Senja  ',
        description: '  Kedai kopi lokal  ',
        creatorId: DummyData.pmId,
      );
      for (
        var i = 0;
        i < 200 && p.workspaceById(created.id) == null;
        i++
      ) {
        await Future<void>.delayed(Duration.zero);
      }

      expect(created.name, 'Kopi Senja');
      expect(created.description, 'Kedai kopi lokal');
      expect(
        created.accentIndex,
        initialCount % AppColors.workspaceAccents.length,
      );
      expect(p.workspaces, hasLength(initialCount + 1));
      expect(p.isWorkspaceNameTaken('  kopi senja '), isTrue);
      expect(p.isWorkspaceNameTaken('Belum Ada'), isFalse);

      final latestActivity = p.activities.first;
      expect(latestActivity.type, ActivityType.workspaceCreated);
      expect(latestActivity.subject, 'Kopi Senja');
      expect(latestActivity.workspaceId, created.id);
      expect(latestActivity.visibleTo, ['all']);
    });

    test('markAllActivitiesRead menandai seluruh aktivitas belum dibaca untuk user', () async {
      final bound = await _createBoundProject();
      addTearDown(() {
        bound.project.dispose();
        bound.session.dispose();
      });
      final p = bound.project;
      final pm = bound.session.currentUser;
      final zilfany = bound.session.userById(DummyData.zilfanyId)!;

      expect(p.unreadCountFor(pm), 2);

      await p.markAllActivitiesRead(pm.id);
      for (var i = 0; i < 200 && p.unreadCountFor(pm) > 0; i++) {
        await Future<void>.delayed(Duration.zero);
      }

      expect(p.unreadCountFor(pm), 0);
      expect(
        p.activities.where((a) => a.id == 'a-1').single.isReadBy(pm.id),
        isTrue,
      );
      expect(
        p.activities.where((a) => a.id == 'a-1').single.isReadBy(zilfany.id),
        isFalse,
      );

      // Pemanggilan ulang saat sudah terbaca semua atau userId kosong aman (no-op).
      await p.markAllActivitiesRead('');
      await p.markAllActivitiesRead(pm.id);
      expect(p.unreadCountFor(pm), 0);
    });

    test(
      'memanggil onNewActivity hanya untuk aktivitas baru dari user lain',
      () async {
        final triggered = <Activity>[];
        final bound = await _createBoundProject(onNewActivity: triggered.add);
        addTearDown(() {
          bound.project.dispose();
          bound.session.dispose();
        });
        final db = bound.backend.firestore;
        final p = bound.project;

        // Load awal tidak boleh memicu notifikasi.
        expect(triggered, isEmpty);

        // Aktivitas buatan diri sendiri tidak boleh memicu notifikasi.
        await FirestorePaths.activitiesCol(db, DummyData.agency.id)
            .doc('a-self')
            .set(
              Activity(
                id: 'a-self',
                type: ActivityType.taskCreated,
                actorId: DummyData.pmId,
                subject: 'Tugas Sendiri',
                createdAt: DateTime.now(),
              ).toMap(),
            );
        for (
          var i = 0;
          i < 200 && !p.activities.any((a) => a.id == 'a-self');
          i++
        ) {
          await Future<void>.delayed(Duration.zero);
        }
        expect(triggered, isEmpty);

        // Aktivitas baru dari anggota tim lain harus memicu notifikasi.
        await FirestorePaths.activitiesCol(db, DummyData.agency.id)
            .doc('a-new')
            .set(
              Activity(
                id: 'a-new',
                type: ActivityType.submissionSent,
                actorId: DummyData.zilfanyId,
                subject: 'Preview 99',
                taskId: 't-pamflet',
                createdAt: DateTime.now(),
              ).toMap(),
            );
        for (
          var i = 0;
          i < 200 && !p.activities.any((a) => a.id == 'a-new');
          i++
        ) {
          await Future<void>.delayed(Duration.zero);
        }

        expect(triggered, hasLength(1));
        expect(triggered.first.id, 'a-new');
      },
    );

    test('refresh memuat ulang data terbaru dari Firestore', () async {
      final bound = await _createBoundProject();
      addTearDown(() {
        bound.project.dispose();
        bound.session.dispose();
      });

      await bound.project.refresh();

      expect(bound.project.error, isNull);
      expect(bound.project.workspaces, isNotEmpty);
      expect(bound.project.tasks, isNotEmpty);
    });
  });
}
