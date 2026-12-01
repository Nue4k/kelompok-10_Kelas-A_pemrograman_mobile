import 'package:cloud_firestore/cloud_firestore.dart';

/// Konstanta nama koleksi & helper DocumentReference/CollectionReference Firestore.
abstract final class FirestorePaths {
  static const users = 'users';
  static const agencies = 'agencies';
  static const joinCodes = 'joinCodes';
  static const workspaces = 'workspaces';
  static const tasks = 'tasks';
  static const submissions = 'submissions';
  static const activities = 'activities';

  static CollectionReference<Map<String, dynamic>> usersCol(
    FirebaseFirestore db,
  ) => db.collection(users);

  static DocumentReference<Map<String, dynamic>> userDoc(
    FirebaseFirestore db,
    String uid,
  ) => usersCol(db).doc(uid);

  static CollectionReference<Map<String, dynamic>> joinCodesCol(
    FirebaseFirestore db,
  ) => db.collection(joinCodes);

  static DocumentReference<Map<String, dynamic>> joinCodeDoc(
    FirebaseFirestore db,
    String code,
  ) => joinCodesCol(db).doc(code);

  static CollectionReference<Map<String, dynamic>> agenciesCol(
    FirebaseFirestore db,
  ) => db.collection(agencies);

  static DocumentReference<Map<String, dynamic>> agencyDoc(
    FirebaseFirestore db,
    String agencyId,
  ) => agenciesCol(db).doc(agencyId);

  static CollectionReference<Map<String, dynamic>> workspacesCol(
    FirebaseFirestore db,
    String agencyId,
  ) => agencyDoc(db, agencyId).collection(workspaces);

  static CollectionReference<Map<String, dynamic>> tasksCol(
    FirebaseFirestore db,
    String agencyId,
  ) => agencyDoc(db, agencyId).collection(tasks);

  static CollectionReference<Map<String, dynamic>> submissionsCol(
    FirebaseFirestore db,
    String agencyId,
  ) => agencyDoc(db, agencyId).collection(submissions);

  static CollectionReference<Map<String, dynamic>> activitiesCol(
    FirebaseFirestore db,
    String agencyId,
  ) => agencyDoc(db, agencyId).collection(activities);
}
