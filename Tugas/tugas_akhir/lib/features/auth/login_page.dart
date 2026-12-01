import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_result.dart';
import '../../providers/session_provider.dart';
import '../../shared/widgets/app_background.dart';
import 'auth_routes.dart';
import 'utils/auth_validators.dart';
import 'widgets/auth_button.dart';
import 'widgets/auth_text_field.dart';
import 'widgets/creaflow_logo.dart';

/// Layar masuk. Logo di area atas, form di kartu putih bawah.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  String? _emailError;
  String? _passwordError;
  String? _authError;

  /// Error baru ditampilkan ulang saat mengetik setelah percobaan pertama.
  bool _submitted = false;
  bool _loading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  bool get _isFilled =>
      _emailController.text.trim().isNotEmpty &&
      _passwordController.text.isNotEmpty;

  void _revalidate() {
    if (!_submitted) {
      setState(() => _authError = null);
      return;
    }
    setState(() {
      _authError = null;
      _emailError = AuthValidators.email(_emailController.text);
      _passwordError = AuthValidators.required(
        _passwordController.text,
        'Kata sandi',
      );
    });
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _submitted = true;
      _authError = null;
      _emailError = AuthValidators.email(_emailController.text);
      _passwordError = AuthValidators.required(
        _passwordController.text,
        'Kata sandi',
      );
    });
    if (_emailError != null || _passwordError != null || _loading) return;

    setState(() => _loading = true);
    final result = await context.read<SessionProvider>().authService.signIn(
      email: _emailController.text.trim(),
      password: _passwordController.text,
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
    final screenHeight = MediaQuery.sizeOf(context).height;
    const logoAreaHeight = 260.0;

    return Scaffold(
      body: AppBackground(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(
                height: logoAreaHeight,
                child: Center(child: CreaFlowLogo()),
              ),
              Container(
                width: double.infinity,
                constraints: BoxConstraints(
                  minHeight: screenHeight - logoAreaHeight,
                ),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
                ),
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                child: SafeArea(top: false, child: _buildForm()),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildForm() {
    return Form(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: 'Masuk ke '),
                  TextSpan(
                    text: 'Creaflow',
                    style: TextStyle(color: AppColors.tealDark),
                  ),
                ],
              ),
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 20),
          AuthTextField(
            controller: _emailController,
            hint: 'Masukkan Email',
            errorText: _emailError,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            onChanged: (_) => _revalidate(),
          ),
          const SizedBox(height: 12),
          AuthPasswordField(
            controller: _passwordController,
            hint: 'Password',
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
          const SizedBox(height: 18),
          AuthButton(
            label: 'Masuk',
            isLoading: _loading,
            onPressed: _isFilled && !_loading ? _submit : null,
          ),
          const SizedBox(height: 14),
          const Center(
            child: Text(
              'Belum punya Akun?',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ),
          const SizedBox(height: 26),
          Row(
            children: [
              Expanded(
                child: AuthOutlinedButton(
                  label: 'Daftar Agensi Baru',
                  onPressed: _loading
                      ? null
                      : () => context.push(AuthRoutes.registerAgency),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AuthButton(
                  label: 'Gabung dengan Agensi',
                  onPressed: _loading
                      ? null
                      : () => context.push(AuthRoutes.joinWorkspace),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
