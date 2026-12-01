import 'package:flutter/foundation.dart';

import '../core/theme/app_colors.dart';
import '../core/utils/formatters.dart';
import '../data/dummy/dummy_data.dart';
import '../data/models/models.dart';

/// Sumber data workspace, tugas, progres, dan aktivitas.
/// Saat backend siap, isi method di sini diganti dengan pemanggilan API.
class ProjectProvider extends ChangeNotifier {
  ProjectProvider({
    List<Workspace>? workspaces,
    List<Task>? tasks,
    List<Submission>? submissions,
    List<Activity>? activities,
  }) : _workspaces = List.of(workspaces ?? DummyData.workspaces),
       _tasks = List.of(tasks ?? DummyData.tasks),
       _submissions = List.of(submissions ?? DummyData.submissions),
       _activities = List.of(activities ?? DummyData.activities);

  final List<Workspace> _workspaces;
  final List<Task> _tasks;
  final List<Submission> _submissions;
  final List<Activity> _activities;

  String _newId(String prefix) =>
      '$prefix-${DateTime.now().microsecondsSinceEpoch}';

  // ================================================================ Workspace
  List<Workspace> get workspaces => List.unmodifiable(_workspaces);

  Workspace? workspaceById(String id) =>
      _workspaces.where((w) => w.id == id).firstOrNull;

  /// Cek nama workspace sudah dipakai (tidak peka huruf besar/kecil & spasi).
  bool isWorkspaceNameTaken(String name) {
    final key = name.trim().toLowerCase();
    return _workspaces.any((w) => w.name.trim().toLowerCase() == key);
  }

  /// Jumlah tugas yang masih berjalan di sebuah workspace.
  int activeTaskCount(String workspaceId) => _tasks
      .where((t) => t.workspaceId == workspaceId && t.status.isActive)
      .length;

  Workspace addWorkspace({
    required String name,
    String description = '',
    required String creatorId,
  }) {
    final accents = AppColors.workspaceAccents;
    final workspace = Workspace(
      id: _newId('ws'),
      name: name.trim(),
      description: description.trim(),
      accent: accents[_workspaces.length % accents.length],
      createdAt: DateTime.now(),
    );
    _workspaces.add(workspace);
    _log(
      ActivityType.workspaceCreated,
      creatorId,
      workspace.name,
      workspaceId: workspace.id,
    );
    notifyListeners();
    return workspace;
  }

  // ================================================================ Tugas
  List<Task> get tasks => List.unmodifiable(_tasks);

  Task? taskById(String id) => _tasks.where((t) => t.id == id).firstOrNull;

  List<Task> tasksInWorkspace(String workspaceId) =>
      _tasks.where((t) => t.workspaceId == workspaceId).toList()
        ..sort((a, b) => a.deadline.compareTo(b.deadline));

  /// Tugas dengan tenggat pada [day] (opsional dibatasi satu workspace).
  List<Task> tasksOnDay(DateTime day, {String? workspaceId}) =>
      _tasks
          .where(
            (t) =>
                t.deadline.isSameDay(day) &&
                (workspaceId == null || t.workspaceId == workspaceId),
          )
          .toList()
        ..sort((a, b) => a.deadline.compareTo(b.deadline));

  int countByStatus(TaskStatus status) =>
      _tasks.where((t) => t.status == status).length;

  /// Tugas aktif yang tenggatnya paling dekat, untuk "Tugas Terdekat".
  List<Task> get upcomingTasks =>
      _tasks.where((t) => t.status.isActive).toList()
        ..sort((a, b) => a.deadline.compareTo(b.deadline));

  /// PM melihat semua tugas; anggota hanya tugas yang melibatkan dirinya.
  List<Task> tasksVisibleTo(AppUser user) => user.isProjectManager
      ? tasks
      : _tasks.where((t) => t.involvedUserIds.contains(user.id)).toList();

  Task addTask({
    required String workspaceId,
    required String title,
    String description = '',
    String category = 'Umum',
    required DateTime deadline,
    TaskPriority priority = TaskPriority.medium,
    List<String> assigneeIds = const [],
    List<String> memberIds = const [],
    required String creatorId,
  }) {
    final task = Task(
      id: _newId('t'),
      workspaceId: workspaceId,
      title: title.trim(),
      description: description.trim(),
      category: category,
      startDate: DateTime.now(),
      deadline: deadline,
      priority: priority,
      status: TaskStatus.inProgress,
      stage: TaskStage.brief, // 25%: tugas baru dibuat PM
      assigneeIds: assigneeIds,
      memberIds: memberIds,
    );
    _tasks.add(task);
    _log(
      ActivityType.taskCreated,
      creatorId,
      task.title,
      taskId: task.id,
      workspaceId: workspaceId,
    );
    notifyListeners();
    return task;
  }

  void updateTask(Task updated) {
    final i = _tasks.indexWhere((t) => t.id == updated.id);
    if (i == -1) return;
    _tasks[i] = updated;
    notifyListeners();
  }

  void updateTaskStatus(String taskId, TaskStatus status) {
    final task = taskById(taskId);
    if (task != null) updateTask(task.copyWith(status: status));
  }

  // ================================================================ Progres
  /// Riwayat progres sebuah tugas, dari yang terlama ke terbaru.
  List<Submission> submissionsForTask(String taskId) =>
      _submissions.where((s) => s.taskId == taskId).toList()
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

  /// Anggota mengirim progres.
  /// Status tugas → Review (menunggu tinjauan), tahap minimal Design (50%).
  Submission addSubmission({
    required String taskId,
    required String authorId,
    required String title,
    required String link,
  }) {
    final submission = Submission(
      id: _newId('s'),
      taskId: taskId,
      authorId: authorId,
      title: title.trim(),
      link: link.trim(),
      createdAt: DateTime.now(),
    );
    _submissions.add(submission);

    final task = taskById(taskId);
    if (task != null) {
      final i = _tasks.indexOf(task);
      _tasks[i] = task.copyWith(
        status: TaskStatus.review,
        stage: task.stage.atLeast(TaskStage.design),
      );
    }
    _log(
      ActivityType.submissionSent,
      authorId,
      submission.title,
      taskId: taskId,
    );
    notifyListeners();
    return submission;
  }

  /// PM meninjau progres.
  /// - Revisi    : status kembali Dikerjakan, tahap minimal Review (75%).
  /// - Disetujui : status Selesai, tahap Selesai (100%).
  void reviewSubmission({
    required String submissionId,
    required String reviewerId,
    required ReviewStatus status,
    String message = '',
  }) {
    final i = _submissions.indexWhere((s) => s.id == submissionId);
    if (i == -1) return;
    final reviewed = _submissions[i].copyWith(
      reviewStatus: status,
      reviewerId: reviewerId,
      reviewMessage: message.trim(),
      reviewedAt: DateTime.now(),
    );
    _submissions[i] = reviewed;

    final task = taskById(reviewed.taskId);
    if (task != null) {
      final t = _tasks.indexOf(task);
      _tasks[t] = switch (status) {
        ReviewStatus.revision => task.copyWith(
          status: TaskStatus.inProgress,
          stage: task.stage.atLeast(TaskStage.review),
        ),
        ReviewStatus.approved => task.copyWith(
          status: TaskStatus.done,
          stage: TaskStage.done,
        ),
        ReviewStatus.pending => task,
      };
    }
    _log(
      ActivityType.submissionReviewed,
      reviewerId,
      reviewed.title,
      taskId: reviewed.taskId,
    );
    notifyListeners();
  }

  // ================================================================ Aktivitas
  /// Aktivitas terbaru di urutan teratas.
  List<Activity> get activities =>
      List.of(_activities)..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  int get unreadActivityCount => _activities.where((a) => !a.isRead).length;

  /// PM melihat semua aktivitas; anggota hanya aktivitas pada tugasnya
  /// ditambah aktivitas umum (misalnya workspace baru).
  List<Activity> activitiesVisibleTo(AppUser user) {
    if (user.isProjectManager) return activities;
    final myTaskIds = tasksVisibleTo(user).map((t) => t.id).toSet();
    return activities
        .where((a) => a.taskId == null || myTaskIds.contains(a.taskId))
        .toList();
  }

  int unreadCountFor(AppUser user) =>
      activitiesVisibleTo(user).where((a) => !a.isRead).length;

  void markActivityRead(String activityId) {
    final i = _activities.indexWhere((a) => a.id == activityId);
    if (i == -1 || _activities[i].isRead) return;
    _activities[i] = _activities[i].copyWith(isRead: true);
    notifyListeners();
  }

  void markAllActivitiesRead() {
    if (unreadActivityCount == 0) return;
    for (var i = 0; i < _activities.length; i++) {
      _activities[i] = _activities[i].copyWith(isRead: true);
    }
    notifyListeners();
  }

  void _log(
    ActivityType type,
    String actorId,
    String subject, {
    String? taskId,
    String? workspaceId,
  }) {
    _activities.add(
      Activity(
        id: _newId('a'),
        type: type,
        actorId: actorId,
        subject: subject,
        taskId: taskId,
        workspaceId: workspaceId,
        createdAt: DateTime.now(),
      ),
    );
  }
}
