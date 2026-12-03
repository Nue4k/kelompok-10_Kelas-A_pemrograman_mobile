import 'package:creaflow/data/dummy/dummy_data.dart';
import 'package:creaflow/data/models/app_user.dart';
import 'package:creaflow/providers/session_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_backend.dart';

Future<({FakeBackend backend, SessionProvider session})> _createSession({
  required bool signedIn,
  String userId = DummyData.pmId,
}) async {
  final backend = await FakeBackend.seeded(signedIn: signedIn, userId: userId);
  final session = SessionProvider(
    auth: backend.auth,
    firestore: backend.firestore,
  );
  if (signedIn) {
    for (
      var i = 0;
      i < 200 &&
          (!session.isSignedIn ||
              session.members.length < DummyData.users.length);
      i++
    ) {
      await Future<void>.delayed(Duration.zero);
    }
  } else {
    for (var i = 0; i < 200 && session.status == SessionStatus.loading; i++) {
      await Future<void>.delayed(Duration.zero);
    }
  }
  return (backend: backend, session: session);
}

void main() {
  group('SessionProvider', () {
    test('status signedOut saat belum login menggunakan fallback kosong', () async {
      final created = await _createSession(signedIn: false);
      final session = created.session;
      addTearDown(session.dispose);

      expect(session.status, SessionStatus.signedOut);
      expect(session.isSignedIn, isFalse);
      expect(session.isProjectManager, isFalse);
      expect(session.currentUserOrNull, isNull);
      expect(session.currentUser.id, isEmpty);
      expect(session.agency.id, isEmpty);
      expect(session.members, isEmpty);
      expect(session.teamMembers, isEmpty);
      expect(session.userById(DummyData.pmId), isNull);
    });

    test('login sebagai PM memuat agensi, members terurut, dan teamMembers', () async {
      final created = await _createSession(
        signedIn: true,
        userId: DummyData.pmId,
      );
      final session = created.session;
      addTearDown(session.dispose);

      expect(session.status, SessionStatus.signedIn);
      expect(session.isSignedIn, isTrue);
      expect(session.isProjectManager, isTrue);
      expect(session.currentUser.id, DummyData.pmId);
      expect(session.currentUserOrNull?.name, 'Nadia Prameswari');

      expect(session.agency.id, DummyData.agency.id);
      expect(session.agency.name, DummyData.agency.name);
      expect(session.agency.joinCode, DummyData.agency.joinCode);

      expect(session.members, hasLength(DummyData.users.length));
      expect(
        session.members.map((u) => u.name).toList(),
        [
          'Nadia Prameswari',
          'Rafi Ramadhan',
          'Tyas',
          "Zilfany Nur A'Athifa",
        ],
      );

      expect(session.teamMembers, hasLength(3));
      expect(
        session.teamMembers.every((u) => u.role == UserRole.member),
        isTrue,
      );
      expect(
        session.teamMembers.any((u) => u.id == DummyData.pmId),
        isFalse,
      );

      expect(session.userById(DummyData.pmId)?.name, 'Nadia Prameswari');
      expect(
        session.userById(DummyData.zilfanyId)?.name,
        "Zilfany Nur A'Athifa",
      );
      expect(session.userById('tidak-ada'), isNull);
    });

    test('login sebagai Member menandai isProjectManager false namun tetap memuat tim', () async {
      final created = await _createSession(
        signedIn: true,
        userId: DummyData.zilfanyId,
      );
      final session = created.session;
      addTearDown(session.dispose);

      expect(session.status, SessionStatus.signedIn);
      expect(session.isSignedIn, isTrue);
      expect(session.isProjectManager, isFalse);
      expect(session.currentUser.id, DummyData.zilfanyId);
      expect(session.agency.id, DummyData.agency.id);
      expect(session.members, hasLength(DummyData.users.length));
      expect(session.teamMembers, hasLength(3));
      expect(session.userById(DummyData.pmId)?.isProjectManager, isTrue);
      expect(session.userById(DummyData.zilfanyId)?.isProjectManager, isFalse);
      expect(session.userById('tidak-ada'), isNull);
    });

    test('signOut mereset sesi kembali ke signedOut', () async {
      final created = await _createSession(
        signedIn: true,
        userId: DummyData.pmId,
      );
      final session = created.session;
      addTearDown(session.dispose);

      await created.backend.auth.signOut();
      for (var i = 0; i < 200 && session.status != SessionStatus.signedOut; i++) {
        await Future<void>.delayed(Duration.zero);
      }

      expect(session.status, SessionStatus.signedOut);
      expect(session.isSignedIn, isFalse);
      expect(session.currentUserOrNull, isNull);
      expect(session.agency.id, isEmpty);
      expect(session.members, isEmpty);
    });
  });
}
