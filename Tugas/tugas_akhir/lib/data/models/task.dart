import 'package:cloud_firestore/cloud_firestore.dart';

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

  static TaskStatus fromName(String? name) => TaskStatus.values.firstWhere(
    (e) => e.name == name,
    orElse: () => TaskStatus.inProgress,
  );
}

enum TaskPriority {
  low('Rendah'),
  medium('Sedang'),
  high('Tinggi');

  const TaskPriority(this.label);
  final String label;

  static TaskPriority fromName(String? name) => TaskPriority.values.firstWhere(
    (e) => e.name == name,
    orElse: () => TaskPriority.medium,
  );
}

/// Tahap pengerjaan tugas. Progres mengikuti tahap, tidak diisi manual,
/// dan tahap hanya bisa naik (tidak pernah turun).
enum TaskStage {
  /// PM membuat tugas.
  brief('Brief', 0.25),

  /// Tim mengirim preview pertama.
  design('Design', 0.5),

  /// PM memberi tinjauan (revisi).
  review('Review', 0.75),

  /// PM menyetujui hasil akhir.
  done('Selesai', 1);

  const TaskStage(this.label, this.progress);
  final String label;
  final double progress;

  /// Tahap tertinggi antara ini dan [other].
  TaskStage atLeast(TaskStage other) => index >= other.index ? this : other;

  static TaskStage fromName(String? name) => TaskStage.values.firstWhere(
    (e) => e.name == name,
    orElse: () => TaskStage.brief,
  );
}

DateTime _parseDateTime(dynamic raw) => switch (raw) {
  Timestamp t => t.toDate(),
  DateTime d => d,
  String s => DateTime.tryParse(s) ?? DateTime.now(),
  _ => DateTime.now(),
};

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
    this.stage = TaskStage.brief,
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

  final TaskStage stage;

  /// 0.25 / 0.5 / 0.75 / 1.0, mengikuti [stage].
  double get progress => stage.progress;

  bool get isOverdue => status.isActive && deadline.isBefore(DateTime.now());

  /// Semua orang yang terlibat (penanggung jawab + tim), tanpa duplikat.
  List<String> get involvedUserIds => {...assigneeIds, ...memberIds}.toList();

  factory Task.fromMap(String id, Map<String, dynamic> map) {
    return Task(
      id: id,
      workspaceId: (map['workspaceId'] as String?) ?? '',
      title: (map['title'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      category: (map['category'] as String?) ?? 'Umum',
      startDate: _parseDateTime(map['startDate']),
      deadline: _parseDateTime(map['deadline']),
      priority: TaskPriority.fromName(map['priority'] as String?),
      status: TaskStatus.fromName(map['status'] as String?),
      assigneeIds: List<String>.from(map['assigneeIds'] as List? ?? const []),
      memberIds: List<String>.from(map['memberIds'] as List? ?? const []),
      stage: TaskStage.fromName(map['stage'] as String?),
    );
  }

  Map<String, dynamic> toMap() => {
    'workspaceId': workspaceId,
    'title': title,
    'description': description,
    'category': category,
    'startDate': Timestamp.fromDate(startDate),
    'deadline': Timestamp.fromDate(deadline),
    'priority': priority.name,
    'status': status.name,
    'assigneeIds': assigneeIds,
    'memberIds': memberIds,
    'involvedIds': involvedUserIds,
    'stage': stage.name,
  };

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
    TaskStage? stage,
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
      stage: stage ?? this.stage,
    );
  }
}
