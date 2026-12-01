import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/auth_routes.dart';
import '../../features/home/home_page.dart';
import '../../features/notifications/notifications_page.dart';
import '../../features/profile/language_page.dart';
import '../../features/profile/manage_profile_page.dart';
import '../../features/profile/password_security_page.dart';
import '../../features/profile/profile_page.dart';
import '../../features/task_detail/task_detail_page.dart';
import '../../features/tasks/new_task_page.dart';
import '../../features/tasks/task_overview_page.dart';
import '../../features/workspace/new_workspace_page.dart';
import '../../features/workspace/workspace_list_page.dart';
import '../../providers/session_provider.dart';
import '../../shared/widgets/main_shell.dart';

/// Daftar path halaman. Tambahkan route baru di sini per fitur.
abstract final class AppRoutes {
  static const home = '/beranda';
  static const notifications = '/beranda/notifikasi';
  static const workspace = '/workspace';
  static const newWorkspace = '/workspace/baru';
  static String workspaceTasks(String workspaceId) => '/workspace/$workspaceId';
  static String newTask(String workspaceId) =>
      '/workspace/$workspaceId/tugas-baru';
  static const profile = '/profil';
  static const manageProfile = '/profil/kelola';
  static const passwordSecurity = '/profil/password';
  static const language = '/profil/bahasa';
  static String taskDetail(String taskId) => '/tugas/$taskId';
}

const _authRoutes = {
  AuthRoutes.login,
  AuthRoutes.registerAgency,
  AuthRoutes.inviteAgency,
  AuthRoutes.joinWorkspace,
  AuthRoutes.registerAccount,
};

/// Halaman yang memakai bottom nav dimasukkan ke salah satu branch.
/// Halaman full-screen (tanpa bottom nav) dipasang dengan
/// `parentNavigatorKey: rootNavigatorKey`.
GoRouter createAppRouter(SessionProvider session) {
  final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AuthRoutes.splash,
    refreshListenable: session,
    redirect: (context, state) {
      final location = state.matchedLocation;
      switch (session.status) {
        case SessionStatus.loading:
          return location == AuthRoutes.splash ? null : AuthRoutes.splash;
        case SessionStatus.signedOut:
          if (location == AuthRoutes.splash ||
              !_authRoutes.contains(location)) {
            return AuthRoutes.login;
          }
          return null;
        case SessionStatus.signedIn:
          if (location == AuthRoutes.splash ||
              _authRoutes.contains(location)) {
            return AppRoutes.home;
          }
          if (!session.isProjectManager &&
              (location == AppRoutes.newWorkspace ||
                  location.endsWith('/tugas-baru'))) {
            return AppRoutes.workspace;
          }
          return null;
      }
    },
    routes: [
      ...buildAuthRoutes(),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => MainShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomePage(),
                routes: [
                  // Sub-route: bottom nav tetap tampil, tab Beranda tetap aktif.
                  GoRoute(
                    path: 'notifikasi',
                    builder: (context, state) => const NotificationsPage(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.workspace,
                builder: (context, state) => const WorkspaceListPage(),
                routes: [
                  // 'baru' harus di atas ':workspaceId' agar tidak dianggap id.
                  GoRoute(
                    path: 'baru',
                    builder: (context, state) => const NewWorkspacePage(),
                  ),
                  GoRoute(
                    path: ':workspaceId',
                    builder: (context, state) => TaskOverviewPage(
                      workspaceId: state.pathParameters['workspaceId']!,
                    ),
                    routes: [
                      // Layar penuh (tanpa bottom nav), sesuai desain.
                      GoRoute(
                        path: 'tugas-baru',
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (context, state) => NewTaskPage(
                          workspaceId: state.pathParameters['workspaceId']!,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) => const ProfilePage(),
                routes: [
                  GoRoute(
                    path: 'kelola',
                    builder: (context, state) => const ManageProfilePage(),
                  ),
                  GoRoute(
                    path: 'password',
                    builder: (context, state) =>
                        const PasswordSecurityPage(),
                  ),
                  GoRoute(
                    path: 'bahasa',
                    builder: (context, state) => const LanguagePage(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),

      // Detail tugas: layar penuh, bisa dibuka dari Beranda, Notifikasi,
      // maupun Tugas Overview.
      GoRoute(
        path: '/tugas/:taskId',
        builder: (context, state) =>
            TaskDetailPage(taskId: state.pathParameters['taskId']!),
      ),
    ],
  );
}
