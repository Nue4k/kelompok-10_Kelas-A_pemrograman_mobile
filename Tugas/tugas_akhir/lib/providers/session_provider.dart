import 'package:flutter/foundation.dart';

import '../data/dummy/dummy_data.dart';
import '../data/models/models.dart';

/// Menyimpan agensi, daftar anggota, dan pengguna yang sedang login.
///
/// Karena halaman login belum dibuat, pengguna default adalah Project Manager.
/// Gunakan [switchRole] untuk mencoba tampilan sebagai anggota tim.
class SessionProvider extends ChangeNotifier {
  SessionProvider({
    Agency? agency,
    List<AppUser>? members,
    String? currentUserId,
  }) : _agency = agency ?? DummyData.agency,
       _members = List.of(members ?? DummyData.users) {
    _currentUser = _members.firstWhere(
      (u) => u.id == (currentUserId ?? DummyData.pmId),
      orElse: () => _members.first,
    );
  }

  final Agency _agency;
  final List<AppUser> _members;
  late AppUser _currentUser;

  Agency get agency => _agency;
  List<AppUser> get members => List.unmodifiable(_members);
  AppUser get currentUser => _currentUser;
  bool get isProjectManager => _currentUser.isProjectManager;

  /// Anggota tim (bukan PM), untuk pilihan penanggung jawab tugas.
  List<AppUser> get teamMembers =>
      _members.where((u) => u.role == UserRole.member).toList();

  AppUser? userById(String id) => _members.where((u) => u.id == id).firstOrNull;

  /// Ganti antara akun PM dan anggota pertama (khusus mode demo).
  void switchRole() {
    _currentUser = isProjectManager
        ? teamMembers.first
        : _members.firstWhere((u) => u.isProjectManager);
    notifyListeners();
  }
}
