import 'package:creaflow/data/models/models.dart';
import 'package:creaflow/features/task_detail/task_detail_page.dart';
import 'package:creaflow/features/task_detail/widgets/progress_cards.dart';
import 'package:creaflow/features/task_detail/widgets/submission_card.dart';
import 'package:creaflow/features/task_detail/widgets/upload_progress_card.dart';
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
      expect(find.byType(UploadProgressCard), findsNothing); // PM tidak kirim
      expect(find.text('Kirim Pembaruan'), findsNothing);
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

    testWidgets('anggota mengirim pembaruan lewat kartu Unggah Pembaruan', (
      tester,
    ) async {
      await pumpCreaFlowApp(tester, asPm: false);

      // Kartu pertama Tugas Saya = Logo Paskib (tahap Design 50%).
      await tester.tap(find.text('Logo Paskib'));
      await tester.pumpAndSettle();
      expect(find.byType(TaskDetailPage), findsOneWidget);
      // Tautan di deskripsi tampil sebagai teks yang bisa diketuk.
      expect(find.byType(LinkifiedText), findsOneWidget);

      // Deskripsi panjang: gulir ke bagian Progress.
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -800));
      await tester.pumpAndSettle();

      // Layar 1/3: kartu kiriman anggota tampil tanpa tombol.
      expect(find.text('Progress'), findsOneWidget);
      expect(find.byType(SubmissionCard), findsOneWidget);
      expect(find.text('Menunggu Tinjauan'), findsNothing);
      expect(find.byType(UploadProgressCard), findsNothing);

      // Layar 2: form Unggah Pembaruan langsung di halaman.
      await tapVisible(tester, find.text('Kirim Pembaruan'));
      expect(find.text('Unggah Pembaruan'), findsOneWidget);
      expect(find.byType(UploadProgressCard), findsOneWidget);

      final fields = find.descendant(
        of: find.byType(UploadProgressCard),
        matching: find.byType(TextField),
      );
      await tester.enterText(fields.at(0), 'Logo Final');
      await tester.enterText(fields.at(1), 'docs.google.com/abc');
      await tapVisible(tester, find.text('Kirim'));
      expect(find.textContaining('diawali http'), findsOneWidget);

      await tester.enterText(fields.at(1), 'https://docs.google.com/abc');
      await tapVisible(tester, find.text('Kirim'));

      // Layar 3: kembali ke Progress, kiriman baru ada di riwayat.
      expect(find.textContaining('Pembaruan terkirim'), findsOneWidget);
      expect(find.byType(UploadProgressCard), findsNothing);
      expect(find.text('Progress'), findsOneWidget);
      expect(find.text('Logo Final'), findsOneWidget);
      expect(find.byType(SubmissionCard), findsNWidgets(2));
    });

    testWidgets('anggota membatalkan form Unggah Pembaruan', (tester) async {
      await pumpCreaFlowApp(tester, asPm: false);
      await tester.tap(find.text('Logo Paskib'));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -800));
      await tester.pumpAndSettle();

      await tapVisible(tester, find.text('Kirim Pembaruan'));
      await tapVisible(tester, find.text('Batal'));
      expect(find.byType(UploadProgressCard), findsNothing);
      expect(find.text('Progress'), findsOneWidget);
    });

    testWidgets('anggota meninjau hasil review lalu kirim pembaruan', (
      tester,
    ) async {
      await pumpCreaFlowApp(tester, asPm: false);
      await tester.tap(find.byTooltip('Workspace'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rice Project'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pamflet Idul Fitri'));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
      await tester.pumpAndSettle();

      // Layar 4: kartu review dari "Project Manager" dengan tombol Tinjau.
      expect(find.text('Project Manager'), findsOneWidget);
      expect(find.text('Tinjau'), findsOneWidget);
      expect(find.text('Telah Ditinjau'), findsNothing);

      // Layar 5: detail tinjauan.
      await tapVisible(tester, find.text('Tinjau'));
      expect(find.byType(ReviewDetailCard), findsOneWidget);
      expect(find.byType(SubmissionCard), findsNothing);
      expect(find.text('Revisi'), findsOneWidget);
      expect(find.textContaining('Warna judul kurang kontras'), findsOneWidget);

      // Kembali ke Progress lewat tombol ‹.
      await tapVisible(tester, find.byTooltip('Kembali ke Progress'));
      expect(find.byType(ReviewDetailCard), findsNothing);
      expect(find.byType(SubmissionCard), findsNWidgets(2));

      // Revisi → kirim pembaruan langsung dari layar Tinjau.
      await tapVisible(tester, find.text('Tinjau'));
      await tapVisible(
        tester,
        find.descendant(
          of: find.byType(WideButton),
          matching: find.text('Kirim Pembaruan'),
        ),
      );
      expect(find.text('Unggah Pembaruan'), findsOneWidget);
      expect(find.byType(UploadProgressCard), findsOneWidget);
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
