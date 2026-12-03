import 'package:creaflow/data/models/app_user.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppUser serialization & helpers', () {
    test('round-trip PM preserves role and all fields', () {
      const pm = AppUser(
        id: 'u-pm',
        name: 'Nadia Prameswari',
        role: UserRole.projectManager,
        jobTitle: 'Project Manager',
        email: 'nadia@riceproject.id',
        phone: '081234567890',
        agencyId: 'ag-1',
      );

      final map = pm.toMap();
      expect(map['role'], 'pm');

      final decoded = AppUser.fromMap(pm.id, map);
      expect(decoded.id, pm.id);
      expect(decoded.name, pm.name);
      expect(decoded.role, UserRole.projectManager);
      expect(decoded.isProjectManager, isTrue);
      expect(decoded.jobTitle, pm.jobTitle);
      expect(decoded.email, pm.email);
      expect(decoded.phone, pm.phone);
      expect(decoded.agencyId, pm.agencyId);
    });

    test('round-trip Member preserves role and defaults', () {
      const member = AppUser(
        id: 'u-zilfany',
        name: 'Zilfany',
        role: UserRole.member,
        jobTitle: 'Desainer Grafis',
        email: 'zilfany@riceproject.id',
        phone: '081234567891',
        agencyId: 'ag-1',
      );

      final map = member.toMap();
      expect(map['role'], 'member');

      final decoded = AppUser.fromMap(member.id, map);
      expect(decoded.id, member.id);
      expect(decoded.name, member.name);
      expect(decoded.role, UserRole.member);
      expect(decoded.isProjectManager, isFalse);
      expect(decoded.jobTitle, member.jobTitle);
      expect(decoded.email, member.email);
      expect(decoded.phone, member.phone);
      expect(decoded.agencyId, member.agencyId);
    });

    test('fromMap falls back cleanly on unknown or missing values', () {
      final decoded = AppUser.fromMap('u-x', const {});
      expect(decoded.id, 'u-x');
      expect(decoded.name, '');
      expect(decoded.role, UserRole.member);
      expect(decoded.jobTitle, '');
      expect(decoded.email, '');
      expect(decoded.phone, '');
      expect(decoded.agencyId, '');
      expect(UserRole.fromValue('projectManager'), UserRole.projectManager);
      expect(UserRole.fromValue('unknown'), UserRole.member);
    });

    test('firstName and initials format names properly', () {
      const multi = AppUser(
        id: 'u-1',
        name: 'Nadia Prameswari',
        role: UserRole.projectManager,
      );
      const single = AppUser(
        id: 'u-2',
        name: 'Tyas',
        role: UserRole.member,
      );
      const empty = AppUser(
        id: 'u-3',
        name: '   ',
        role: UserRole.member,
      );

      expect(multi.firstName, 'Nadia');
      expect(multi.initials, 'NP');

      expect(single.firstName, 'Tyas');
      expect(single.initials, 'T');

      expect(empty.firstName, 'User');
      expect(empty.initials, '?');
    });

    test('copyWith updates selected fields and keeps id', () {
      const original = AppUser(
        id: 'u-1',
        name: 'Tyas',
        role: UserRole.member,
        jobTitle: 'Ilustrator',
        agencyId: 'ag-1',
      );

      final updated = original.copyWith(
        name: 'Tyas Putri',
        role: UserRole.projectManager,
      );

      expect(updated.id, 'u-1');
      expect(updated.name, 'Tyas Putri');
      expect(updated.role, UserRole.projectManager);
      expect(updated.jobTitle, 'Ilustrator');
      expect(updated.agencyId, 'ag-1');
    });
  });
}
