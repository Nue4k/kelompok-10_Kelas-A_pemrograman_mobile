import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary gradient — teal-to-cyan
  static const Color primary = Color(0xFF00D3A1);
  static const Color primaryDark = Color(0xFF00B88A);
  static const Color secondary = Color(0xFF17A1FA);

  // Accent purple
  static const Color accent = Color(0xFFA7A2FF);

  // Gradient stops
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF00D3A1), Color(0xFF17A1FA)],
  );

  static const LinearGradient headerGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF00D3A1), Color(0xFF17A1FA)],
  );

  // Backgrounds
  static const Color background = Color(0xFFF5F7FA);
  static const Color surface = Colors.white;
  static const Color cardBackground = Colors.white;

  // Text
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textOnPrimary = Colors.white;
  static const Color textHint = Color(0xFFB0B8C4);

  // Status colors
  static const Color statusTodo = Color(0xFF9CA3AF);
  static const Color statusInProgress = Color(0xFF17A1FA);
  static const Color statusInReview = Color(0xFFF59E0B);
  static const Color statusRevision = Color(0xFFEF4444);
  static const Color statusDone = Color(0xFF10B981);

  // Priority colors
  static const Color priorityLow = Color(0xFF10B981);
  static const Color priorityMedium = Color(0xFFF59E0B);
  static const Color priorityHigh = Color(0xFFEF4444);

  // Input / Border
  static const Color border = Color(0xFFE5E7EB);
  static const Color focusBorder = Color(0xFF00D3A1);

  // Divider
  static const Color divider = Color(0xFFF3F4F6);

  // Error
  static const Color error = Color(0xFFEF4444);

  // Shadow
  static const Color shadow = Color(0x1A000000);

  // Stats card colors
  static const Color statBlue = Color(0xFFEBF5FF);
  static const Color statBlueFg = Color(0xFF17A1FA);
  static const Color statPurple = Color(0xFFF3F0FF);
  static const Color statPurpleFg = Color(0xFFA7A2FF);
  static const Color statGreen = Color(0xFFE6FAF4);
  static const Color statGreenFg = Color(0xFF00D3A1);
  static const Color statOrange = Color(0xFFFFF4E6);
  static const Color statOrangeFg = Color(0xFFF59E0B);
}
