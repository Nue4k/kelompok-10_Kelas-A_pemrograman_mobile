import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/project_provider.dart';
import '../../providers/session_provider.dart';
import '../../shared/widgets/app_background.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/discard_dialog.dart';
import '../../shared/widgets/gradient_button.dart';
import '../../shared/widgets/gradient_header.dart';

/// Form membuat workspace (klien) baru. Khusus Project Manager.
class NewWorkspacePage extends StatefulWidget {
  const NewWorkspacePage({super.key});

  static const maxNameLength = 40;

  @override
  State<NewWorkspacePage> createState() => _NewWorkspacePageState();
}

class _NewWorkspacePageState extends State<NewWorkspacePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descController = TextEditingController();

  /// true setelah berhasil disimpan, agar tidak muncul dialog "buang perubahan".
  bool _saved = false;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    // Bangun ulang agar PopScope tahu ada isian yang belum disimpan.
    _nameController.addListener(_onChanged);
    _descController.addListener(_onChanged);
  }

  void _onChanged() => setState(() {});

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  bool get _isDirty =>
      !_saved &&
      (_nameController.text.trim().isNotEmpty ||
          _descController.text.trim().isNotEmpty);

  String? _validateName(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) return 'Nama workspace wajib diisi';
    if (name.length < 2) return 'Nama workspace minimal 2 karakter';
    if (name.length > NewWorkspacePage.maxNameLength) {
      return 'Nama workspace maksimal ${NewWorkspacePage.maxNameLength} karakter';
    }
    if (context.read<ProjectProvider>().isWorkspaceNameTaken(name)) {
      return 'Workspace "$name" sudah ada';
    }
    return null;
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate() || _loading) return;

    setState(() => _loading = true);
    try {
      final workspace = await context.read<ProjectProvider>().addWorkspace(
        name: _nameController.text,
        description: _descController.text,
        creatorId: context.read<SessionProvider>().currentUser.id,
      );
      if (!mounted) return;
      setState(() {
        _saved = true;
        _loading = false;
      });

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Workspace "${workspace.name}" berhasil dibuat'),
          ),
        );
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Gagal membuat workspace: $e')),
        );
    }
  }

  Future<void> _confirmDiscard() async {
    final discard = await confirmDiscardChanges(
      context,
      message: 'Isian workspace baru belum disimpan.',
    );
    if (discard && mounted) {
      setState(() => _saved = true); // lepas kunci PopScope
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isDirty && !_loading,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_loading) _confirmDiscard();
      },
      child: AppBackground(
        child: Column(
          children: [
            GradientHeader(
              title: 'Workspace Baru',
              showBack: true,
              onBack: _loading ? null : () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                  children: [
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Nama Workspace',
                            style: AppTextStyles.label,
                          ),
                          const SizedBox(height: 10),
                          AppTextField(
                            controller: _nameController,
                            hint: 'Contoh: 4am Cays',
                            textInputAction: TextInputAction.next,
                            validator: _validateName,
                          ),
                          const SizedBox(height: 12),
                          AppTextField(
                            controller: _descController,
                            hint: 'Deskripsi (contoh: Cuci Sepatu)',
                            textInputAction: TextInputAction.done,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Align(
                      alignment: Alignment.centerRight,
                      child: GradientButton(
                        label: 'Buat',
                        isLoading: _loading,
                        onPressed:
                            _nameController.text.trim().isEmpty || _loading
                            ? null
                            : _submit,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
