enum ActivityType {
  /// Anggota mengirim progres.
  submissionSent,

  /// PM meninjau progres.
  submissionReviewed,

  /// Tugas baru dibuat.
  taskCreated,

  /// Workspace (klien) baru dibuat.
  workspaceCreated,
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

  Activity copyWith({bool? isRead}) {
    return Activity(
      id: id,
      type: type,
      actorId: actorId,
      subject: subject,
      createdAt: createdAt,
      taskId: taskId,
      workspaceId: workspaceId,
      isRead: isRead ?? this.isRead,
    );
  }
}
