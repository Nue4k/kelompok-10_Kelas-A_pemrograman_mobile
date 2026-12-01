import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:creaflow/data/models/task.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Task serialization & helpers', () {
    test('round-trip toMap and fromMap preserves enums, dates, and involvedIds', () {
      final startDate = DateTime(2026, 5, 1, 9, 0);
      final deadline = DateTime(2026, 5, 10, 17, 0);
      final task = Task(
        id: 't-1',
        workspaceId: 'ws-rice',
        title: 'Pamflet Idul Fitri',
        description: 'Buat 15 feeds',
        category: 'Design',
        startDate: startDate,
        deadline: deadline,
        priority: TaskPriority.high,
        status: TaskStatus.review,
        assigneeIds: const ['u-zilfany'],
        memberIds: const ['u-zilfany', 'u-tyas'],
        stage: TaskStage.review,
      );

      final map = task.toMap();
      expect(map['startDate'], isA<Timestamp>());
      expect(map['deadline'], isA<Timestamp>());
      expect(map['involvedIds'], ['u-zilfany', 'u-tyas']);

      final decoded = Task.fromMap(task.id, map);
      expect(decoded.id, task.id);
      expect(decoded.workspaceId, task.workspaceId);
      expect(decoded.title, task.title);
      expect(decoded.description, task.description);
      expect(decoded.category, task.category);
      expect(decoded.startDate, startDate);
      expect(decoded.deadline, deadline);
      expect(decoded.priority, TaskPriority.high);
      expect(decoded.status, TaskStatus.review);
      expect(decoded.assigneeIds, ['u-zilfany']);
      expect(decoded.memberIds, ['u-zilfany', 'u-tyas']);
      expect(decoded.stage, TaskStage.review);
      expect(decoded.progress, 0.75);
    });

    test('fromMap falls back cleanly on missing or unknown values', () {
      final start = DateTime(2026, 5, 1);
      final end = DateTime(2026, 5, 2);
      final decoded = Task.fromMap('t-fallback', {
        'startDate': start.toIso8601String(),
        'deadline': end,
        'priority': 'unknown',
        'status': 'unknown',
        'stage': 'unknown',
      });

      expect(decoded.id, 't-fallback');
      expect(decoded.workspaceId, '');
      expect(decoded.title, '');
      expect(decoded.category, 'Umum');
      expect(decoded.startDate, start);
      expect(decoded.deadline, end);
      expect(decoded.priority, TaskPriority.medium);
      expect(decoded.status, TaskStatus.inProgress);
      expect(decoded.stage, TaskStage.brief);
      expect(decoded.progress, 0.25);
    });

    test('TaskStage.atLeast never downgrades and TaskStatus.isActive checks active states', () {
      expect(TaskStage.review.atLeast(TaskStage.design), TaskStage.review);
      expect(TaskStage.brief.atLeast(TaskStage.design), TaskStage.design);

      expect(TaskStatus.draft.isActive, isTrue);
      expect(TaskStatus.inProgress.isActive, isTrue);
      expect(TaskStatus.review.isActive, isTrue);
      expect(TaskStatus.done.isActive, isFalse);
      expect(TaskStatus.cancelled.isActive, isFalse);
    });

    test('isOverdue and copyWith behave consistently', () {
      final past = DateTime.now().subtract(const Duration(days: 1));
      final future = DateTime.now().add(const Duration(days: 1));
      final base = Task(
        id: 't-2',
        workspaceId: 'ws-rice',
        title: 'Logo',
        category: 'Desain Logo',
        startDate: past.subtract(const Duration(days: 2)),
        deadline: past,
        status: TaskStatus.inProgress,
      );

      expect(base.isOverdue, isTrue);
      expect(base.copyWith(status: TaskStatus.done).isOverdue, isFalse);
      expect(base.copyWith(status: TaskStatus.cancelled).isOverdue, isFalse);
      expect(base.copyWith(deadline: future).isOverdue, isFalse);

      final updated = base.copyWith(title: 'Logo Baru', stage: TaskStage.done);
      expect(updated.id, base.id);
      expect(updated.workspaceId, base.workspaceId);
      expect(updated.title, 'Logo Baru');
      expect(updated.progress, 1);
    });
  });
}
