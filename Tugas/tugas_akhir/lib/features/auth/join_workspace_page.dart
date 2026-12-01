import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_result.dart';
import '../../providers/session_provider.dart';
import 'auth_routes.dart';
import 'register_account_page.dart';
import 'widgets/auth_button.dart';
import 'widgets/auth_scaffold.dart';
import 'widgets/auth_text_field.dart';

/// Anggota tim memasukkan kode agensi sebelum membuat akun.
class JoinWorkspacePage extends StatefulWidget {
  const JoinWorkspacePage({super.key});

  @override
  State<JoinWorkspacePage> createState() => _JoinWorkspacePageState();
}

class _JoinWorkspacePageState extends State<JoinWorkspacePage> {
  final _codeController = TextEditingController();
  String? _codeError;
  bool _loading = false;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  String get _joinCode => _codeController.text.trim();

  Future<void> _copyCode() async {
    if (_joinCode.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: _joinCode));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Kode Agensi $_joinCode disalin')),
      );
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final code = _joinCode.toUpperCase();
    if (code.isEmpty) {
      setState(() => _codeError = 'Kode Agensi wajib diisi');
      return;
    }
    if (_loading) return;

    setState(() {
      _loading = true;
      _codeError = null;
    });

    final result = await context
        .read<SessionProvider>()
        .authService
        .findAgencyIdByCode(code);
    if (!mounted) return;
    setState(() => _loading = false);

    switch (result) {
      case AppFailure(:final message):
        setState(() => _codeError = message);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
      case AppSuccess(:final data):
        if (data == null) {
          const message = 'Kode agensi tidak ditemukan';
          setState(() => _codeError = message);
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(const SnackBar(content: Text(message)));
          return;
        }
        context.push(
          AuthRoutes.registerAccount,
          extra: RegisterAccountArgs.member(joinCode: code),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Gabung ke Agensi',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Masukkan kode agensi yang dibagikan oleh Project Manager.',
            style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: AuthTextField(
                  controller: _codeController,
                  hint: 'Masukkan Kode Agensi',
                  errorText: _codeError,
                  textInputAction: TextInputAction.done,
                  onChanged: (_) => setState(() => _codeError = null),
                  onSubmitted: (_) {
                    if (_joinCode.isNotEmpty && !_loading) _submit();
                  },
                ),
              ),
              IconButton(
                tooltip: 'Salin Kode Agensi',
                icon: const Icon(
                  Icons.copy_rounded,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
                onPressed: _copyCode,
              ),
            ],
          ),
          const SizedBox(height: 16),
          AuthButton(
            label: 'Daftar Akun',
            isLoading: _loading,
            onPressed: _joinCode.isEmpty || _loading ? null : _submit,
          ),
        ],
      ),
    );
  }
}
