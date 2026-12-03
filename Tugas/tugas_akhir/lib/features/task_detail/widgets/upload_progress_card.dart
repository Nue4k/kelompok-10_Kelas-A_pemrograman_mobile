import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/links.dart';
import '../../../data/models/models.dart';
import 'progress_cards.dart';

/// Kartu "Unggah Pembaruan" untuk anggota tim (tampil langsung di halaman):
/// identitas pengirim, isian Judul & Tautan, lalu tombol "Kirim".
class UploadProgressCard extends StatefulWidget {
  const UploadProgressCard({
    super.key,
    required this.user,
    required this.nextNumber,
    required this.onSend,
    this.isSending = false,
  });

  final AppUser user;

  /// Nomor preview berikutnya, untuk contoh judul ("Preview 02").
  final int nextNumber;

  /// Dipanggil dengan judul & tautan yang sudah valid.
  final void Function(String title, String link) onSend;
  final bool isSending;

  @override
  State<UploadProgressCard> createState() => _UploadProgressCardState();
}

class _UploadProgressCardState extends State<UploadProgressCard> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _linkController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _linkController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    widget.onSend(_titleController.text, _linkController.text);
  }

  @override
  Widget build(BuildContext context) {
    final number = widget.nextNumber.toString().padLeft(2, '0');
    return Form(
      key: _formKey,
      child: ProgressCardFrame(
        user: widget.user,
        time: DateTime.now(),
        highlighted: true,
        children: [
          LabeledValue(
            label: 'Judul',
            child: _CompactField(
              controller: _titleController,
              hint: 'Preview $number',
              textInputAction: TextInputAction.next,
              validator: (v) =>
                  (v?.trim() ?? '').isEmpty ? 'Judul wajib diisi' : null,
            ),
          ),
          LabeledValue(
            label: 'Tautan',
            child: _CompactField(
              controller: _linkController,
              hint: 'https://docs.google.com/...',
              keyboardType: TextInputType.url,
              textInputAction: TextInputAction.done,
              prefixIcon: const Icon(
                Icons.description_rounded,
                size: 16,
                color: AppColors.primary,
              ),
              validator: (v) {
                final link = v?.trim() ?? '';
                if (link.isEmpty) return 'Tautan wajib diisi';
                if (!isValidLink(link)) {
                  return 'Harus diawali http:// atau https://';
                }
                return null;
              },
            ),
          ),
          const SizedBox(height: 8),
          WideButton(
            label: 'Kirim',
            icon: Icons.send_outlined,
            isLoading: widget.isSending,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}

/// Isian kecil bergaris tipis, serasi dengan kotak nilai di kartu progres.
class _CompactField extends StatelessWidget {
  const _CompactField({
    required this.controller,
    required this.hint,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.prefixIcon,
  });

  final TextEditingController controller;
  final String hint;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Widget? prefixIcon;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(6),
      borderSide: BorderSide(color: color),
    );
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      style: const TextStyle(fontSize: 12),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 12, color: AppColors.textHint),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
        prefixIcon: prefixIcon,
        prefixIconConstraints: const BoxConstraints(minWidth: 28),
        errorStyle: const TextStyle(fontSize: 10.5),
        border: border(AppColors.border),
        enabledBorder: border(AppColors.border),
        focusedBorder: border(AppColors.primary),
        errorBorder: border(AppColors.danger),
        focusedErrorBorder: border(AppColors.danger),
      ),
    );
  }
}
