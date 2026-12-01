import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import 'auth_routes.dart';
import 'register_account_page.dart';
import 'widgets/auth_button.dart';
import 'widgets/auth_scaffold.dart';

/// Data agensi yang baru dibuat, dikirim lewat `extra` go_router.
class InviteAgencyArgs {
  const InviteAgencyArgs({
    required this.agencyName,
    this.agencyDescription = '',
    required this.joinCode,
  });

  final String agencyName;
  final String agencyDescription;
  final String joinCode;
}

/// Menampilkan kode bergabung agensi untuk dibagikan ke calon anggota.
class InviteAgencyPage extends StatelessWidget {
  const InviteAgencyPage({
    super.key,
    required this.agencyName,
    this.agencyDescription = '',
    required this.joinCode,
  });

  final String agencyName;
  final String agencyDescription;
  final String joinCode;

  Future<void> _copyCode(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: joinCode));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Kode Agensi $joinCode disalin')),
      );
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Invite to Agensi',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Salin Kode Agensi',
                visualDensity: VisualDensity.compact,
                icon: const Icon(
                  Icons.ios_share_outlined,
                  size: 20,
                  color: AppColors.textPrimary,
                ),
                onPressed: () => _copyCode(context),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            agencyName,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Bagikan kode ini ke anggota tim agar dapat langsung bergabung.',
            style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.inputBorder,
                      width: 1.2,
                    ),
                  ),
                  child: Text.rich(
                    TextSpan(
                      children: [
                        const TextSpan(text: 'Kode Agensi : '),
                        TextSpan(
                          text: joinCode,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Salin Kode Agensi',
                icon: const Icon(
                  Icons.copy_rounded,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
                onPressed: () => _copyCode(context),
              ),
            ],
          ),
          const SizedBox(height: 18),
          AuthButton(
            label: 'Daftar Akun',
            onPressed: () => context.push(
              AuthRoutes.registerAccount,
              extra: RegisterAccountArgs.pm(
                agencyName: agencyName,
                agencyDescription: agencyDescription,
                joinCode: joinCode,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
