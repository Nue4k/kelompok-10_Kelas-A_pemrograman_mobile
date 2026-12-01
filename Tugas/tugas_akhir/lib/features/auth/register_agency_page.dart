import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import 'auth_routes.dart';
import 'invite_agency_page.dart';
import 'utils/auth_validators.dart';
import 'widgets/auth_button.dart';
import 'widgets/auth_scaffold.dart';
import 'widgets/auth_text_field.dart';

/// Form pendaftaran agensi baru oleh Project Manager.
class RegisterAgencyPage extends StatefulWidget {
  const RegisterAgencyPage({super.key});

  @override
  State<RegisterAgencyPage> createState() => _RegisterAgencyPageState();
}

class _RegisterAgencyPageState extends State<RegisterAgencyPage> {
  final _nameController = TextEditingController();
  final _descController = TextEditingController();

  String? _nameError;
  bool _submitted = false;
  bool _loading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  bool get _isFilled => _nameController.text.trim().isNotEmpty;

  void _revalidate() {
    setState(() {
      if (_submitted) {
        _nameError = AuthValidators.required(
          _nameController.text,
          'Nama Agensi',
        );
      }
    });
  }

  /// Kode undangan: 3 huruf + 6 angka, contoh "GBS790383".
  String _generateAgencyId() {
    final random = Random();
    final letters = List.generate(
      3,
      (_) => String.fromCharCode(65 + random.nextInt(26)),
    ).join();
    return '$letters${100000 + random.nextInt(900000)}';
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _submitted = true;
      _nameError = AuthValidators.required(_nameController.text, 'Nama Agensi');
    });
    if (_nameError != null) return;

    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    setState(() => _loading = false);

    context.push(
      AuthRoutes.inviteAgency,
      extra: InviteAgencyArgs(
        agencyName: _nameController.text.trim(),
        agencyId: _generateAgencyId(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(
            child: Text(
              'Daftar Agensi',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Workspace are where all your data lives. You can invite '
            'teammates to your workspace to collaborate arround.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11.5,
              height: 1.45,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 22),
          AuthTextField(
            controller: _nameController,
            hint: 'Nama Agensi',
            errorText: _nameError,
            textInputAction: TextInputAction.next,
            onChanged: (_) => _revalidate(),
          ),
          const SizedBox(height: 12),
          AuthTextField(
            controller: _descController,
            hint: 'Deskripsi',
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 22),
          AuthButton(
            label: 'Daftar Agensi',
            isLoading: _loading,
            onPressed: _isFilled && !_loading ? _submit : null,
          ),
        ],
      ),
    );
  }
}
