import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_result.dart';
import '../../providers/session_provider.dart';
import 'utils/auth_validators.dart';
import 'widgets/auth_button.dart';
import 'widgets/auth_scaffold.dart';
import 'widgets/auth_text_field.dart';

/// Asal pendaftaran akun, dikirim lewat `extra` go_router.
class RegisterAccountArgs {
  const RegisterAccountArgs.pm({
    required String this.agencyName,
    this.agencyDescription = '',
    required this.joinCode,
  }) : isPm = true;

  const RegisterAccountArgs.member({required this.joinCode})
    : isPm = false,
      agencyName = null,
      agencyDescription = '';

  final bool isPm;
  final String? agencyName;
  final String agencyDescription;
  final String joinCode;
}

/// Form pembuatan akun pengguna (Project Manager baru atau Anggota Tim).
class RegisterAccountPage extends StatefulWidget {
  const RegisterAccountPage({super.key, required this.args});

  final RegisterAccountArgs args;

  @override
  State<RegisterAccountPage> createState() => _RegisterAccountPageState();
}

class _RegisterAccountPageState extends State<RegisterAccountPage> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  String? _nameError;
  String? _emailError;
  String? _phoneError;
  String? _passwordError;
  String? _authError;

  bool _submitted = false;
  bool _loading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  bool get _isFilled =>
      _nameController.text.trim().isNotEmpty &&
      _emailController.text.trim().isNotEmpty &&
      _phoneController.text.trim().isNotEmpty &&
      _passwordController.text.isNotEmpty;

  void _validate() {
    _nameError = AuthValidators.required(_nameController.text, 'Nama Pengguna');
    _emailError = AuthValidators.email(_emailController.text);
    _phoneError = AuthValidators.phone(_phoneController.text);
    _passwordError = AuthValidators.password(_passwordController.text);
  }

  bool get _hasError =>
      _nameError != null ||
      _emailError != null ||
      _phoneError != null ||
      _passwordError != null;

  void _revalidate() {
    setState(() {
      _authError = null;
      if (_submitted) _validate();
    });
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _submitted = true;
      _authError = null;
      _validate();
    });
    if (_hasError || _loading) return;

    setState(() => _loading = true);
    final authService = context.read<SessionProvider>().authService;
    final args = widget.args;

    final result = args.isPm
        ? await authService.registerProjectManager(
            name: _nameController.text.trim(),
            email: _emailController.text.trim(),
            phone: _phoneController.text.trim(),
            password: _passwordController.text,
            agencyName: args.agencyName!,
            agencyDescription: args.agencyDescription,
            joinCode: args.joinCode,
          )
        : await authService.registerMember(
            name: _nameController.text.trim(),
            email: _emailController.text.trim(),
            phone: _phoneController.text.trim(),
            password: _passwordController.text,
            joinCode: args.joinCode,
          );

    if (!mounted) return;
    setState(() => _loading = false);

    switch (result) {
      case AppSuccess():
        // Router otomatis redirect ke /beranda saat sesi aktif.
        break;
      case AppFailure(:final message):
        setState(() => _authError = message);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(
            child: Text(
              'Daftar Akun',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 22),
          AuthTextField(
            controller: _nameController,
            hint: 'Nama Pengguna',
            errorText: _nameError,
            textInputAction: TextInputAction.next,
            onChanged: (_) => _revalidate(),
          ),
          const SizedBox(height: 12),
          AuthTextField(
            controller: _emailController,
            hint: 'Email',
            errorText: _emailError,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            onChanged: (_) => _revalidate(),
          ),
          const SizedBox(height: 12),
          AuthTextField(
            controller: _phoneController,
            hint: 'No telp (contoh: 081234567890)',
            helperText: 'Angka diawali 0, 9–15 digit',
            errorText: _phoneError,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            onChanged: (_) => _revalidate(),
          ),
          const SizedBox(height: 12),
          AuthPasswordField(
            controller: _passwordController,
            hint: 'Kata sandi (minimal 8 karakter)',
            helperText: 'Minimal 8 karakter (huruf, angka, atau simbol)',
            errorText: _passwordError,
            textInputAction: TextInputAction.done,
            onChanged: (_) => _revalidate(),
            onSubmitted: (_) => _submit(),
          ),
          if (_authError != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.priorityHighBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.danger.withValues(alpha: 0.4),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    size: 18,
                    color: AppColors.danger,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _authError!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.danger,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 22),
          AuthButton(
            label: 'Daftar',
            isLoading: _loading,
            onPressed: _isFilled && !_loading ? _submit : null,
          ),
        ],
      ),
    );
  }
}
