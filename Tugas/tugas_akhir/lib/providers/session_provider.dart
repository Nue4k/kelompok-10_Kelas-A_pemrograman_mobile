import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../data/firestore_paths.dart';
import '../data/models/models.dart';
import '../data/services/auth_service.dart';

enum SessionStatus { loading, signedOut, signedIn }

/// Menyimpan status autentikasi, profil pengguna aktif, agensi, dan daftar anggota.
class SessionProvider extends ChangeNotifier {
  SessionProvider({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _db = firestore ?? FirebaseFirestore.instance,
      _authService = AuthService(auth: auth, firestore: firestore) {
    _authSub = _auth.authStateChanges().listen(
      _onAuthChanged,
      onError: (_) {
        _resetSession(SessionStatus.signedOut);
      },
    );
  }

  static const _fallbackUser = AppUser(
    id: '',
    name: '',
    role: UserRole.member,
  );
  static const _fallbackAgency = Agency(
    id: '',
    name: '',
    tagline: 'Agensi Kreatif',
    joinCode: '',
  );

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  final AuthService _authService;

  StreamSubscription<User?>? _authSub;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _userSub;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _agencySub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _membersSub;

  SessionStatus _status = SessionStatus.loading;
  AppUser? _currentUser;
  Agency? _agency;
  List<AppUser> _members = const [];
  String? _listeningUid;
  String? _subscribedAgencyId;
  bool _disposed = false;

  SessionStatus get status => _status;
  bool get isSignedIn => _status == SessionStatus.signedIn;
  AuthService get authService => _authService;
  Agency get agency => _agency ?? _fallbackAgency;
  List<AppUser> get members => List.unmodifiable(_members);
  AppUser get currentUser => _currentUser ?? _fallbackUser;
  AppUser? get currentUserOrNull => _currentUser;
  bool get isProjectManager => _currentUser?.isProjectManager ?? false;

  /// Anggota tim (bukan PM), untuk pilihan penanggung jawab tugas.
  List<AppUser> get teamMembers =>
      _members.where((u) => u.role == UserRole.member).toList();

  AppUser? userById(String id) =>
      _members.where((u) => u.id == id).firstOrNull ??
      (_currentUser?.id == id ? _currentUser : null);

  void _onAuthChanged(User? firebaseUser) {
    if (_disposed) return;
    if (firebaseUser == null) {
      _resetSession(SessionStatus.signedOut);
      return;
    }

    if (_listeningUid == firebaseUser.uid) return;
    _cancelProfileSubs();
    _listeningUid = firebaseUser.uid;
    _subscribedAgencyId = null;
    _currentUser = null;
    _agency = null;
    _members = const [];
    _status = SessionStatus.loading;
    _notify();

    _userSub = FirestorePaths.userDoc(_db, firebaseUser.uid)
        .snapshots()
        .listen(
          _onUserSnapshot,
          onError: (_) {
            if (_disposed) return;
            _status = SessionStatus.signedOut;
            _notify();
          },
        );
  }

  void _onUserSnapshot(DocumentSnapshot<Map<String, dynamic>> snap) {
    if (_disposed) return;
    final data = snap.data();
    if (!snap.exists || data == null) {
      // Saat registrasi baru, Auth user muncul sesaat sebelum dokumen users/{uid} selesai ditulis.
      return;
    }

    final user = AppUser.fromMap(snap.id, data);
    _currentUser = user;

    if (user.agencyId.isEmpty) {
      _cancelAgencySubs();
      _subscribedAgencyId = null;
      _agency = null;
      _members = [user];
      _status = SessionStatus.signedIn;
      _notify();
      return;
    }

    if (user.agencyId != _subscribedAgencyId) {
      _subscribeAgency(user.agencyId);
    } else {
      if (_agency != null) {
        _status = SessionStatus.signedIn;
      }
      _notify();
    }
  }

  void _subscribeAgency(String agencyId) {
    _cancelAgencySubs();
    _subscribedAgencyId = agencyId;

    _agencySub = FirestorePaths.agencyDoc(_db, agencyId).snapshots().listen(
      (snap) {
        if (_disposed) return;
        final data = snap.data();
        if (snap.exists && data != null) {
          _agency = Agency.fromMap(snap.id, data);
        }
        if (_currentUser != null) {
          _status = SessionStatus.signedIn;
        }
        _notify();
      },
      onError: (_) {
        if (_disposed) return;
        if (_currentUser != null) {
          _status = SessionStatus.signedIn;
        }
        _notify();
      },
    );

    _membersSub = FirestorePaths.usersCol(_db)
        .where('agencyId', isEqualTo: agencyId)
        .snapshots()
        .listen(
          (snap) {
            if (_disposed) return;
            final list = snap.docs
                .map((d) => AppUser.fromMap(d.id, d.data()))
                .toList()
              ..sort(
                (a, b) =>
                    a.name.toLowerCase().compareTo(b.name.toLowerCase()),
              );
            _members = list;
            _notify();
          },
          onError: (_) {},
        );
  }

  void _resetSession(SessionStatus nextStatus) {
    _cancelProfileSubs();
    _listeningUid = null;
    _subscribedAgencyId = null;
    _currentUser = null;
    _agency = null;
    _members = const [];
    _status = nextStatus;
    _notify();
  }

  void _cancelProfileSubs() {
    _userSub?.cancel();
    _userSub = null;
    _cancelAgencySubs();
  }

  void _cancelAgencySubs() {
    _agencySub?.cancel();
    _agencySub = null;
    _membersSub?.cancel();
    _membersSub = null;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _authSub?.cancel();
    _cancelProfileSubs();
    super.dispose();
  }
}
