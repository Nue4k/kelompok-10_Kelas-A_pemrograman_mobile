import 'package:creaflow/data/models/models.dart';
import 'package:creaflow/features/task_detail/task_detail_page.dart';
import 'package:creaflow/features/task_detail/widgets/progress_cards.dart';
import 'package:creaflow/features/task_detail/widgets/send_progress_form.dart';
import 'package:creaflow/features/task_detail/widgets/submission_card.dart';
import 'package:creaflow/shared/widgets/activity_tile.dart';
import 'package:creaflow/shared/widgets/linkified_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../../helpers/fake_backend.dart';

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  group('Detail Tugas', () {
    Future<void> tapVisible(WidgetTester tester, Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Future<void> openPamfletAsPm(WidgetTester tester) async {
      await pumpCreaFlowApp(tester);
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
      await pumpCreaFlowApp(tester, asPm: false);

      // Kartu pertama Tugas Saya = Logo Paskib (tahap Design 50%).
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
      await pumpCreaFlowApp(tester);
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
