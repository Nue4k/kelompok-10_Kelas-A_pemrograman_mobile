import 'package:flutter/material.dart';

/// Palet warna CreaFlow, diambil dari desain Figma.
abstract final class AppColors {
  // Warna utama
  static const primary = Color(0xFF1E88E5);
  static const primaryDark = Color(0xFF1565C0);
  static const sky = Color(0xFF55C1E3);
  static const teal = Color(0xFF3EE6D5);
  static const tealDark = Color(0xFF16C2B0);

  // Teks
  static const textPrimary = Color(0xFF1F2937);
  static const textSecondary = Color(0xFF6B7280);
  static const textHint = Color(0xFFB0B7C3);

  // Permukaan & garis
  static const surface = Colors.white;
  static const background = Color(0xFFF4FAFD);
  static const border = Color(0xFFE5E7EB);
  static const inputBorder = Color(0xFF3BC9DB);
  static const navInactive = Color(0xFFB0B7C3);
  static const progressTrack = Color(0xFFD9D9D9);

  // Status tugas (kartu statistik di Beranda)
  static const inProgress = Color(0xFF1F5FAE);
  static const inProgressBg = Color(0xFFEAF3FF);
  static const draft = Color(0xFF9B51E0);
  static const draftBg = Color(0xFFF5EDFF);
  static const done = Color(0xFF27C07D);
  static const doneBg = Color(0xFFE9FBF3);
  static const cancelled = Color(0xFFF2711C);
  static const cancelledBg = Color(0xFFFFF1E7);
  static const review = Color(0xFFB7791F);
  static const reviewBg = Color(0xFFFFF4B8);

  // Prioritas
  static const priorityHigh = Color(0xFFE5484D);
  static const priorityHighBg = Color(0xFFFFE4E6);
  static const priorityMedium = Color(0xFF3B9CE0);
  static const priorityMediumBg = Color(0xFFE0F2FE);
  static const priorityLow = Color(0xFF27C07D);
  static const priorityLowBg = Color(0xFFE9FBF3);

  static const danger = Color(0xFFE53935);

  /// Warna aksen garis kiri pada kartu workspace, dipakai bergiliran.
  static const workspaceAccents = [
    Color(0xFF9B51E0),
    Color(0xFFF2711C),
    Color(0xFF1E88E5),
    Color(0xFF27C07D),
    Color(0xFFE5484D),
  ];

  // Gradasi
  /// Header halaman (tosca di atas, biru di bawah).
  static const headerGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF3EE8D6), Color(0xFF63A9EC)],
  );

  /// Tombol utama seperti "Buat" dan "Unggah".
  static const buttonGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFF17C9B4), Color(0xFF1EA7E8)],
  );

  /// Isi progress bar.
  static const progressGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFF1E9BF0), Color(0xFF2BD9B9)],
  );

  /// Latar halaman yang lembut (biru muda - mint - putih).
  static const backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFFEFF7FF),
      Color(0xFFCFF6EE),
      Color(0xFFE6F0FF),
      Color(0xFFF8FFFD),
    ],
    stops: [0.0, 0.35, 0.7, 1.0],
  );
}
