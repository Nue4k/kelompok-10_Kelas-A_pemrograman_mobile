import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:creaflow/data/models/activity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Activity serialization & isReadBy', () {
    test('round-trip toMap and fromMap', () {
      final createdAt = DateTime(2026, 5, 3, 8, 45);
      final activity = Activity(
        id: 'a-1',
        type: ActivityType.submissionSent,
        actorId: 'u-zilfany',
        subject: 'Preview 01',
        createdAt: createdAt,
        taskId: 't-1',
        workspaceId: 'ws-rice',
        readBy: const ['u-pm'],
        visibleTo: const ['u-pm', 'u-zilfany'],
      );

      final map = activity.toMap();
      final decoded = Activity.fromMap(activity.id, map);

      expect(decoded.id, activity.id);
      expect(decoded.type, ActivityType.submissionSent);
      expect(decoded.actorId, activity.actorId);
      expect(decoded.subject, activity.subject);
      expect(decoded.createdAt, createdAt);
      expect(decoded.taskId, 't-1');
      expect(decoded.workspaceId, 'ws-rice');
      expect(decoded.readBy, ['u-pm']);
      expect(decoded.visibleTo, ['u-pm', 'u-zilfany']);
      expect(decoded.isReadBy('u-pm'), isTrue);
      expect(decoded.isReadBy('u-zilfany'), isFalse);
    });

    test('isReadBy returns true when legacy isRead flag is true', () {
      final legacy = Activity.fromMap('a-legacy', {
        'type': 'taskCreated',
        'actorId': 'u-pm',
        'subject': 'Tugas Lama',
        'createdAt': Timestamp.fromDate(DateTime(2026, 5, 1)),
        'isRead': true,
      });

      expect(legacy.isReadBy('u-zilfany'), isTrue);
      expect(legacy.isReadBy('u-pm'), isTrue);
    });

    test('fromMap uses defaults on missing or unknown values', () {
      final created = DateTime(2026, 5, 5, 10, 0);
      final decoded = Activity.fromMap('a-default', {
        'type': 'unknownType',
        'createdAt': created.toIso8601String(),
      });

      expect(decoded.type, ActivityType.taskCreated);
      expect(decoded.actorId, '');
      expect(decoded.subject, '');
      expect(decoded.createdAt, created);
      expect(decoded.readBy, isEmpty);
      expect(decoded.visibleTo, ['all']);
    });

    test('copyWith updates read state and visibility', () {
      final original = Activity(
        id: 'a-2',
        type: ActivityType.workspaceCreated,
        actorId: 'u-pm',
        subject: 'Kopi Senja',
        createdAt: DateTime(2026, 5, 6),
      );

      final updated = original.copyWith(
        isRead: true,
        readBy: const ['u-pm', 'u-zilfany'],
        visibleTo: const ['u-pm'],
      );

      expect(updated.id, original.id);
      expect(updated.isRead, isTrue);
      expect(updated.readBy, ['u-pm', 'u-zilfany']);
      expect(updated.visibleTo, ['u-pm']);
      expect(updated.isReadBy('u-tyas'), isTrue);
    });
  });
}
