import 'package:creaflow/core/utils/app_result.dart';
import 'package:creaflow/data/firestore_paths.dart';
import 'package:creaflow/data/models/models.dart';
import 'package:creaflow/data/services/auth_service.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late MockFirebaseAuth auth;
  late AuthService service;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    auth = MockFirebaseAuth();
    service = AuthService(auth: auth, firestore: firestore);
  });

  group('AuthService.registerProjectManager', () {
    test('membuat dokumen agencies, joinCodes, dan users dengan role PM', () async {
      final result = await service.registerProjectManager(
        name: ' Nadia Prameswari ',
        email: ' nadia@riceproject.id ',
        phone: ' 081234567890 ',
        password: 'password123',
        agencyName: ' Rice Project ',
        agencyDescription: ' Agensi kreatif ',
        joinCode: ' rice-7k2q ',
      );

      expect(result, isA<AppSuccess<AppUser>>());
      final user = (result as AppSuccess<AppUser>).data;
      expect(user.id, isNotEmpty);
      expect(user.name, 'Nadia Prameswari');
      expect(user.email, 'nadia@riceproject.id');
      expect(user.phone, '081234567890');
      expect(user.role, UserRole.projectManager);
      expect(user.agencyId, isNotEmpty);

      final agencySnap = await FirestorePaths.agencyDoc(
        firestore,
        user.agencyId,
      ).get();
      expect(agencySnap.exists, isTrue);
      expect(agencySnap.data()?['name'], 'Rice Project');
      expect(agencySnap.data()?['description'], 'Agensi kreatif');
      expect(agencySnap.data()?['joinCode'], 'RICE-7K2Q');
      expect(agencySnap.data()?['ownerId'], user.id);

      final codeSnap = await FirestorePaths.joinCodeDoc(
        firestore,
        'RICE-7K2Q',
      ).get();
      expect(codeSnap.exists, isTrue);
      expect(codeSnap.data()?['agencyId'], user.agencyId);

      final userSnap = await FirestorePaths.userDoc(firestore, user.id).get();
      expect(userSnap.exists, isTrue);
      expect(userSnap.data()?['role'], UserRole.projectManager.value);
      expect(userSnap.data()?['agencyId'], user.agencyId);
    });
  });

  group('AuthService.registerMember', () {
    test('dengan kode valid membuat user member dengan agencyId sesuai', () async {
      await FirestorePaths.joinCodeDoc(
        firestore,
        'RICE-7K2Q',
      ).set({'agencyId': 'ag-1'});

      final result = await service.registerMember(
        name: " Zilfany Nur A'Athifa ",
        email: ' zilfany@riceproject.id ',
        phone: ' 081234567891 ',
        password: 'password123',
        joinCode: ' rice-7k2q ',
      );

      expect(result, isA<AppSuccess<AppUser>>());
      final user = (result as AppSuccess<AppUser>).data;
      expect(user.role, UserRole.member);
      expect(user.agencyId, 'ag-1');
      expect(user.name, "Zilfany Nur A'Athifa");
      expect(user.email, 'zilfany@riceproject.id');

      final userSnap = await FirestorePaths.userDoc(firestore, user.id).get();
      expect(userSnap.exists, isTrue);
      expect(userSnap.data()?['role'], UserRole.member.value);
      expect(userSnap.data()?['agencyId'], 'ag-1');
    });

    test('dengan kode tidak ditemukan mengembalikan AppFailure', () async {
      final result = await service.registerMember(
        name: 'Zilfany',
        email: 'zilfany@riceproject.id',
        phone: '081234567891',
        password: 'password123',
        joinCode: 'KODE-SALAH',
      );

      expect(result, isA<AppFailure<AppUser>>());
      final failure = result as AppFailure<AppUser>;
      expect(failure.code, 'invalid-join-code');

      final usersSnap = await FirestorePaths.usersCol(firestore).get();
      expect(usersSnap.docs, isEmpty);
    });

    test('dengan kode kosong mengembalikan AppFailure', () async {
      final result = await service.registerMember(
        name: 'Zilfany',
        email: 'zilfany@riceproject.id',
        phone: '081234567891',
        password: 'password123',
        joinCode: '   ',
      );

      expect(result, isA<AppFailure<AppUser>>());
      expect((result as AppFailure<AppUser>).code, 'invalid-join-code');
    });
  });

  group('AuthService.findAgencyIdByCode', () {
    test('mengembalikan agencyId untuk kode valid dan null jika tidak ada', () async {
      await FirestorePaths.joinCodeDoc(
        firestore,
        'RICE-7K2Q',
      ).set({'agencyId': 'ag-1'});

      final found = await service.findAgencyIdByCode(' rice-7k2q ');
      expect(found, isA<AppSuccess<String?>>());
      expect((found as AppSuccess<String?>).data, 'ag-1');

      final missing = await service.findAgencyIdByCode('UNKNOWN');
      expect(missing, isA<AppSuccess<String?>>());
      expect((missing as AppSuccess<String?>).data, isNull);

      final empty = await service.findAgencyIdByCode('  ');
      expect(empty, isA<AppSuccess<String?>>());
      expect((empty as AppSuccess<String?>).data, isNull);
    });
  });

  group('AuthService.signIn & signOut', () {
    test('signIn berhasil mengembalikan User yang sesuai lalu signOut membersihkan sesi', () async {
      final signedOutAuth = MockFirebaseAuth(
        signedIn: false,
        mockUser: MockUser(
          uid: 'u-pm',
          email: 'nadia@riceproject.id',
          displayName: 'Nadia Prameswari',
        ),
      );
      final localService = AuthService(
        auth: signedOutAuth,
        firestore: firestore,
      );

      final signInResult = await localService.signIn(
        email: ' nadia@riceproject.id ',
        password: 'password123',
      );
      expect(signInResult, isA<AppSuccess<User>>());
      expect((signInResult as AppSuccess<User>).data.uid, 'u-pm');
      expect(signedOutAuth.currentUser?.uid, 'u-pm');

      final signOutResult = await localService.signOut();
      expect(signOutResult, isA<AppSuccess<void>>());
      expect(signedOutAuth.currentUser, isNull);
    });
  });

  group('AuthService.updateProfile', () {
    test('memperbarui name, phone, dan jobTitle pada dokumen user', () async {
      await FirestorePaths.userDoc(firestore, 'u-1').set({
        'name': 'Nama Lama',
        'role': 'member',
        'jobTitle': 'Desainer',
        'email': 'u1@riceproject.id',
        'phone': '0811111111',
        'agencyId': 'ag-1',
      });

      final result = await service.updateProfile(
        uid: 'u-1',
        name: ' Nama Baru ',
        phone: ' 0899999999 ',
        jobTitle: ' Senior Desainer ',
      );

      expect(result, isA<AppSuccess<void>>());
      final snap = await FirestorePaths.userDoc(firestore, 'u-1').get();
      expect(snap.data()?['name'], 'Nama Baru');
      expect(snap.data()?['phone'], '0899999999');
      expect(snap.data()?['jobTitle'], 'Senior Desainer');
    });

    test('mengembalikan AppFailure jika dokumen user tidak ada', () async {
      final result = await service.updateProfile(
        uid: 'tidak-ada',
        name: 'Nama Baru',
        phone: '0899999999',
      );

      expect(result, isA<AppFailure<void>>());
      expect((result as AppFailure<void>).code, 'not-found');
    });
  });
}
