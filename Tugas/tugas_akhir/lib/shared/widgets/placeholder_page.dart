import 'package:flutter/material.dart';

import 'app_background.dart';
import 'empty_state.dart';
import 'gradient_header.dart';

/// Halaman sementara untuk fitur yang belum dikerjakan.
class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({
    super.key,
    required this.title,
    required this.icon,
    this.variant = HeaderVariant.teal,
  });

  final String title;
  final IconData icon;
  final HeaderVariant variant;

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: Column(
        children: [
          GradientHeader(title: title, variant: variant),
          Expanded(
            child: EmptyState(
              icon: icon,
              message: 'Halaman $title sedang dalam pengembangan.',
            ),
          ),
        ],
      ),
    );
  }
}
