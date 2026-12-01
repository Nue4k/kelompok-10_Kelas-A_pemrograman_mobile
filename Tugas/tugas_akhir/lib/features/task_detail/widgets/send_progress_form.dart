import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/links.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/gradient_button.dart';

/// Bottom sheet "Kirim Pembaruan" untuk anggota tim.
/// [onSend] dipanggil dengan judul & tautan yang sudah valid,
/// lalu sheet otomatis tertutup.
Future<void> showSendProgressSheet(
  BuildContext context, {
  required int nextNumber,
  required void Function(String title, String link) onSend,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: Colors.white,
    builder: (sheetContext) => Padding(
      // Naik mengikuti keyboard.
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: SendProgressForm(
            nextNumber: nextNumber,
            onSend: (title, link) {
              onSend(title, link);
              Navigator.of(sheetContext).pop();
            },
          ),
        ),
      ),
    ),
  );
}

/// Form judul + tautan hasil kerja.
class SendProgressForm extends StatefulWidget {
  const SendProgressForm({
    super.key,
    required this.onSend,
    required this.nextNumber,
  });

  final void Function(String title, String link) onSend;

  /// Nomor preview berikutnya, untuk contoh judul ("Preview 03").
  final int nextNumber;

  @override
  State<SendProgressForm> createState() => _SendProgressFormState();
}

class _SendProgressFormState extends State<SendProgressForm> {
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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Kirim Pembaruan',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Kirim hasil kerja terbaru untuk ditinjau Project Manager.',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          AppTextField(
            controller: _titleController,
            hint: 'Judul (contoh: Preview $number)',
            textInputAction: TextInputAction.next,
            validator: (v) =>
                (v?.trim() ?? '').isEmpty ? 'Judul wajib diisi' : null,
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: _linkController,
            hint: 'Tautan (https://docs.google.com/...)',
            keyboardType: TextInputType.url,
            textInputAction: TextInputAction.done,
            suffixIcon: const Icon(
              Icons.link_rounded,
              color: AppColors.textHint,
            ),
            validator: (v) {
              final link = v?.trim() ?? '';
              if (link.isEmpty) return 'Tautan wajib diisi';
              if (!isValidLink(link)) {
                return 'Tautan harus diawali http:// atau https://';
              }
              return null;
            },
          ),
          const SizedBox(height: 20),
          GradientButton(label: 'Kirim', onPressed: _submit, expanded: true),
        ],
      ),
    );
  }
}
