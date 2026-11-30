import 'package:flutter/material.dart';

import '../../shared/widgets/gradient_header.dart';
import '../../shared/widgets/placeholder_page.dart';

/// Beranda. Akan diisi pada tahap feature/home.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderPage(
      title: 'Beranda',
      icon: Icons.home_rounded,
      variant: HeaderVariant.sky,
    );
  }
}
