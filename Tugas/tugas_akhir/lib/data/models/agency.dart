/// Agensi yang didaftarkan oleh Project Manager.
/// [joinCode] dibagikan ke anggota agar bisa bergabung.
class Agency {
  const Agency({
    required this.id,
    required this.name,
    required this.tagline,
    required this.joinCode,
  });

  final String id;
  final String name;
  final String tagline;
  final String joinCode;
}
