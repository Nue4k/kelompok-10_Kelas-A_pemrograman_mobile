import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:creaflow/core/theme/app_colors.dart';
import 'package:creaflow/data/models/workspace.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Workspace serialization & helpers', () {
    test('round-trip toMap and fromMap', () {
      final createdAt = DateTime(2026, 4, 15, 10, 30);
      final workspace = Workspace(
        id: 'ws-rice',
        name: 'Rice Project',
        description: 'Agensi kreatif',
        accentIndex: 2,
        createdAt: createdAt,
      );

      final map = workspace.toMap();
      expect(map['createdAt'], isA<Timestamp>());

      final decoded = Workspace.fromMap(workspace.id, map);
      expect(decoded.id, workspace.id);
      expect(decoded.name, workspace.name);
      expect(decoded.description, workspace.description);
      expect(decoded.accentIndex, 2);
      expect(decoded.createdAt, createdAt);
      expect(decoded.accent, AppColors.workspaceAccents[2]);
    });

    test('fromMap parses DateTime, ISO String, and normalizes negative accentIndex', () {
      final iso = DateTime(2026, 6, 1, 8, 0);
      final fromIso = Workspace.fromMap('ws-iso', {
        'name': 'Kopi Senja',
        'accentIndex': -3,
        'createdAt': iso.toIso8601String(),
      });
      expect(fromIso.accentIndex, 3);
      expect(fromIso.createdAt, iso);

      final fromDate = Workspace.fromMap('ws-dt', {
        'createdAt': iso,
      });
      expect(fromDate.name, '');
      expect(fromDate.description, '');
      expect(fromDate.accentIndex, 0);
      expect(fromDate.createdAt, iso);
    });

    test('accent returns custom color when provided or cycles palette', () {
      const customColor = Color(0xFF123456);
      final withCustom = Workspace(
        id: 'ws-1',
        name: 'Custom',
        accentIndex: 0,
        accent: customColor,
        createdAt: DateTime(2026, 1, 1),
      );
      expect(withCustom.accent, customColor);

      final wrappedIndex = Workspace(
        id: 'ws-2',
        name: 'Wrapped',
        accentIndex: AppColors.workspaceAccents.length + 1,
        createdAt: DateTime(2026, 1, 1),
      );
      expect(wrappedIndex.accent, AppColors.workspaceAccents[1]);
    });
  });
}
