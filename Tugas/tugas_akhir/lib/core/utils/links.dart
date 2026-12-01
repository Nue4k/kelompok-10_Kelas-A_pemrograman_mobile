import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// true jika [value] adalah tautan http/https yang valid.
bool isValidLink(String value) {
  final uri = Uri.tryParse(value.trim());
  return uri != null &&
      (uri.scheme == 'http' || uri.scheme == 'https') &&
      uri.host.isNotEmpty;
}

/// Buka tautan di aplikasi luar (browser / Google Docs).
/// Menampilkan snackbar jika gagal.
Future<void> openLink(BuildContext context, String url) async {
  var ok = false;
  final uri = Uri.tryParse(url.trim());
  if (uri != null && isValidLink(url)) {
    try {
      ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      ok = false;
    }
  }
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Tautan tidak dapat dibuka')),
      );
  }
}
