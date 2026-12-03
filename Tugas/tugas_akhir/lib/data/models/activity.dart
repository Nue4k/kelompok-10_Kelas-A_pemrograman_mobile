import 'package:cloud_firestore/cloud_firestore.dart';

enum ActivityType {
  /// Anggota mengirim progres.
  submissionSent,

  /// PM meninjau progres.
  submissionReviewed,

  /// Tugas baru dibuat.
  taskCreated,

  /// Workspace (klien) baru dibuat.
  workspaceCreated;

  static ActivityType fromName(String? name) => ActivityType.values.firstWhere(
    (e) => e.name == name,
    orElse: () => ActivityType.taskCreated,
  );
}

/// Satu baris aktivitas, dipakai di "Aktivitas Terbaru" dan halaman Notifikasi.
class Activity {
  const Activity({
    required this.id,
    required this.type,
    required this.actorId,
    required this.subject,
    required this.createdAt,
    this.taskId,
    this.workspaceId,
    this.isRead = false,
    this.readBy = const [],
    this.visibleTo = const ['all'],
  });

  final String id;
  final ActivityType type;
  final String actorId;

  /// Objek yang dibahas, misalnya judul progres "DRAF LOGO PASKIB SMAGA".
  final String subject;
  final DateTime createdAt;
  final String? taskId;
  final String? workspaceId;
  final bool isRead;
  final List<String> readBy;
  final List<String> visibleTo;

  bool isReadBy(String uid) => isRead || readBy.contains(uid);

  factory Activity.fromMap(String id, Map<String, dynamic> map) {
    final rawCreated = map['createdAt'];
    final createdAt = switch (rawCreated) {
      Timestamp t => t.toDate(),
      DateTime d => d,
      String s => DateTime.tryParse(s) ?? DateTime.now(),
      _ => DateTime.now(),
    };
    return Activity(
      id: id,
      type: ActivityType.fromName(map['type'] as String?),
      actorId: (map['actorId'] as String?) ?? '',
      subject: (map['subject'] as String?) ?? '',
      createdAt: createdAt,
      taskId: map['taskId'] as String?,
      workspaceId: map['workspaceId'] as String?,
      isRead: (map['isRead'] as bool?) ?? false,
      readBy: List<String>.from(map['readBy'] as List? ?? const []),
      visibleTo: List<String>.from(
        map['visibleTo'] as List? ?? const ['all'],
      ),
    );
  }

  Map<String, dynamic> toMap() => {
    'type': type.name,
    'actorId': actorId,
    'subject': subject,
    'createdAt': Timestamp.fromDate(createdAt),
    'taskId': taskId,
    'workspaceId': workspaceId,
    'readBy': readBy,
    'visibleTo': visibleTo,
  };

  Activity copyWith({
    bool? isRead,
    List<String>? readBy,
    List<String>? visibleTo,
  }) {
    return Activity(
      id: id,
      type: type,
      actorId: actorId,
      subject: subject,
      createdAt: createdAt,
      taskId: taskId,
      workspaceId: workspaceId,
      isRead: isRead ?? this.isRead,
      readBy: readBy ?? this.readBy,
      visibleTo: visibleTo ?? this.visibleTo,
    );
  }
}
