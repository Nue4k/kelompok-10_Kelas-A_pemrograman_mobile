import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import 'auth_routes.dart';
import 'register_account_page.dart';
import 'widgets/auth_button.dart';
import 'widgets/auth_scaffold.dart';
import 'widgets/auth_text_field.dart';

/// Anggota tim memasukkan ID workspace sebelum membuat akun.
class JoinWorkspacePage extends StatefulWidget {
  const JoinWorkspacePage({super.key});

  @override
  State<JoinWorkspacePage> createState() => _JoinWorkspacePageState();
}

class _JoinWorkspacePageState extends State<JoinWorkspacePage> {
  final _idController = TextEditingController();

  @override
  void dispose() {
    _idController.dispose();
    super.dispose();
  }

  String get _workspaceId => _idController.text.trim();

  Future<void> _copyId() async {
    if (_workspaceId.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: _workspaceId));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('ID Workspace $_workspaceId disalin')),
      );
  }

  void _openRegisterAccount() {
    FocusScope.of(context).unfocus();
    context.push(
      AuthRoutes.registerAccount,
      extra: RegisterAccountArgs(workspaceId: _workspaceId),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Join to Workspace',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Share this QR code to join the workspace instantly',
            style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: AuthTextField(
                  controller: _idController,
                  hint: 'Masukkan ID Workspace',
                  textInputAction: TextInputAction.done,
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (_) {
                    if (_workspaceId.isNotEmpty) _openRegisterAccount();
                  },
                ),
              ),
              IconButton(
                tooltip: 'Salin ID Workspace',
                icon: const Icon(
                  Icons.copy_rounded,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
                onPressed: _copyId,
              ),
            ],
          ),
          const SizedBox(height: 16),
          AuthButton(
            label: 'Daftar Akun',
            onPressed: _workspaceId.isEmpty ? null : _openRegisterAccount,
          ),
        ],
      ),
    );
  }
}
