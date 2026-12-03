import 'package:creaflow/data/models/submission.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Submission serialization & helpers', () {
    test('round-trip pending submission with null review fields', () {
      final createdAt = DateTime(2026, 5, 2, 11, 15);
      final sub = Submission(
        id: 's-pending',
        taskId: 't-1',
        authorId: 'u-zilfany',
        title: 'Preview 01',
        link: 'https://example.com/1',
        createdAt: createdAt,
      );

      final map = sub.toMap(involvedIds: ['u-zilfany', 'u-tyas']);
      expect(map['involvedIds'], ['u-zilfany', 'u-tyas']);
      expect(map['reviewedAt'], isNull);

      final decoded = Submission.fromMap(sub.id, map);
      expect(decoded.id, sub.id);
      expect(decoded.taskId, sub.taskId);
      expect(decoded.authorId, sub.authorId);
      expect(decoded.title, sub.title);
      expect(decoded.link, sub.link);
      expect(decoded.createdAt, createdAt);
      expect(decoded.reviewStatus, ReviewStatus.pending);
      expect(decoded.isReviewed, isFalse);
      expect(decoded.reviewerId, isNull);
      expect(decoded.reviewMessage, isNull);
      expect(decoded.reviewedAt, isNull);
    });

    test('round-trip reviewed submission preserves review metadata', () {
      final createdAt = DateTime(2026, 5, 2, 11, 15);
      final reviewedAt = DateTime(2026, 5, 2, 13, 0);
      final sub = Submission(
        id: 's-done',
        taskId: 't-1',
        authorId: 'u-zilfany',
        title: 'Preview 02',
        link: 'https://example.com/2',
        createdAt: createdAt,
        reviewStatus: ReviewStatus.approved,
        reviewerId: 'u-pm',
        reviewMessage: 'Sudah mantap',
        reviewedAt: reviewedAt,
      );

      final map = sub.toMap();
      final decoded = Submission.fromMap(sub.id, map);

      expect(decoded.reviewStatus, ReviewStatus.approved);
      expect(decoded.isReviewed, isTrue);
      expect(decoded.reviewerId, 'u-pm');
      expect(decoded.reviewMessage, 'Sudah mantap');
      expect(decoded.reviewedAt, reviewedAt);
    });

    test('fromMap handles unknown reviewStatus and ISO date strings', () {
      final created = DateTime(2026, 5, 4, 9, 0);
      final reviewed = DateTime(2026, 5, 4, 12, 0);
      final decoded = Submission.fromMap('s-iso', {
        'createdAt': created.toIso8601String(),
        'reviewedAt': reviewed.toIso8601String(),
        'reviewStatus': 'invalid',
      });

      expect(decoded.reviewStatus, ReviewStatus.pending);
      expect(decoded.createdAt, created);
      expect(decoded.reviewedAt, reviewed);
    });

    test('copyWith updates review metadata without changing author or task', () {
      final createdAt = DateTime(2026, 5, 2, 11, 15);
      final reviewedAt = DateTime(2026, 5, 2, 14, 0);
      final pending = Submission(
        id: 's-1',
        taskId: 't-1',
        authorId: 'u-zilfany',
        title: 'Preview 01',
        link: 'https://example.com/1',
        createdAt: createdAt,
      );

      final revised = pending.copyWith(
        reviewStatus: ReviewStatus.revision,
        reviewerId: 'u-pm',
        reviewMessage: 'Perbaiki kontras',
        reviewedAt: reviewedAt,
      );

      expect(revised.id, 's-1');
      expect(revised.taskId, 't-1');
      expect(revised.authorId, 'u-zilfany');
      expect(revised.reviewStatus, ReviewStatus.revision);
      expect(revised.isReviewed, isTrue);
      expect(revised.reviewerId, 'u-pm');
      expect(revised.reviewMessage, 'Perbaiki kontras');
      expect(revised.reviewedAt, reviewedAt);
    });
  });
}
