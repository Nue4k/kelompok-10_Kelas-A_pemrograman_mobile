import 'package:creaflow/features/home/home_page.dart';
import 'package:creaflow/features/profile/profile_page.dart';
import 'package:creaflow/features/workspace/workspace_list_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../../helpers/fake_backend.dart';

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  testWidgets('Bottom navigation berpindah antar tab', (tester) async {
    await pumpCreaFlowApp(tester);

    expect(find.byType(HomePage), findsOneWidget);

    await tester.tap(find.byTooltip('Workspace'));
    await tester.pumpAndSettle();
    expect(find.byType(WorkspaceListPage), findsOneWidget);

    await tester.tap(find.byTooltip('Profil'));
    await tester.pumpAndSettle();
    expect(find.byType(ProfilePage), findsOneWidget);
    expect(find.text('Nadia Prameswari'), findsOneWidget);
  });
}
