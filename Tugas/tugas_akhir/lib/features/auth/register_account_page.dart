import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import 'utils/auth_validators.dart';
import 'widgets/auth_button.dart';
import 'widgets/auth_scaffold.dart';
import 'widgets/auth_text_field.dart';

/// Asal pendaftaran akun, dikirim lewat `extra` go_router.
class RegisterAccountArgs {
  const RegisterAccountArgs({required this.workspaceId});

  final String workspaceId;
}

/// Form pembuatan akun pengguna.
///
/// [workspaceId] terisi bila pengguna datang dari alur "Gabung dengan Agensi",
/// dan null bila dari alur pendaftaran agensi baru (Project Manager).
class RegisterAccountPage extends StatefulWidget {
  const RegisterAccountPage({super.key, this.workspaceId});

  final String? workspaceId;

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
      if (_submitted) _validate();
    });
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _submitted = true;
      _validate();
    });
    if (_hasError) return;

    setState(() => _loading = true);
    // Sesi memakai pengguna default dari SessionProvider selama AuthService
    // belum tersedia di branch ini. Saat disambung ke backend, akun dengan
    // widget.workspaceId != null didaftarkan sebagai anggota workspace
    // tersebut, sedangkan null berarti pemilik agensi baru.
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    setState(() => _loading = false);
    context.go(AppRoutes.home);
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
            hint: 'No telp',
            errorText: _phoneError,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            onChanged: (_) => _revalidate(),
          ),
          const SizedBox(height: 12),
          AuthPasswordField(
            controller: _passwordController,
            hint: 'Kata sandi',
            errorText: _passwordError,
            textInputAction: TextInputAction.done,
            onChanged: (_) => _revalidate(),
            onSubmitted: (_) => _submit(),
          ),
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
