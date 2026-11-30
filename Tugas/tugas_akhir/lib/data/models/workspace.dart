import 'package:flutter/material.dart';

/// Workspace = klien milik agensi. Satu workspace berisi banyak tugas.
class Workspace {
  const Workspace({
    required this.id,
    required this.name,
    this.description = '',
    required this.accent,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String description;

  /// Warna garis aksen di kartu workspace.
  final Color accent;
  final DateTime createdAt;
}
