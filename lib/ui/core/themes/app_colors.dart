import 'package:flutter/material.dart';

class AppColors {
  const AppColors._();

  static const Color primary = Color(0xFFFF6A1A);
  static const Color primaryHover = Color(0xFFFF8A3D);
  static const Color primaryPressed = Color(0xFFE85A0F);
  static const Color onPrimary = Color(0xFF0F0F12);

  static const Color background = Color(0xFF0B0B0E);
  static const Color surface = Color(0xFF14141A);
  static const Color surfaceElevated = Color(0xFF1B1B22);
  static const Color surfaceVariant = Color(0xFF24242C);
  static const Color outline = Color(0xFF2E2E38);
  static const Color outlineFocus = Color(0xFF3B3B47);

  static const Color textPrimary = Color(0xFFF5F5F7);
  static const Color textSecondary = Color(0xFFB0B0B8);
  static const Color textMuted = Color(0xFF7A7A85);

  static const Color error = Color(0xFFFF5454);
  static const Color success = Color(0xFF3DDC97);

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF8A3D), Color(0xFFFF6A1A), Color(0xFFE85A0F)],
  );
}
