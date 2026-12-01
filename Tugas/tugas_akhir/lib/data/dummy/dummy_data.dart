import '../../core/theme/app_colors.dart';
import '../models/models.dart';

/// Data contoh selama backend belum tersedia.
/// Tanggal dibuat relatif terhadap hari ini agar kalender & tenggat selalu relevan.
abstract final class DummyData {
  static final DateTime _now = DateTime.now();
  static final DateTime _today = DateTime(_now.year, _now.month, _now.day);

  static DateTime _day(int offset, [int hour = 0, int minute = 0]) =>
      _today.add(Duration(days: offset, hours: hour, minutes: minute));

  static DateTime _ago(Duration d) => _now.subtract(d);

  // ---------------------------------------------------------------- Agensi
  static const agency = Agency(
    id: 'ag-1',
    name: 'Rice Project',
    tagline: 'Agensi Kreatif',
    joinCode: 'RICE-7K2Q',
    description:
        'Rice Project adalah sebuah agensi kreatif yang bergerak pada bidang '
        'Design Visual maupun Branding untuk UMKM',
    ownerId: pmId,
  );

  // ---------------------------------------------------------------- Pengguna
  static const pmId = 'u-pm';
  static const zilfanyId = 'u-zilfany';
  static const tyasId = 'u-tyas';
  static const rafiId = 'u-rafi';

  static const users = [
    AppUser(
      id: pmId,
      name: 'Nadia Prameswari',
      role: UserRole.projectManager,
      jobTitle: 'Project Manager',
      email: 'nadia@riceproject.id',
      phone: '081234567890',
      agencyId: 'ag-1',
    ),
    AppUser(
      id: zilfanyId,
      name: "Zilfany Nur A'Athifa",
      role: UserRole.member,
      jobTitle: 'Desainer Grafis',
      email: 'zilfany@riceproject.id',
      phone: '081234567891',
      agencyId: 'ag-1',
    ),
    AppUser(
      id: tyasId,
      name: 'Tyas',
      role: UserRole.member,
      jobTitle: 'Ilustrator',
      email: 'tyas@riceproject.id',
      phone: '081234567892',
      agencyId: 'ag-1',
    ),
    AppUser(
      id: rafiId,
      name: 'Rafi Ramadhan',
      role: UserRole.member,
      jobTitle: 'Video Editor',
      email: 'rafi@riceproject.id',
      phone: '081234567893',
      agencyId: 'ag-1',
    ),
  ];

  // ---------------------------------------------------------------- Workspace
  static final workspaces = [
    Workspace(
      id: 'ws-rice',
      name: 'Rice Project',
      description: 'Agensi kreatif',
      accentIndex: 0,
      accent: AppColors.workspaceAccents[0],
      createdAt: _day(-60),
    ),
    Workspace(
      id: 'ws-4am',
      name: '4am Cays',
      description: 'Cuci Sepatu',
      accentIndex: 1,
      accent: AppColors.workspaceAccents[1],
      createdAt: _day(-40),
    ),
    Workspace(
      id: 'ws-vancastra',
      name: 'Vancastra',
      description: 'Brand fashion lokal',
      accentIndex: 2,
      accent: AppColors.workspaceAccents[2],
      createdAt: _day(-30),
    ),
    Workspace(
      id: 'ws-paskib',
      name: 'Paskib SMAGA',
      description: 'Ekstrakurikuler sekolah',
      accentIndex: 3,
      accent: AppColors.workspaceAccents[3],
      createdAt: _day(-20),
    ),
  ];

  // ---------------------------------------------------------------- Tugas
  static final tasks = [
    Task(
      id: 't-pamflet',
      workspaceId: 'ws-rice',
      title: 'Pamflet Idul Fitri',
      description:
          'Pembuatan konten feeds dengan target 15 feeds perbulan, mencakup '
          'konten marketing, portofolio dan info open dan close space kapal',
      category: 'Design',
      startDate: _day(-1),
      deadline: _day(3, 9),
      priority: TaskPriority.high,
      status: TaskStatus.inProgress,
      assigneeIds: const [zilfanyId],
      memberIds: const [tyasId],
      stage: TaskStage.review,
    ),
    Task(
      id: 't-logo-vancastra',
      workspaceId: 'ws-vancastra',
      title: 'Logo Vancastra',
      description: 'Redesain logo utama beserta variasi monokrom.',
      category: 'Desain Logo',
      startDate: _day(-3),
      deadline: _day(2, 8),
      priority: TaskPriority.medium,
      status: TaskStatus.inProgress,
      assigneeIds: const [tyasId],
      stage: TaskStage.brief,
    ),
    Task(
      id: 't-logo-paskib',
      workspaceId: 'ws-paskib',
      title: 'Logo Paskib',
      description:
          'Pembuatan Logo Paskib untuk kegiatan Angkasa 2.0\n'
          '\n'
          'Bentuk utama :\n'
          '  1. Memiliki unsur luar angkasa\n'
          '  2. Terdapat angka VII\n'
          '  3. Bentuk dasar huruf A\n'
          '\n'
          'Warna Primer : #17A1FA\n'
          'Warna Sekunder : #1270B0\n'
          '\n'
          'Referensi : https://www.figma.com/design/'
          'g3d9SKAawHJBM9bLFSeqyU/HIMIVERSE?node-id=154-6230',
      category: 'Desain Logo',
      startDate: _day(-5),
      deadline: _day(1, 14),
      priority: TaskPriority.high,
      status: TaskStatus.review,
      assigneeIds: const [zilfanyId],
      stage: TaskStage.design,
    ),
    Task(
      id: 't-feeds-4am',
      workspaceId: 'ws-4am',
      title: 'Konten Feeds Desember',
      description: 'Sembilan konten feeds promo akhir tahun.',
      category: 'Konten Sosmed',
      startDate: _day(0),
      deadline: _day(5, 20),
      priority: TaskPriority.medium,
      status: TaskStatus.draft,
      assigneeIds: const [rafiId],
      memberIds: const [zilfanyId],
      stage: TaskStage.brief,
    ),
    Task(
      id: 't-banner-4am',
      workspaceId: 'ws-4am',
      title: 'Banner Promo Cuci Sepatu',
      category: 'Design',
      startDate: _day(-10),
      deadline: _day(-2, 17),
      priority: TaskPriority.low,
      status: TaskStatus.done,
      assigneeIds: const [tyasId],
      stage: TaskStage.done,
    ),
    Task(
      id: 't-reels-rice',
      workspaceId: 'ws-rice',
      title: 'Video Reels Teaser',
      category: 'Video',
      startDate: _day(-8),
      deadline: _day(-1, 12),
      priority: TaskPriority.low,
      status: TaskStatus.cancelled,
      assigneeIds: const [rafiId],
      stage: TaskStage.design,
    ),
  ];

  // ---------------------------------------------------------------- Progres
  static final submissions = [
    Submission(
      id: 's-1',
      taskId: 't-pamflet',
      authorId: zilfanyId,
      title: 'Preview 01 - TCL',
      link: 'https://docs.google.com/document/d/01001-preview-01',
      createdAt: _ago(const Duration(hours: 5)),
      reviewStatus: ReviewStatus.revision,
      reviewerId: pmId,
      reviewMessage:
          'Warna judul kurang kontras, coba pakai warna yang lebih gelap.',
      reviewedAt: _ago(const Duration(hours: 4)),
    ),
    Submission(
      id: 's-2',
      taskId: 't-pamflet',
      authorId: zilfanyId,
      title: 'Preview 02 - TCL',
      link: 'https://docs.google.com/document/d/01001-preview-02',
      createdAt: _ago(const Duration(minutes: 2)),
    ),
    Submission(
      id: 's-3',
      taskId: 't-logo-paskib',
      authorId: zilfanyId,
      title: 'DRAF LOGO PASKIB SMAGA',
      link: 'https://docs.google.com/document/d/01001-paskib',
      createdAt: _ago(const Duration(minutes: 12)),
    ),
  ];

  // ---------------------------------------------------------------- Aktivitas
  static final activities = [
    Activity(
      id: 'a-1',
      type: ActivityType.submissionSent,
      actorId: zilfanyId,
      subject: 'Preview 02 - TCL',
      taskId: 't-pamflet',
      createdAt: _ago(const Duration(minutes: 2)),
    ),
    Activity(
      id: 'a-2',
      type: ActivityType.submissionSent,
      actorId: zilfanyId,
      subject: 'DRAF LOGO PASKIB SMAGA',
      taskId: 't-logo-paskib',
      createdAt: _ago(const Duration(minutes: 12)),
    ),
    Activity(
      id: 'a-3',
      type: ActivityType.submissionReviewed,
      actorId: pmId,
      subject: 'Preview 01 - TCL',
      taskId: 't-pamflet',
      createdAt: _ago(const Duration(hours: 4)),
      isRead: true,
    ),
    Activity(
      id: 'a-4',
      type: ActivityType.submissionSent,
      actorId: zilfanyId,
      subject: 'Preview 01 - TCL',
      taskId: 't-pamflet',
      createdAt: _ago(const Duration(hours: 5)),
      isRead: true,
    ),
    Activity(
      id: 'a-5',
      type: ActivityType.taskCreated,
      actorId: pmId,
      subject: 'Konten Feeds Desember',
      taskId: 't-feeds-4am',
      createdAt: _ago(const Duration(days: 1)),
      isRead: true,
    ),
  ];
}
