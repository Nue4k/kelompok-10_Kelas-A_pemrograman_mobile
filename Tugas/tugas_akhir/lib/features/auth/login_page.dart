import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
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
      setState(() {});
      return;
    }
    setState(() {
      _emailError = AuthValidators.email(_emailController.text);
      _passwordError = AuthValidators.password(_passwordController.text);
    });
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _submitted = true;
      _emailError = AuthValidators.email(_emailController.text);
      _passwordError = AuthValidators.password(_passwordController.text);
    });
    if (_emailError != null || _passwordError != null) return;

    setState(() => _loading = true);
    // Sesi memakai pengguna default (Project Manager) dari SessionProvider
    // selama AuthService belum tersedia di branch ini.
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    setState(() => _loading = false);
    context.go(AppRoutes.home);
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
                  onPressed: () => context.push(AuthRoutes.registerAgency),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AuthButton(
                  label: 'Gabung dengan Agensi',
                  onPressed: () => context.push(AuthRoutes.joinWorkspace),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
