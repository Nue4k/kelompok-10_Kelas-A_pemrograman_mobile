import 'package:flutter/material.dart';

import '../../shared/widgets/placeholder_page.dart';

/// Daftar workspace (klien). Akan diisi pada tahap feature/workspace.
class WorkspaceListPage extends StatelessWidget {
  const WorkspaceListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderPage(title: 'Workspace', icon: Icons.work_rounded);
  }
}
