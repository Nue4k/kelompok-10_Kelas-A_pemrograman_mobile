import 'package:cloud_firestore/cloud_firestore.dart';

enum ReviewStatus {
  pending('Menunggu Tinjauan'),
  revision('Revisi'),
  approved('Disetujui');

  const ReviewStatus(this.label);
  final String label;

  static ReviewStatus fromName(String? name) => ReviewStatus.values.firstWhere(
    (e) => e.name == name,
    orElse: () => ReviewStatus.pending,
  );
}

DateTime? _parseNullableDateTime(dynamic raw) => switch (raw) {
  Timestamp t => t.toDate(),
  DateTime d => d,
  String s => DateTime.tryParse(s),
  _ => null,
};

/// Progres yang dikirim anggota tim (judul + tautan hasil kerja),
/// beserta tinjauan dari Project Manager.
class Submission {
  const Submission({
    required this.id,
    required this.taskId,
    required this.authorId,
    required this.title,
    required this.link,
    required this.createdAt,
    this.reviewStatus = ReviewStatus.pending,
    this.reviewerId,
    this.reviewMessage,
    this.reviewedAt,
  });

  final String id;
  final String taskId;
  final String authorId;
  final String title;
  final String link;
  final DateTime createdAt;

  final ReviewStatus reviewStatus;
  final String? reviewerId;
  final String? reviewMessage;
  final DateTime? reviewedAt;

  bool get isReviewed => reviewStatus != ReviewStatus.pending;

  factory Submission.fromMap(String id, Map<String, dynamic> map) {
    return Submission(
      id: id,
      taskId: (map['taskId'] as String?) ?? '',
      authorId: (map['authorId'] as String?) ?? '',
      title: (map['title'] as String?) ?? '',
      link: (map['link'] as String?) ?? '',
      createdAt: _parseNullableDateTime(map['createdAt']) ?? DateTime.now(),
      reviewStatus: ReviewStatus.fromName(map['reviewStatus'] as String?),
      reviewerId: map['reviewerId'] as String?,
      reviewMessage: map['reviewMessage'] as String?,
      reviewedAt: _parseNullableDateTime(map['reviewedAt']),
    );
  }

  Map<String, dynamic> toMap({List<String> involvedIds = const []}) => {
    'taskId': taskId,
    'authorId': authorId,
    'title': title,
    'link': link,
    'createdAt': Timestamp.fromDate(createdAt),
    'reviewStatus': reviewStatus.name,
    'reviewerId': reviewerId,
    'reviewMessage': reviewMessage,
    'reviewedAt': reviewedAt == null ? null : Timestamp.fromDate(reviewedAt!),
    'involvedIds': involvedIds,
  };

  Submission copyWith({
    ReviewStatus? reviewStatus,
    String? reviewerId,
    String? reviewMessage,
    DateTime? reviewedAt,
  }) {
    return Submission(
      id: id,
      taskId: taskId,
      authorId: authorId,
      title: title,
      link: link,
      createdAt: createdAt,
      reviewStatus: reviewStatus ?? this.reviewStatus,
      reviewerId: reviewerId ?? this.reviewerId,
      reviewMessage: reviewMessage ?? this.reviewMessage,
      reviewedAt: reviewedAt ?? this.reviewedAt,
    );
  }
}
