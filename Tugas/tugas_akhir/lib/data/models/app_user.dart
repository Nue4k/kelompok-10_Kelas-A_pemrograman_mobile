enum UserRole {
  projectManager('Project Manager', 'pm'),
  member('Anggota Tim', 'member');

  const UserRole(this.label, this.value);
  final String label;
  final String value;

  static UserRole fromValue(String? value) => switch (value) {
    'pm' || 'projectManager' => UserRole.projectManager,
    _ => UserRole.member,
  };
}

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.role,
    this.jobTitle = '',
    this.email = '',
    this.phone = '',
    this.agencyId = '',
  });

  final String id;
  final String name;
  final UserRole role;

  /// Keahlian anggota, misalnya "Desainer Grafis".
  final String jobTitle;
  final String email;
  final String phone;
  final String agencyId;

  bool get isProjectManager => role == UserRole.projectManager;

  /// Nama panggilan (kata pertama), misalnya "Zilfany".
  String get firstName => name.trim().isEmpty ? 'User' : name.split(' ').first;

  /// Inisial untuk avatar, maksimal 2 huruf.
  String get initials {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '?';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  factory AppUser.fromMap(String id, Map<String, dynamic> map) {
    return AppUser(
      id: id,
      name: (map['name'] as String?) ?? '',
      role: UserRole.fromValue(map['role'] as String?),
      jobTitle: (map['jobTitle'] as String?) ?? '',
      email: (map['email'] as String?) ?? '',
      phone: (map['phone'] as String?) ?? '',
      agencyId: (map['agencyId'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'role': role.value,
    'jobTitle': jobTitle,
    'email': email,
    'phone': phone,
    'agencyId': agencyId,
  };

  AppUser copyWith({
    String? name,
    UserRole? role,
    String? jobTitle,
    String? email,
    String? phone,
    String? agencyId,
  }) {
    return AppUser(
      id: id,
      name: name ?? this.name,
      role: role ?? this.role,
      jobTitle: jobTitle ?? this.jobTitle,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      agencyId: agencyId ?? this.agencyId,
    );
  }
}
