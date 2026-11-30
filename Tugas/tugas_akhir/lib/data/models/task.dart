enum TaskStatus {
  draft('Draf'),
  inProgress('Dikerjakan'),
  review('Review'),
  done('Selesai'),
  cancelled('Batal');

  const TaskStatus(this.label);
  final String label;

  /// Tugas yang masih berjalan (belum selesai / batal).
  bool get isActive => this == draft || this == inProgress || this == review;
}

enum TaskPriority {
  low('Rendah'),
  medium('Sedang'),
  high('Tinggi');

  const TaskPriority(this.label);
  final String label;
}

class Task {
  const Task({
    required this.id,
    required this.workspaceId,
    required this.title,
    this.description = '',
    required this.category,
    required this.startDate,
    required this.deadline,
    this.priority = TaskPriority.medium,
    this.status = TaskStatus.inProgress,
    this.assigneeIds = const [],
    this.memberIds = const [],
    this.progress = 0,
  });

  final String id;
  final String workspaceId;
  final String title;
  final String description;

  /// Jenis pekerjaan, misalnya "Desain Logo" atau "Design".
  final String category;
  final DateTime startDate;

  /// Tenggat waktu (tanggal + jam).
  final DateTime deadline;
  final TaskPriority priority;
  final TaskStatus status;

  /// Penanggung jawab tugas.
  final List<String> assigneeIds;

  /// Anggota tim lain yang terlibat.
  final List<String> memberIds;

  /// 0.0 - 1.0
  final double progress;

  bool get isOverdue => status.isActive && deadline.isBefore(DateTime.now());

  /// Semua orang yang terlibat (penanggung jawab + tim), tanpa duplikat.
  List<String> get involvedUserIds => {...assigneeIds, ...memberIds}.toList();

  Task copyWith({
    String? title,
    String? description,
    String? category,
    DateTime? startDate,
    DateTime? deadline,
    TaskPriority? priority,
    TaskStatus? status,
    List<String>? assigneeIds,
    List<String>? memberIds,
    double? progress,
  }) {
    return Task(
      id: id,
      workspaceId: workspaceId,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      startDate: startDate ?? this.startDate,
      deadline: deadline ?? this.deadline,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      assigneeIds: assigneeIds ?? this.assigneeIds,
      memberIds: memberIds ?? this.memberIds,
      progress: progress ?? this.progress,
    );
  }
}
