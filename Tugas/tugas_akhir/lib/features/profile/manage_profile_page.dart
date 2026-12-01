import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/session_provider.dart';
import '../../shared/widgets/app_background.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/gradient_button.dart';
import '../../shared/widgets/gradient_header.dart';
import '../auth/utils/auth_validators.dart';
import 'profile_page.dart';

/// Form ubah data akun: foto, nama, no telp, dan email.
class ManageProfilePage extends StatefulWidget {
  const ManageProfilePage({super.key});

  @override
  State<ManageProfilePage> createState() => _ManageProfilePageState();
}

class _ManageProfilePageState extends State<ManageProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;

  @override
  void initState() {
    super.initState();
    final user = context.read<SessionProvider>().currentUser;
    _nameController = TextEditingController(text: user.name);
    // No telp belum ada di AppUser, jadi dimulai kosong.
    _phoneController = TextEditingController();
    _emailController = TextEditingController(text: placeholderEmail(user));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _notify(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    _notify('Perubahan belum disimpan, integrasi backend belum tersedia');
  }

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: Column(
        children: [
          const GradientHeader(
            title: 'Kelola Profil',
            showBack: true,
            variant: HeaderVariant.sky,
          ),
          Expanded(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                children: [
                  Center(
                    child: _EditableAvatar(
                      onTap: () => _notify(
                        'Pemilihan foto belum tersedia, butuh paket image_picker',
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Nama Pengguna', style: AppTextStyles.label),
                        const SizedBox(height: 8),
                        AppTextField(
                          controller: _nameController,
                          hint: 'Nama lengkap',
                          textInputAction: TextInputAction.next,
                          validator: (v) => AuthValidators.required(
                            v ?? '',
                            'Nama Pengguna',
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text('No Telp', style: AppTextStyles.label),
                        const SizedBox(height: 8),
                        AppTextField(
                          controller: _phoneController,
                          hint: '08xxxxxxxxxx',
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.next,
                          validator: (v) => AuthValidators.phone(v ?? ''),
                        ),
                        const SizedBox(height: 14),
                        const Text('Email', style: AppTextStyles.label),
                        const SizedBox(height: 8),
                        AppTextField(
                          controller: _emailController,
                          hint: 'nama@email.com',
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.done,
                          validator: (v) => AuthValidators.email(v ?? ''),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  GradientButton(
                    label: 'Simpan',
                    expanded: true,
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Avatar dengan tanda pensil. Foto profil belum ada di model.
class _EditableAvatar extends StatelessWidget {
  const _EditableAvatar({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Stack(
        children: [
          const CircleAvatar(
            radius: 44,
            backgroundColor: AppColors.border,
            child: Icon(
              Icons.person_rounded,
              size: 50,
              color: AppColors.textSecondary,
            ),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.edit_rounded,
                size: 16,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
