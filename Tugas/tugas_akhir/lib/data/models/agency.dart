/// Agensi yang didaftarkan oleh Project Manager.
/// [joinCode] dibagikan ke anggota agar bisa bergabung.
class Agency {
  const Agency({
    required this.id,
    required this.name,
    required this.tagline,
    required this.joinCode,
    this.description = '',
    this.ownerId = '',
  });

  final String id;
  final String name;
  final String tagline;
  final String joinCode;
  final String description;
  final String ownerId;

  factory Agency.fromMap(String id, Map<String, dynamic> map) {
    return Agency(
      id: id,
      name: (map['name'] as String?) ?? '',
      tagline: (map['tagline'] as String?) ?? 'Agensi Kreatif',
      joinCode: (map['joinCode'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      ownerId: (map['ownerId'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'tagline': tagline,
    'joinCode': joinCode,
    'description': description,
    'ownerId': ownerId,
  };

  Agency copyWith({
    String? name,
    String? tagline,
    String? joinCode,
    String? description,
    String? ownerId,
  }) {
    return Agency(
      id: id,
      name: name ?? this.name,
      tagline: tagline ?? this.tagline,
      joinCode: joinCode ?? this.joinCode,
      description: description ?? this.description,
      ownerId: ownerId ?? this.ownerId,
    );
  }
}
