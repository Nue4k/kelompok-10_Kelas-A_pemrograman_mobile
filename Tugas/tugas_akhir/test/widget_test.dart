import 'package:creaflow/app.dart';
import 'package:creaflow/data/models/models.dart';
import 'package:creaflow/providers/project_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  testWidgets('Bottom navigation berpindah antar tab', (tester) async {
    await tester.pumpWidget(const CreaFlowApp(useGoogleFonts: false));
    await tester.pumpAndSettle();

    expect(find.text('Beranda'), findsOneWidget);

    await tester.tap(find.byTooltip('Workspace'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Halaman Workspace'), findsOneWidget);

    await tester.tap(find.byTooltip('Tim'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Halaman Tim'), findsOneWidget);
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
