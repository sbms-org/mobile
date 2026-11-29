import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors (Blue)
  static const Color primary = Color(0xFF1D61E7);        // Primary Sky Blue
  static const Color primaryDark = Color(0xFF406093);    // Deep Royal Blue
  static const Color secondary = Color(0xFFE5EEFF);      // Dark Blue-Gray

  // Background & Surface
  static const Color background = Color(0xFFF8F9FA);     // Light gray-white
  static const Color surface = Colors.white;
  static const Color card = Color(0xFFFFFFFF);
  static const Color cardBorder = Color(0xFFEEEEEE);

  // Text Colors
  static const Color textPrimary = Color(0xFF1F2A3A);    // Dark slate
  static const Color textSecondary = Color(0xFF6C757D);  // Muted gray

  // Status Colors
  static const Color success = Color(0xFF28A745);        
  static const Color error = Color(0xFFDC3545);          
  static const Color warning = Color(0xFFFFC107);        

  // Gradient (Deep Blue to Primary Blue)
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF3852B4),   // Dark Blue
      Color(0xFF1D61E7),   // Primary Blue
    ],
  );

  // Additional useful colors
  static const Color accentLight = Color(0xFFE8F0F7);    // Very light blue tint
  static const Color divider = Color(0xFFE9ECEF);
}
