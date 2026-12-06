import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF1D61E7);
  static const Color primaryDark = Color(0xFF406093);
  static const Color secondary = Color(0xFFE5EEFF);
  static const Color background = Color(0xFFF8F9FA);
  static const Color surface = Colors.white;
  static const Color card = Color(0xFFFFFFFF);
  static const Color cardBorder = Color(0xFFEEEEEE);
  static const Color textPrimary = Color(0xFF1F2A3A);
  static const Color textSecondary = Color(0xFF6C757D);
  static const Color success = Color(0xFF28A745);
  static const Color error = Color(0xFFDC3545);
  static const Color warning = Color(0xFFF0A202);
  static const Color divider = Color(0xFFE9ECEF);
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF3852B4), primary],
  );
}
