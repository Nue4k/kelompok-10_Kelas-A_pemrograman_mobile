import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'providers/project_provider.dart';
import 'providers/session_provider.dart';

class CreaFlowApp extends StatefulWidget {
  const CreaFlowApp({super.key, this.useGoogleFonts = true});

  /// Dimatikan di widget test (tidak ada akses internet).
  final bool useGoogleFonts;

  @override
  State<CreaFlowApp> createState() => _CreaFlowAppState();
}

class _CreaFlowAppState extends State<CreaFlowApp> {
  // Dibuat sekali agar posisi navigasi tidak hilang saat hot reload.
  late final GoRouter _router = createAppRouter();

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SessionProvider()),
        ChangeNotifierProvider(create: (_) => ProjectProvider()),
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
