import 'package:creaflow/features/notifications/notifications_page.dart';
import 'package:creaflow/providers/project_provider.dart';
import 'package:creaflow/providers/session_provider.dart';
import 'package:creaflow/shared/widgets/activity_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import '../../helpers/fake_backend.dart';

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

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
      await pumpCreaFlowApp(tester);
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
      final user = element.read<SessionProvider>().currentUser;
      expect(element.read<ProjectProvider>().unreadCountFor(user), 0);

      await tester.tap(find.byTooltip('Kembali'));
      await tester.pumpAndSettle();
      expect(find.byType(NotificationsPage), findsNothing);
      expect(bellBadge(tester).isLabelVisible, isFalse);
    });
  });
}
