import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/app_result.dart';
import '../../providers/session_provider.dart';
import '../../shared/widgets/app_background.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/gradient_button.dart';
import '../../shared/widgets/gradient_header.dart';
import '../auth/utils/auth_validators.dart';
import '../auth/widgets/auth_text_field.dart';

/// Form ganti kata sandi.
class PasswordSecurityPage extends StatefulWidget {
  const PasswordSecurityPage({super.key});

  @override
  State<PasswordSecurityPage> createState() => _PasswordSecurityPageState();
}

class _PasswordSecurityPageState extends State<PasswordSecurityPage> {
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();

  String? _currentError;
  String? _newError;
  String? _confirmError;
  bool _submitted = false;
  bool _loading = false;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  bool get _isFilled =>
      _currentController.text.isNotEmpty &&
      _newController.text.isNotEmpty &&
      _confirmController.text.isNotEmpty;

  void _validate() {
    _currentError = _currentController.text.isEmpty
        ? 'Password saat ini wajib diisi'
        : null;
    _newError = AuthValidators.password(_newController.text);
    _confirmError = _confirmController.text != _newController.text
        ? 'Konfirmasi tidak sama dengan password baru'
        : null;
  }

  void _revalidate() {
    setState(() {
      if (_submitted) _validate();
    });
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _submitted = true;
      _validate();
    });
    if (_currentError != null ||
        _newError != null ||
        _confirmError != null ||
        _loading) {
      return;
    }

    setState(() => _loading = true);
    final result = await context
        .read<SessionProvider>()
        .authService
        .changePassword(
          currentPassword: _currentController.text,
          newPassword: _newController.text,
        );
    if (!mounted) return;
    setState(() => _loading = false);

    switch (result) {
      case AppSuccess():
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(content: Text('Password berhasil diubah')),
          );
        Navigator.of(context).pop();
      case AppFailure(:final message):
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: Column(
        children: [
          const GradientHeader(
            title: 'Password & Keamanan',
            showBack: true,
            variant: HeaderVariant.sky,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
              children: [
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Password Saat Ini',
                        style: AppTextStyles.label,
                      ),
                      const SizedBox(height: 8),
                      AuthPasswordField(
                        controller: _currentController,
                        hint: 'Masukkan password saat ini',
                        errorText: _currentError,
                        textInputAction: TextInputAction.next,
                        onChanged: (_) => _revalidate(),
                      ),
                      const SizedBox(height: 14),
                      const Text('Password Baru', style: AppTextStyles.label),
                      const SizedBox(height: 8),
                      AuthPasswordField(
                        controller: _newController,
                        hint: 'Minimal 8 karakter',
                        errorText: _newError,
                        textInputAction: TextInputAction.next,
                        onChanged: (_) => _revalidate(),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Konfirmasi Password Baru',
                        style: AppTextStyles.label,
                      ),
                      const SizedBox(height: 8),
                      AuthPasswordField(
                        controller: _confirmController,
                        hint: 'Ulangi password baru',
                        errorText: _confirmError,
                        textInputAction: TextInputAction.done,
                        onChanged: (_) => _revalidate(),
                        onSubmitted: (_) => _submit(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                GradientButton(
                  label: 'Ganti Password',
                  expanded: true,
                  isLoading: _loading,
                  onPressed: _isFilled && !_loading ? _submit : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
