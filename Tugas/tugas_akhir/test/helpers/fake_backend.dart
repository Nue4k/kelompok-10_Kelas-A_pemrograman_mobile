import 'package:creaflow/app.dart';
import 'package:creaflow/data/dummy/dummy_data.dart';
import 'package:creaflow/data/firestore_paths.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Backend palsu (FakeFirebaseFirestore + MockFirebaseAuth) untuk pengujian.
class FakeBackend {
  FakeBackend({required this.firestore, required this.auth});

  final FakeFirebaseFirestore firestore;
  final MockFirebaseAuth auth;

  /// Mengisi Firestore dengan seluruh [DummyData] dan menyiapkan sesi auth.
  static Future<FakeBackend> seeded({
    bool signedIn = true,
    String userId = DummyData.pmId,
  }) async {
    final firestore = FakeFirebaseFirestore();
    final agencyId = DummyData.agency.id;

    await FirestorePaths.agencyDoc(
      firestore,
      agencyId,
    ).set(DummyData.agency.toMap());
    await FirestorePaths.joinCodeDoc(
      firestore,
      DummyData.agency.joinCode,
    ).set({'agencyId': agencyId});

    for (final user in DummyData.users) {
      await FirestorePaths.userDoc(firestore, user.id).set(user.toMap());
    }

    for (final ws in DummyData.workspaces) {
      await FirestorePaths.workspacesCol(
        firestore,
        agencyId,
      ).doc(ws.id).set(ws.toMap());
    }

    final taskById = {for (final t in DummyData.tasks) t.id: t};
    for (final task in DummyData.tasks) {
      await FirestorePaths.tasksCol(
        firestore,
        agencyId,
      ).doc(task.id).set(task.toMap());
    }

    for (final sub in DummyData.submissions) {
      final task = taskById[sub.taskId];
      final involvedIds = {
        ...?task?.involvedUserIds,
        sub.authorId,
      }.toList();
      await FirestorePaths.submissionsCol(
        firestore,
        agencyId,
      ).doc(sub.id).set(sub.toMap(involvedIds: involvedIds));
    }

    for (final activity in DummyData.activities) {
      await FirestorePaths.activitiesCol(firestore, agencyId)
          .doc(activity.id)
          .set({
            ...activity.toMap(),
            if (activity.isRead) 'isRead': true,
          });
    }

    final activeUser = DummyData.users.firstWhere(
      (u) => u.id == userId,
      orElse: () => DummyData.users.first,
    );
    final auth = signedIn
        ? MockFirebaseAuth(
            signedIn: true,
            mockUser: MockUser(
              uid: activeUser.id,
              email: activeUser.email,
              displayName: activeUser.name,
            ),
          )
        : MockFirebaseAuth(signedIn: false);

    return FakeBackend(firestore: firestore, auth: auth);
  }
}

/// Mem-pump [CreaFlowApp] dengan backend palsu dan menunggu stream & router selesai.
Future<FakeBackend> pumpCreaFlowApp(
  WidgetTester tester, {
  bool asPm = true,
  bool signedIn = true,
}) async {
  final backend = await FakeBackend.seeded(
    signedIn: signedIn,
    userId: asPm ? DummyData.pmId : DummyData.zilfanyId,
  );
  await tester.pumpWidget(
    CreaFlowApp(
      useGoogleFonts: false,
      auth: backend.auth,
      firestore: backend.firestore,
    ),
  );
  await tester.pump();
  await tester.pumpAndSettle();
  return backend;
}

/// Mencari kartu statistik Beranda berdasarkan label semantics-nya.
Finder statCard(String label) => find.byWidgetPredicate(
  (w) => w is Semantics && w.properties.label == label,
);
