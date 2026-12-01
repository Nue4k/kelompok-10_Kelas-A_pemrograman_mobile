import 'package:creaflow/data/models/agency.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Agency serialization & helpers', () {
    test('round-trip toMap and fromMap', () {
      const agency = Agency(
        id: 'ag-1',
        name: 'Rice Project',
        tagline: 'Agensi Kreatif',
        joinCode: 'RICE-7K2Q',
        description: 'Agensi branding dan desain visual',
        ownerId: 'u-pm',
      );

      final map = agency.toMap();
      final decoded = Agency.fromMap(agency.id, map);

      expect(decoded.id, agency.id);
      expect(decoded.name, agency.name);
      expect(decoded.tagline, agency.tagline);
      expect(decoded.joinCode, agency.joinCode);
      expect(decoded.description, agency.description);
      expect(decoded.ownerId, agency.ownerId);
    });

    test('fromMap uses defaults when fields are missing', () {
      final decoded = Agency.fromMap('ag-empty', const {});

      expect(decoded.id, 'ag-empty');
      expect(decoded.name, '');
      expect(decoded.tagline, 'Agensi Kreatif');
      expect(decoded.joinCode, '');
      expect(decoded.description, '');
      expect(decoded.ownerId, '');
    });

    test('copyWith updates selected fields and keeps id', () {
      const agency = Agency(
        id: 'ag-1',
        name: 'Rice Project',
        tagline: 'Agensi Kreatif',
        joinCode: 'RICE-7K2Q',
        description: 'Lama',
        ownerId: 'u-pm',
      );

      final updated = agency.copyWith(
        name: 'Rice Studio',
        description: 'Baru',
      );

      expect(updated.id, 'ag-1');
      expect(updated.name, 'Rice Studio');
      expect(updated.tagline, 'Agensi Kreatif');
      expect(updated.joinCode, 'RICE-7K2Q');
      expect(updated.description, 'Baru');
      expect(updated.ownerId, 'u-pm');
    });
  });
}
