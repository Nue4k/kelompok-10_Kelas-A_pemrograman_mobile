enum UserRole {
  projectManager('Project Manager'),
  member('Anggota Tim');

  const UserRole(this.label);
  final String label;
}

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.role,
    this.jobTitle = '',
  });

  final String id;
  final String name;
  final UserRole role;

  /// Keahlian anggota, misalnya "Desainer Grafis".
  final String jobTitle;

  bool get isProjectManager => role == UserRole.projectManager;

  /// Nama panggilan (kata pertama), misalnya "Zilfany".
  String get firstName => name.split(' ').first;

  /// Inisial untuk avatar, maksimal 2 huruf.
  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }
}
