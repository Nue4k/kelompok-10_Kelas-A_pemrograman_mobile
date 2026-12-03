import 'package:creaflow/core/router/app_router.dart';
import 'package:creaflow/features/auth/login_page.dart';
import 'package:creaflow/features/home/home_page.dart';
import 'package:creaflow/features/tasks/new_task_page.dart';
import 'package:creaflow/features/workspace/new_workspace_page.dart';
import 'package:creaflow/features/workspace/workspace_list_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../../helpers/fake_backend.dart';

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  group('Auth & Router', () {
    testWidgets('saat signedOut, app diarahkan ke LoginPage', (tester) async {
      await pumpCreaFlowApp(tester, signedIn: false);

      expect(find.byType(LoginPage), findsOneWidget);
      expect(find.byType(HomePage), findsNothing);
    });

    testWidgets(
      'saat member mencoba membuka /workspace/baru, di-redirect ke /workspace',
      (tester) async {
        await pumpCreaFlowApp(tester, asPm: false);

        final context = tester.element(find.byType(HomePage));
        GoRouter.of(context).go(AppRoutes.newWorkspace);
        await tester.pumpAndSettle();

        expect(find.byType(NewWorkspacePage), findsNothing);
        expect(find.byType(WorkspaceListPage), findsOneWidget);
      },
    );

    testWidgets(
      'saat member mencoba membuka /workspace/ws-rice/tugas-baru, di-redirect ke /workspace',
      (tester) async {
        await pumpCreaFlowApp(tester, asPm: false);

        final context = tester.element(find.byType(HomePage));
        GoRouter.of(context).go(AppRoutes.newTask('ws-rice'));
        await tester.pumpAndSettle();

        expect(find.byType(NewTaskPage), findsNothing);
        expect(find.byType(WorkspaceListPage), findsOneWidget);
      },
    );
  });
}
