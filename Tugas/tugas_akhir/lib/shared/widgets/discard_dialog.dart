import 'package:flutter/material.dart';

/// Dialog konfirmasi saat keluar dari form yang belum disimpan.
/// Mengembalikan true jika pengguna memilih "Buang".
Future<bool> confirmDiscardChanges(
  BuildContext context, {
  String message = 'Isian belum disimpan.',
}) async {
  final discard = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Buang perubahan?'),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Lanjut mengisi'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Buang'),
        ),
      ],
    ),
  );
  return discard ?? false;
}
