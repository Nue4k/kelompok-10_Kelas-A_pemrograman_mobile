import 'package:flutter/material.dart';

import '../../shared/widgets/app_background.dart';
import 'widgets/creaflow_logo.dart';

/// Layar pembuka: menampilkan logo CreaFlow saat sesi sedang dimuat.
/// Perpindahan halaman diatur otomatis oleh redirect di GoRouter.
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: AppBackground(child: Center(child: CreaFlowLogo())),
    );
  }
}
