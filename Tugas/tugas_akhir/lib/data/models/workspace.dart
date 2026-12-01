import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Workspace = klien milik agensi. Satu workspace berisi banyak tugas.
class Workspace {
  const Workspace({
    required this.id,
    required this.name,
    this.description = '',
    this.accentIndex = 0,
    Color? accent,
    required this.createdAt,
  }) : _accent = accent;

  final String id;
  final String name;
  final String description;
  final int accentIndex;
  final Color? _accent;

  /// Warna garis aksen di kartu workspace.
  Color get accent =>
      _accent ??
      AppColors.workspaceAccents[accentIndex % AppColors.workspaceAccents.length];

  final DateTime createdAt;

  factory Workspace.fromMap(String id, Map<String, dynamic> map) {
    final rawIndex = (map['accentIndex'] as num?)?.toInt() ?? 0;
    final rawCreated = map['createdAt'];
    final createdAt = switch (rawCreated) {
      Timestamp t => t.toDate(),
      DateTime d => d,
      String s => DateTime.tryParse(s) ?? DateTime.now(),
      _ => DateTime.now(),
    };
    return Workspace(
      id: id,
      name: (map['name'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      accentIndex: rawIndex.abs(),
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'description': description,
    'accentIndex': accentIndex,
    'createdAt': Timestamp.fromDate(createdAt),
  };
}
