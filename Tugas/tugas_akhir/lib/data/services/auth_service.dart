import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/utils/app_result.dart';
import '../firestore_paths.dart';
import '../models/models.dart';

/// Layanan autentikasi Firebase Auth dan registrasi akun/agensi ke Firestore.
class AuthService {
  AuthService({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  Future<AppResult<User>> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = cred.user;
      if (user == null) {
        return const AppFailure('Gagal masuk ke akun. Silakan coba lagi.');
      }
      return AppSuccess(user);
    } on FirebaseAuthException catch (e) {
      return AppFailure(_mapError(e.code, fallback: e.message), code: e.code);
    } on FirebaseException catch (e) {
      return AppFailure(_mapError(e.code, fallback: e.message), code: e.code);
    } catch (_) {
      return const AppFailure('Terjadi kesalahan tak terduga saat masuk.');
    }
  }

  Future<AppResult<String?>> findAgencyIdByCode(String code) async {
    final normalized = code.trim().toUpperCase();
    if (normalized.isEmpty) return const AppSuccess(null);

    try {
      final snap = await FirestorePaths.joinCodeDoc(_db, normalized).get();
      if (!snap.exists) return const AppSuccess(null);
      final agencyId = snap.data()?['agencyId'] as String?;
      if (agencyId == null || agencyId.isEmpty) return const AppSuccess(null);
      return AppSuccess(agencyId);
    } on FirebaseException catch (e) {
      return AppFailure(_mapError(e.code, fallback: e.message), code: e.code);
    } catch (_) {
      return const AppFailure('Gagal memeriksa kode agensi.');
    }
  }

  Future<AppResult<AppUser>> registerProjectManager({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String agencyName,
    String agencyDescription = '',
    required String joinCode,
  }) async {
    final trimmedEmail = email.trim();
    final trimmedName = name.trim();
    final trimmedPhone = phone.trim();
    final trimmedAgencyName = agencyName.trim();
    final trimmedAgencyDesc = agencyDescription.trim();
    final initialCode = joinCode.trim().toUpperCase().isEmpty
        ? _generateJoinCode()
        : joinCode.trim().toUpperCase();

    User? createdUser;
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: trimmedEmail,
        password: password,
      );
      createdUser = cred.user;
      if (createdUser == null) {
        return const AppFailure('Gagal membuat akun autentikasi.');
      }

      final uid = createdUser.uid;
      final agencyRef = FirestorePaths.agenciesCol(_db).doc();
      final appUser = AppUser(
        id: uid,
        name: trimmedName,
        role: UserRole.projectManager,
        email: trimmedEmail,
        phone: trimmedPhone,
        agencyId: agencyRef.id,
      );

      Future<void> commitRegistration(String code) {
        final agency = Agency(
          id: agencyRef.id,
          name: trimmedAgencyName,
          tagline: 'Agensi Kreatif',
          joinCode: code,
          description: trimmedAgencyDesc,
          ownerId: uid,
        );
        final batch = _db.batch();
        batch.set(agencyRef, {
          ...agency.toMap(),
          'createdAt': FieldValue.serverTimestamp(),
        });
        batch.set(FirestorePaths.joinCodeDoc(_db, code), {
          'agencyId': agencyRef.id,
        });
        batch.set(FirestorePaths.userDoc(_db, uid), {
          ...appUser.toMap(),
          'createdAt': FieldValue.serverTimestamp(),
        });
        return batch.commit();
      }

      try {
        await commitRegistration(initialCode);
      } on FirebaseException catch (e) {
        if (e.code == 'already-exists' || e.code == 'permission-denied') {
          await commitRegistration(_generateJoinCode());
        } else {
          rethrow;
        }
      }

      return AppSuccess(appUser);
    } on FirebaseAuthException catch (e) {
      return AppFailure(_mapError(e.code, fallback: e.message), code: e.code);
    } on FirebaseException catch (e) {
      await _cleanupOrphanUser(createdUser);
      return AppFailure(_mapError(e.code, fallback: e.message), code: e.code);
    } catch (_) {
      await _cleanupOrphanUser(createdUser);
      return const AppFailure('Gagal mendaftarkan agensi. Silakan coba lagi.');
    }
  }

  Future<AppResult<AppUser>> registerMember({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String joinCode,
  }) async {
    final normalizedCode = joinCode.trim().toUpperCase();
    if (normalizedCode.isEmpty) {
      return const AppFailure(
        'Kode agensi tidak boleh kosong.',
        code: 'invalid-join-code',
      );
    }

    User? createdUser;
    try {
      final codeSnap = await FirestorePaths.joinCodeDoc(
        _db,
        normalizedCode,
      ).get();
      final agencyId = codeSnap.data()?['agencyId'] as String?;
      if (!codeSnap.exists || agencyId == null || agencyId.isEmpty) {
        return const AppFailure(
          'Kode agensi tidak ditemukan. Periksa kembali kode undangan Anda.',
          code: 'invalid-join-code',
        );
      }

      final trimmedEmail = email.trim();
      final cred = await _auth.createUserWithEmailAndPassword(
        email: trimmedEmail,
        password: password,
      );
      createdUser = cred.user;
      if (createdUser == null) {
        return const AppFailure('Gagal membuat akun autentikasi.');
      }

      final appUser = AppUser(
        id: createdUser.uid,
        name: name.trim(),
        role: UserRole.member,
        email: trimmedEmail,
        phone: phone.trim(),
        agencyId: agencyId,
      );

      await FirestorePaths.userDoc(_db, createdUser.uid).set({
        ...appUser.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      return AppSuccess(appUser);
    } on FirebaseAuthException catch (e) {
      return AppFailure(_mapError(e.code, fallback: e.message), code: e.code);
    } on FirebaseException catch (e) {
      await _cleanupOrphanUser(createdUser);
      return AppFailure(_mapError(e.code, fallback: e.message), code: e.code);
    } catch (_) {
      await _cleanupOrphanUser(createdUser);
      return const AppFailure('Gagal mendaftarkan akun. Silakan coba lagi.');
    }
  }

  Future<AppResult<void>> signOut() async {
    try {
      await _auth.signOut();
      return const AppSuccess(null);
    } on FirebaseAuthException catch (e) {
      return AppFailure(_mapError(e.code, fallback: e.message), code: e.code);
    } on FirebaseException catch (e) {
      return AppFailure(_mapError(e.code, fallback: e.message), code: e.code);
    } catch (_) {
      return const AppFailure('Gagal keluar dari akun.');
    }
  }

  Future<AppResult<void>> updateProfile({
    required String uid,
    required String name,
    required String phone,
    String? jobTitle,
  }) async {
    try {
      final updates = <String, dynamic>{
        'name': name.trim(),
        'phone': phone.trim(),
      };
      if (jobTitle != null) {
        updates['jobTitle'] = jobTitle.trim();
      }
      await FirestorePaths.userDoc(_db, uid).update(updates);
      return const AppSuccess(null);
    } on FirebaseException catch (e) {
      return AppFailure(_mapError(e.code, fallback: e.message), code: e.code);
    } catch (_) {
      return const AppFailure('Gagal memperbarui profil.');
    }
  }

  Future<AppResult<void>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _auth.currentUser;
    final email = user?.email;
    if (user == null || email == null || email.isEmpty) {
      return const AppFailure(
        'Sesi pengguna tidak ditemukan. Silakan masuk ulang.',
      );
    }

    try {
      final credential = EmailAuthProvider.credential(
        email: email,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(newPassword);
      return const AppSuccess(null);
    } on FirebaseAuthException catch (e) {
      return AppFailure(_mapError(e.code, fallback: e.message), code: e.code);
    } on FirebaseException catch (e) {
      return AppFailure(_mapError(e.code, fallback: e.message), code: e.code);
    } catch (_) {
      return const AppFailure('Gagal mengubah kata sandi.');
    }
  }

  Future<void> _cleanupOrphanUser(User? user) async {
    if (user == null) return;
    try {
      await user.delete();
    } catch (_) {
      // Abaikan kegagalan cleanup agar error asli tetap dikembalikan ke pemanggil.
    }
  }

  static String _generateJoinCode() {
    final random = Random();
    final letters = List.generate(
      3,
      (_) => String.fromCharCode(65 + random.nextInt(26)),
    ).join();
    return '$letters${100000 + random.nextInt(900000)}';
  }

  static String _mapError(String code, {String? fallback}) => switch (code.toLowerCase()) {
    'invalid-credential' ||
    'invalid-login-credentials' ||
    'invalid_login_credentials' ||
    'wrong-password' => 'Email atau kata sandi salah.',
    'user-not-found' => 'Akun dengan email tersebut tidak ditemukan.',
    'invalid-email' => 'Format email tidak valid.',
    'user-disabled' => 'Akun ini telah dinonaktifkan.',
    'email-already-in-use' =>
      'Email sudah terdaftar. Silakan masuk atau gunakan email lain.',
    'weak-password' => 'Kata sandi terlalu lemah. Gunakan minimal 8 karakter.',
    'operation-not-allowed' => 'Metode autentikasi ini belum diaktifkan.',
    'requires-recent-login' =>
      'Silakan masuk ulang terlebih dahulu untuk melanjutkan.',
    'network-request-failed' =>
      'Koneksi internet bermasalah. Periksa jaringan Anda.',
    'too-many-requests' =>
      'Terlalu banyak percobaan. Silakan coba beberapa saat lagi.',
    'permission-denied' => 'Anda tidak memiliki izin untuk aksi ini.',
    'already-exists' => 'Data sudah terdaftar.',
    'not-found' => 'Data tidak ditemukan.',
    'unavailable' => 'Layanan sedang tidak tersedia. Silakan coba lagi.',
    _ => (fallback != null && fallback.isNotEmpty)
        ? fallback
        : 'Terjadi kesalahan. Silakan coba lagi.',
  };
}
