import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Input teks bergaris tepi tosca, dipakai di semua form.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    this.controller,
    required this.hint,
    this.maxLines = 1,
    this.keyboardType,
    this.textInputAction,
    this.validator,
    this.readOnly = false,
    this.onTap,
    this.suffixIcon,
    this.textAlign = TextAlign.start,
  });

  final TextEditingController? controller;
  final String hint;
  final int maxLines;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final FormFieldValidator<String>? validator;
  final bool readOnly;
  final VoidCallback? onTap;
  final Widget? suffixIcon;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      validator: validator,
      readOnly: readOnly,
      onTap: onTap,
      textAlign: textAlign,
      style: AppTextStyles.body,
      decoration: InputDecoration(hintText: hint, suffixIcon: suffixIcon),
    );
  }
}
