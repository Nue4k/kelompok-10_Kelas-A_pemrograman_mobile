import 'package:flutter/material.dart';

import '../../data/models/models.dart';

/// Avatar bulat berisi inisial. Warnanya tetap untuk orang yang sama.
class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, required this.user, this.size = 36});

  /// null = pengguna tidak ditemukan (ditampilkan "?").
  final AppUser? user;
  final double size;

  static const _palette = [
    Color(0xFF1E88E5),
    Color(0xFF9B51E0),
    Color(0xFF16C2B0),
    Color(0xFFF2711C),
    Color(0xFFE5484D),
    Color(0xFF374151),
  ];

  @override
  Widget build(BuildContext context) {
    final u = user;
    final color = u == null
        ? Colors.grey
        : _palette[u.id.codeUnits.fold(0, (a, b) => a + b) % _palette.length];
    return Tooltip(
      message: u?.name ?? 'Tidak diketahui',
      child: CircleAvatar(
        radius: size / 2,
        backgroundColor: color,
        child: Text(
          u?.initials ?? '?',
          style: TextStyle(
            color: Colors.white,
            fontSize: size * 0.36,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
