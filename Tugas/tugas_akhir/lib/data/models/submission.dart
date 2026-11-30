enum ReviewStatus {
  pending('Menunggu Tinjauan'),
  revision('Revisi'),
  approved('Disetujui');

  const ReviewStatus(this.label);
  final String label;
}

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
