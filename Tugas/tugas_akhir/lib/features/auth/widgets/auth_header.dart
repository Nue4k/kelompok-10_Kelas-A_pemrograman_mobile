import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Gradasi header auth (tosca terang ke tosca gelap), sesuai mockup.
const authHeaderGradient = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [AppColors.teal, AppColors.tealDark],
);

/// Branding "CREAFLOW" + tagline di bagian atas layar auth.
class AuthHeaderBranding extends StatelessWidget {
  const AuthHeaderBranding({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          children: [
            const FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'CREAFLOW',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: 0.5,
                  height: 1.1,
                ),
              ),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'Manajemen Operasional dan Keuangan Agensi Kreatif',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: Colors.white.withValues(alpha: 0.95),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
