import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'data/services/push_notification_service.dart';
import 'data/services/quote_service.dart';
import 'providers/project_provider.dart';
import 'providers/session_provider.dart';

class CreaFlowApp extends StatefulWidget {
  const CreaFlowApp({
    super.key,
    this.useGoogleFonts = true,
    this.auth,
    this.firestore,
    this.pushService,
    this.quoteService,
  });

  /// Dimatikan di widget test (tidak ada akses internet).
  final bool useGoogleFonts;
  final FirebaseAuth? auth;
  final FirebaseFirestore? firestore;
  final PushNotificationService? pushService;
  final QuoteService? quoteService;

  @override
  State<CreaFlowApp> createState() => _CreaFlowAppState();
}

class _CreaFlowAppState extends State<CreaFlowApp> {
  late final SessionProvider _session = SessionProvider(
    auth: widget.auth,
    firestore: widget.firestore,
  );
  // Dibuat sekali agar posisi navigasi tidak hilang saat hot reload.
  late final GoRouter _router = createAppRouter(_session);
  late final PushNotificationService _push =
      widget.pushService ??
      ((widget.auth != null || widget.firestore != null)
          ? PushNotificationService.noop()
          : PushNotificationService(firestore: widget.firestore));
  late final QuoteService _quoteService =
      widget.quoteService ??
      ((widget.auth != null || widget.firestore != null)
          ? QuoteService.noop()
          : QuoteService());

  String? _syncedPushKey;
  String? _lastSignedInUid;

  @override
  void initState() {
    super.initState();
    _push.initialize(onNotificationTap: _handleNotificationTap);
    _session.addListener(_onSessionChanged);
    _onSessionChanged();
  }

  void _onSessionChanged() {
    if (_session.isSignedIn) {
      final user = _session.currentUser;
      _lastSignedInUid = user.id;
      final key = '${user.id}:${user.agencyId}:${user.role.value}';
      if (_syncedPushKey != key) {
        _syncedPushKey = key;
        _push.syncUserSession(user);
      }
    } else if (_session.status == SessionStatus.signedOut &&
        _syncedPushKey != null) {
      final uid = _lastSignedInUid ?? '';
      _syncedPushKey = null;
      _lastSignedInUid = null;
      _push.clearSession(uid);
    }
  }

  void _handleNotificationTap(String? taskId) {
    if (!_session.isSignedIn) return;
    if (taskId != null && taskId.isNotEmpty) {
      _router.push(AppRoutes.taskDetail(taskId));
    } else {
      _router.push(AppRoutes.notifications);
    }
  }

  @override
  void dispose() {
    _session.removeListener(_onSessionChanged);
    _push.dispose();
    _router.dispose();
    _session.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<QuoteService>.value(value: _quoteService),
        ChangeNotifierProvider<SessionProvider>.value(value: _session),
        ChangeNotifierProxyProvider<SessionProvider, ProjectProvider>(
          create: (_) => ProjectProvider(
            firestore: widget.firestore,
            onNewActivity: _push.showActivityNotification,
          ),
          update: (_, session, project) =>
              (project ??
                    ProjectProvider(
                      firestore: widget.firestore,
                      onNewActivity: _push.showActivityNotification,
                    ))
                ..bind(session),
        ),
      ],
      child: MaterialApp.router(
        title: 'CreaFlow',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(useGoogleFonts: widget.useGoogleFonts),
        routerConfig: _router,
        locale: const Locale('id', 'ID'),
        supportedLocales: const [Locale('id', 'ID'), Locale('en', 'US')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
      ),
    );
  }
}
