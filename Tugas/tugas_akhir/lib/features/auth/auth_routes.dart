import 'package:go_router/go_router.dart';

import 'invite_agency_page.dart';
import 'join_workspace_page.dart';
import 'login_page.dart';
import 'register_account_page.dart';
import 'register_agency_page.dart';
import 'splash_page.dart';

/// Daftar path layar authentication.
abstract final class AuthRoutes {
  static const splash = '/';
  static const login = '/masuk';
  static const registerAgency = '/daftar-agensi';
  static const inviteAgency = '/undang-agensi';
  static const joinWorkspace = '/gabung-workspace';
  static const registerAccount = '/daftar-akun';
}

/// Route fitur authentication, siap dipasang di `createAppRouter()`.
/// Semuanya layar penuh, tanpa bottom navigation.
List<RouteBase> buildAuthRoutes() => [
  GoRoute(
    path: AuthRoutes.splash,
    builder: (context, state) => const SplashPage(),
  ),
  GoRoute(
    path: AuthRoutes.login,
    builder: (context, state) => const LoginPage(),
  ),
  GoRoute(
    path: AuthRoutes.registerAgency,
    builder: (context, state) => const RegisterAgencyPage(),
  ),
  GoRoute(
    path: AuthRoutes.inviteAgency,
    redirect: (context, state) =>
        state.extra is InviteAgencyArgs ? null : AuthRoutes.registerAgency,
    builder: (context, state) {
      final args = state.extra! as InviteAgencyArgs;
      return InviteAgencyPage(
        agencyName: args.agencyName,
        agencyDescription: args.agencyDescription,
        joinCode: args.joinCode,
      );
    },
  ),
  GoRoute(
    path: AuthRoutes.joinWorkspace,
    builder: (context, state) => const JoinWorkspacePage(),
  ),
  GoRoute(
    path: AuthRoutes.registerAccount,
    redirect: (context, state) =>
        state.extra is RegisterAccountArgs ? null : AuthRoutes.login,
    builder: (context, state) {
      final args = state.extra! as RegisterAccountArgs;
      return RegisterAccountPage(args: args);
    },
  ),
];
