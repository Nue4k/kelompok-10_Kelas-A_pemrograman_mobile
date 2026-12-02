import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../core/theme/app_colors.dart';
import '../core/utils/formatters.dart';
import '../data/firestore_paths.dart';
import '../data/models/models.dart';
import 'session_provider.dart';

/// Sumber data workspace, tugas, progres, dan aktivitas dari Cloud Firestore.
class ProjectProvider extends ChangeNotifier {
  ProjectProvider({
    FirebaseFirestore? firestore,
    void Function(Activity activity)? onNewActivity,
  }) : _db = firestore ?? FirebaseFirestore.instance,
       _onNewActivity = onNewActivity;

  final FirebaseFirestore _db;
  final void Function(Activity activity)? _onNewActivity;

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _wsSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _taskSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _subSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _actSub;

  List<Workspace> _workspaces = [];
  List<Task> _tasks = [];
  List<Submission> _submissions = [];
  List<Activity> _activities = [];

  String? _boundAgencyId;
  String? _boundUid;
  bool? _boundIsPm;

  bool _wsLoaded = false;
  bool _taskLoaded = false;
  bool _subLoaded = false;
  bool _actLoaded = false;
  bool _isLoading = false;
  String? _error;
  bool _disposed = false;

  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Menghubungkan stream Firestore ke sesi agensi & pengguna yang aktif.
  void bind(SessionProvider session) {
    final agencyId = session.agency.id;
    final uid = session.currentUser.id;
    final isPm = session.isProjectManager;

    if (!session.isSignedIn || agencyId.isEmpty || uid.isEmpty) {
      final hadState =
          _boundAgencyId != null ||
          _workspaces.isNotEmpty ||
          _tasks.isNotEmpty ||
          _submissions.isNotEmpty ||
          _activities.isNotEmpty ||
          _isLoading ||
          _error != null;
      _cancelSubscriptions();
      _boundAgencyId = null;
      _boundUid = null;
      _boundIsPm = null;
      _workspaces = [];
      _tasks = [];
      _submissions = [];
      _activities = [];
      _wsLoaded = false;
      _taskLoaded = false;
      _subLoaded = false;
      _actLoaded = false;
      _isLoading = false;
      _error = null;
      if (hadState) _scheduleNotify();
      return;
    }

    if (_boundAgencyId == agencyId &&
        _boundUid == uid &&
        _boundIsPm == isPm) {
      return;
    }

    _cancelSubscriptions();
    _boundAgencyId = agencyId;
    _boundUid = uid;
    _boundIsPm = isPm;
    _workspaces = [];
    _tasks = [];
    _submissions = [];
    _activities = [];
    _wsLoaded = false;
    _taskLoaded = false;
    _subLoaded = false;
    _actLoaded = false;
    _isLoading = true;
    _error = null;
    _scheduleNotify();

    _wsSub = FirestorePaths.workspacesCol(_db, agencyId).snapshots().listen(
      (snap) {
        if (_disposed) return;
        _workspaces = snap.docs
            .map((d) => Workspace.fromMap(d.id, d.data()))
            .toList()
          ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
        _wsLoaded = true;
        _updateLoadingState();
        _notify();
      },
      onError: _onStreamError,
    );

    final tasksQuery = isPm
        ? FirestorePaths.tasksCol(_db, agencyId)
        : FirestorePaths.tasksCol(
            _db,
            agencyId,
          ).where('involvedIds', arrayContains: uid);
    _taskSub = tasksQuery.snapshots().listen(
      (snap) {
        if (_disposed) return;
        _tasks = snap.docs.map((d) => Task.fromMap(d.id, d.data())).toList();
        _taskLoaded = true;
        _updateLoadingState();
        _notify();
      },
      onError: _onStreamError,
    );

    final submissionsQuery = isPm
        ? FirestorePaths.submissionsCol(_db, agencyId)
        : FirestorePaths.submissionsCol(
            _db,
            agencyId,
          ).where('involvedIds', arrayContains: uid);
    _subSub = submissionsQuery.snapshots().listen(
      (snap) {
        if (_disposed) return;
        _submissions = snap.docs
            .map((d) => Submission.fromMap(d.id, d.data()))
            .toList();
        _subLoaded = true;
        _updateLoadingState();
        _notify();
      },
      onError: _onStreamError,
    );

    final activitiesQuery = isPm
        ? FirestorePaths.activitiesCol(_db, agencyId)
        : FirestorePaths.activitiesCol(
            _db,
            agencyId,
          ).where('visibleTo', arrayContainsAny: [uid, 'all']);
    _actSub = activitiesQuery.snapshots().listen(
      (snap) {
        if (_disposed) return;
        final wasLoaded = _actLoaded;
        _activities = snap.docs
            .map((d) => Activity.fromMap(d.id, d.data()))
            .toList();
        if (wasLoaded && _onNewActivity != null) {
          for (final change in snap.docChanges) {
            if (change.type == DocumentChangeType.added) {
              final data = change.doc.data();
              if (data == null) continue;
              final activity = Activity.fromMap(change.doc.id, data);
              if (activity.actorId != uid && !activity.isReadBy(uid)) {
                _onNewActivity(activity);
              }
            }
          }
        }
        _actLoaded = true;
        _updateLoadingState();
        _notify();
      },
      onError: _onStreamError,
    );
  }

  /// Menarik ulang data workspace, tugas, progres, dan aktivitas dari Firestore.
  Future<void> refresh() async {
    final agencyId = _boundAgencyId;
    final uid = _boundUid;
    final isPm = _boundIsPm;
    if (_disposed || agencyId == null || uid == null || isPm == null) return;

    final tasksQuery = isPm
        ? FirestorePaths.tasksCol(_db, agencyId)
        : FirestorePaths.tasksCol(
            _db,
            agencyId,
          ).where('involvedIds', arrayContains: uid);
    final submissionsQuery = isPm
        ? FirestorePaths.submissionsCol(_db, agencyId)
        : FirestorePaths.submissionsCol(
            _db,
            agencyId,
          ).where('involvedIds', arrayContains: uid);
    final activitiesQuery = isPm
        ? FirestorePaths.activitiesCol(_db, agencyId)
        : FirestorePaths.activitiesCol(
            _db,
            agencyId,
          ).where('visibleTo', arrayContainsAny: [uid, 'all']);

    try {
      final results = await Future.wait([
        FirestorePaths.workspacesCol(_db, agencyId).get(),
        tasksQuery.get(),
        submissionsQuery.get(),
        activitiesQuery.get(),
      ]);
      if (_disposed || _boundAgencyId != agencyId || _boundUid != uid) return;

      _workspaces = results[0].docs
          .map((d) => Workspace.fromMap(d.id, d.data()))
          .toList()
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
      _tasks = results[1].docs
          .map((d) => Task.fromMap(d.id, d.data()))
          .toList();
      _submissions = results[2].docs
          .map((d) => Submission.fromMap(d.id, d.data()))
          .toList();
      _activities = results[3].docs
          .map((d) => Activity.fromMap(d.id, d.data()))
          .toList();
      _error = null;
      _notify();
    } catch (err) {
      if (_disposed) return;
      _error = err.toString();
      _notify();
    }
  }

  void _updateLoadingState() {
    if (_wsLoaded && _taskLoaded && _subLoaded && _actLoaded) {
      _isLoading = false;
    }
  }

  void _onStreamError(Object err) {
    if (_disposed) return;
    _error = err.toString();
    _isLoading = false;
    _notify();
  }

  String _requireAgencyId() {
    final agencyId = _boundAgencyId;
    if (agencyId == null || agencyId.isEmpty) {
      throw StateError('Agensi belum terhubung.');
    }
    return agencyId;
  }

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

  Future<Workspace> addWorkspace({
    required String name,
    String description = '',
    required String creatorId,
  }) async {
    final agencyId = _requireAgencyId();
    final wsRef = FirestorePaths.workspacesCol(_db, agencyId).doc();
    final actRef = FirestorePaths.activitiesCol(_db, agencyId).doc();
    final workspace = Workspace(
      id: wsRef.id,
      name: name.trim(),
      description: description.trim(),
      accentIndex: _workspaces.length % AppColors.workspaceAccents.length,
      createdAt: DateTime.now(),
    );
    final activity = Activity(
      id: actRef.id,
      type: ActivityType.workspaceCreated,
      actorId: creatorId,
      subject: workspace.name,
      workspaceId: workspace.id,
      createdAt: DateTime.now(),
      visibleTo: const ['all'],
    );

    final batch = _db.batch();
    batch.set(wsRef, {...workspace.toMap(), 'createdBy': creatorId});
    batch.set(actRef, activity.toMap());
    await batch.commit();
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

  Future<Task> addTask({
    required String workspaceId,
    required String title,
    String description = '',
    String category = 'Umum',
    required DateTime deadline,
    TaskPriority priority = TaskPriority.medium,
    TaskStatus status = TaskStatus.inProgress,
    List<String> assigneeIds = const [],
    List<String> memberIds = const [],
    required String creatorId,
  }) async {
    final agencyId = _requireAgencyId();
    final taskRef = FirestorePaths.tasksCol(_db, agencyId).doc();
    final actRef = FirestorePaths.activitiesCol(_db, agencyId).doc();
    final cleanCategory = category.trim().isEmpty ? 'Umum' : category.trim();
    final task = Task(
      id: taskRef.id,
      workspaceId: workspaceId,
      title: title.trim(),
      description: description.trim(),
      category: cleanCategory,
      startDate: DateTime.now(),
      deadline: deadline,
      priority: priority,
      status: status,
      stage: TaskStage.brief,
      assigneeIds: List.of(assigneeIds),
      memberIds: List.of(memberIds),
    );
    final activity = Activity(
      id: actRef.id,
      type: ActivityType.taskCreated,
      actorId: creatorId,
      subject: task.title,
      taskId: task.id,
      workspaceId: workspaceId,
      createdAt: DateTime.now(),
      visibleTo: status == TaskStatus.draft ? [creatorId] : task.involvedUserIds,
    );

    final batch = _db.batch();
    batch.set(taskRef, {
      ...task.toMap(),
      'createdBy': creatorId,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    batch.set(actRef, activity.toMap());
    await batch.commit();
    return task;
  }

  Future<void> updateTask(Task updated) async {
    final agencyId = _requireAgencyId();
    await FirestorePaths.tasksCol(_db, agencyId).doc(updated.id).update({
      ...updated.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateTaskStatus(String taskId, TaskStatus status) async {
    final agencyId = _requireAgencyId();
    await FirestorePaths.tasksCol(_db, agencyId).doc(taskId).update({
      'status': status.name,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ================================================================ Progres
  /// Riwayat progres sebuah tugas, dari yang terlama ke terbaru.
  List<Submission> submissionsForTask(String taskId) =>
      _submissions.where((s) => s.taskId == taskId).toList()
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

  /// Anggota mengirim progres.
  /// Status tugas -> Review (menunggu tinjauan), tahap minimal Design (50%).
  Future<Submission> addSubmission({
    required String taskId,
    required String authorId,
    required String title,
    required String link,
  }) async {
    final agencyId = _requireAgencyId();
    final task = taskById(taskId);
    final involvedIds = {
      ...(task?.involvedUserIds ?? const <String>[]),
      authorId,
    }.toList();

    final subRef = FirestorePaths.submissionsCol(_db, agencyId).doc();
    final taskRef = FirestorePaths.tasksCol(_db, agencyId).doc(taskId);
    final actRef = FirestorePaths.activitiesCol(_db, agencyId).doc();

    final submission = Submission(
      id: subRef.id,
      taskId: taskId,
      authorId: authorId,
      title: title.trim(),
      link: link.trim(),
      createdAt: DateTime.now(),
    );
    final nextStage = (task?.stage ?? TaskStage.brief).atLeast(
      TaskStage.design,
    );
    final activity = Activity(
      id: actRef.id,
      type: ActivityType.submissionSent,
      actorId: authorId,
      subject: submission.title,
      taskId: taskId,
      workspaceId: task?.workspaceId,
      createdAt: DateTime.now(),
      visibleTo: involvedIds,
    );

    final batch = _db.batch();
    batch.set(subRef, submission.toMap(involvedIds: involvedIds));
    batch.update(taskRef, {
      'status': TaskStatus.review.name,
      'stage': nextStage.name,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    batch.set(actRef, activity.toMap());
    await batch.commit();
    return submission;
  }

  /// PM meninjau progres.
  /// - Revisi    : status kembali Dikerjakan, tahap minimal Review (75%).
  /// - Disetujui : status Selesai, tahap Selesai (100%).
  Future<void> reviewSubmission({
    required String submissionId,
    required String reviewerId,
    required ReviewStatus status,
    String message = '',
  }) async {
    final agencyId = _requireAgencyId();
    var existing = _submissions.where((s) => s.id == submissionId).firstOrNull;
    if (existing == null) {
      final snap = await FirestorePaths.submissionsCol(
        _db,
        agencyId,
      ).doc(submissionId).get();
      final data = snap.data();
      if (!snap.exists || data == null) return;
      existing = Submission.fromMap(snap.id, data);
    }

    var task = taskById(existing.taskId);
    if (task == null) {
      final taskSnap = await FirestorePaths.tasksCol(
        _db,
        agencyId,
      ).doc(existing.taskId).get();
      final taskData = taskSnap.data();
      if (taskSnap.exists && taskData != null) {
        task = Task.fromMap(taskSnap.id, taskData);
      }
    }

    final subRef = FirestorePaths.submissionsCol(
      _db,
      agencyId,
    ).doc(submissionId);
    final taskRef = FirestorePaths.tasksCol(_db, agencyId).doc(existing.taskId);
    final actRef = FirestorePaths.activitiesCol(_db, agencyId).doc();

    final batch = _db.batch();
    batch.update(subRef, {
      'reviewStatus': status.name,
      'reviewerId': reviewerId,
      'reviewMessage': message.trim(),
      'reviewedAt': FieldValue.serverTimestamp(),
    });

    if (status == ReviewStatus.revision) {
      final nextStage = (task?.stage ?? TaskStage.design).atLeast(
        TaskStage.review,
      );
      batch.update(taskRef, {
        'status': TaskStatus.inProgress.name,
        'stage': nextStage.name,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } else if (status == ReviewStatus.approved) {
      batch.update(taskRef, {
        'status': TaskStatus.done.name,
        'stage': TaskStage.done.name,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }

    final involvedIds = {
      ...(task?.involvedUserIds ?? const <String>[]),
      existing.authorId,
    }.toList();
    final activity = Activity(
      id: actRef.id,
      type: ActivityType.submissionReviewed,
      actorId: reviewerId,
      subject: existing.title,
      taskId: existing.taskId,
      workspaceId: task?.workspaceId,
      createdAt: DateTime.now(),
      visibleTo: involvedIds,
    );
    batch.set(actRef, activity.toMap());
    await batch.commit();
  }

  // ================================================================ Aktivitas
  /// Aktivitas terbaru di urutan teratas.
  List<Activity> get activities =>
      List.of(_activities)..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  /// PM melihat semua aktivitas; anggota hanya aktivitas pada tugasnya
  /// ditambah aktivitas umum (misalnya workspace baru).
  List<Activity> activitiesVisibleTo(AppUser user) {
    if (user.isProjectManager) return activities;
    final myTaskIds = tasksVisibleTo(user).map((t) => t.id).toSet();
    return activities
        .where(
          (a) =>
              a.visibleTo.contains('all') ||
              a.visibleTo.contains(user.id) ||
              (a.taskId != null && myTaskIds.contains(a.taskId)),
        )
        .toList();
  }

  int unreadCountFor(AppUser user) =>
      activitiesVisibleTo(user).where((a) => !a.isReadBy(user.id)).length;

  Future<void> markActivityRead(String activityId, String userId) async {
    if (userId.isEmpty) return;
    final existing = _activities.where((a) => a.id == activityId).firstOrNull;
    if (existing != null && existing.isReadBy(userId)) return;

    final agencyId = _requireAgencyId();
    await FirestorePaths.activitiesCol(_db, agencyId).doc(activityId).update({
      'readBy': FieldValue.arrayUnion([userId]),
    });
  }

  Future<void> markAllActivitiesRead(String userId) async {
    if (userId.isEmpty) return;
    final unread = _activities.where((a) => !a.isReadBy(userId)).toList();
    if (unread.isEmpty) return;

    final agencyId = _requireAgencyId();
    final col = FirestorePaths.activitiesCol(_db, agencyId);
    const chunkSize = 450;
    for (var i = 0; i < unread.length; i += chunkSize) {
      final end = (i + chunkSize < unread.length)
          ? i + chunkSize
          : unread.length;
      final batch = _db.batch();
      for (var j = i; j < end; j++) {
        batch.update(col.doc(unread[j].id), {
          'readBy': FieldValue.arrayUnion([userId]),
        });
      }
      await batch.commit();
    }
  }

  void _cancelSubscriptions() {
    _wsSub?.cancel();
    _wsSub = null;
    _taskSub?.cancel();
    _taskSub = null;
    _subSub?.cancel();
    _subSub = null;
    _actSub?.cancel();
    _actSub = null;
  }

  void _scheduleNotify() {
    scheduleMicrotask(_notify);
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _cancelSubscriptions();
    super.dispose();
  }
}
