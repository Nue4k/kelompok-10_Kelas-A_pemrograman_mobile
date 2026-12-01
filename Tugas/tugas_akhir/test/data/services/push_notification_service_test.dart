import 'package:creaflow/data/models/models.dart';
import 'package:creaflow/data/services/push_notification_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PushNotificationService helpers', () {
    test('noop konstruktor menonaktifkan layanan', () {
      final service = PushNotificationService.noop();
      expect(service.enabled, isFalse);
    });

    test('topicsForUser menghasilkan topic agensi dan role', () {
      const pm = AppUser(
        id: 'u-pm',
        name: 'Nadia',
        role: UserRole.projectManager,
        agencyId: 'ag-1',
      );
      const member = AppUser(
        id: 'u-m',
        name: 'Zilfany',
        role: UserRole.member,
        agencyId: 'ag-1',
      );

      expect(PushNotificationService.topicsForUser(pm), [
        'agency_ag-1',
        'agency_ag-1_pm',
      ]);
      expect(PushNotificationService.topicsForUser(member), [
        'agency_ag-1',
        'agency_ag-1_member',
      ]);
    });

    test('topicsForUser mensanitasi karakter khusus pada agencyId', () {
      const user = AppUser(
        id: 'u-1',
        name: 'Nadia',
        role: UserRole.projectManager,
        agencyId: 'ag/1@test',
      );

      expect(PushNotificationService.topicsForUser(user), [
        'agency_ag_1_test',
        'agency_ag_1_test_pm',
      ]);
    });

    test('topicsForUser mengembalikan list kosong jika agencyId kosong', () {
      const noAgency = AppUser(
        id: 'u-1',
        name: 'Anon',
        role: UserRole.member,
      );
      expect(PushNotificationService.topicsForUser(noAgency), isEmpty);
    });

    test('formatActivity menyusun judul dan isi untuk tiap ActivityType', () {
      final now = DateTime.now();

      final sent = PushNotificationService.formatActivity(
        Activity(
          id: 'a1',
          type: ActivityType.submissionSent,
          actorId: 'u-1',
          subject: 'Preview 01',
          createdAt: now,
        ),
      );
      expect(sent.title, 'Progres Baru Dikirim');
      expect(sent.body, contains('Preview 01'));

      final reviewed = PushNotificationService.formatActivity(
        Activity(
          id: 'a2',
          type: ActivityType.submissionReviewed,
          actorId: 'u-pm',
          subject: 'Preview 01',
          createdAt: now,
        ),
      );
      expect(reviewed.title, 'Tinjauan Project Manager');
      expect(reviewed.body, contains('Preview 01'));

      final task = PushNotificationService.formatActivity(
        Activity(
          id: 'a3',
          type: ActivityType.taskCreated,
          actorId: 'u-pm',
          subject: 'Desain Poster',
          createdAt: now,
        ),
      );
      expect(task.title, 'Tugas Baru Dibuat');
      expect(task.body, contains('Desain Poster'));

      final ws = PushNotificationService.formatActivity(
        Activity(
          id: 'a4',
          type: ActivityType.workspaceCreated,
          actorId: 'u-pm',
          subject: '4am Cays',
          createdAt: now,
        ),
      );
      expect(ws.title, 'Workspace Baru');
      expect(ws.body, contains('4am Cays'));
    });
  });
}
