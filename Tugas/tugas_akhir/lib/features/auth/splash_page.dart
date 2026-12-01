import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../shared/widgets/app_background.dart';
import 'auth_routes.dart';
import 'widgets/creaflow_logo.dart';

/// Layar pembuka: hanya logo CreaFlow, lalu pindah ke Login.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  static const duration = Duration(milliseconds: 1800);

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(SplashPage.duration, () {
      if (mounted) context.go(AuthRoutes.login);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: AppBackground(child: Center(child: CreaFlowLogo())),
    );
  }
}
