import 'package:flutter/material.dart';

class AppColors {
  // Brand Colors
  static const Color primary = Color(0xFF00B14F);
  static const Color primaryVariantLight = Color(0xFF009944);
  static const Color primaryVariantDark = Color(0xFF00D95F);
  static const Color secondary = Color(0xFF222222);
  static const Color accentLight = Color(0xFF00D95F);
  static const Color accentDark = Color(0xFF34D399);

  // Status Colors
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningDark = Color(0xFFFBBF24);
  static const Color error = Color(0xFFEF4444);
  static const Color errorDark = Color(0xFFF87171);

  // Light Theme Colors
  static const Color backgroundLight = Color(0xFFF8F9FA);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color dividerLight = Color(0xFFE5E7EB);
  static const Color textPrimaryLight = Color(0xFF1A1A1A);
  static const Color textSecondaryLight = Color(0xFF6B7280);
  static const Color inputBackgroundLight = Color(0xFFF3F4F6);
  static const Color skeletonLight = Color(0xFFE5E7EB);
  static const Color bottomNavBgLight = Color(0xFFFFFFFF);

  // Dark Theme Colors
  static const Color backgroundDark = Color(0xFF0F1115);
  static const Color surfaceDark = Color(0xFF181B20);
  static const Color cardDark = Color(0xFF20242B);
  static const Color dividerDark = Color(0xFF2C313A);
  static const Color textPrimaryDark = Color(0xFFFFFFFF);
  static const Color textSecondaryDark = Color(0xFF9CA3AF);
  static const Color inputBackgroundDark = Color(0xFF20242B);
  static const Color skeletonDark = Color(0xFF2C313A);
  static const Color bottomNavBgDark = Color(0xFF181B20);

  // Component Colors
  static const Color bottomNavIconSelected = Color(0xFF00B14F);
  static const Color bottomNavIconUnselected = Color(0xFF9CA3AF);
  static const Color fabColor = Color(0xFF00B14F);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF00B14F), Color(0xFF00D95F)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient bannerGradient = LinearGradient(
    colors: [Color(0xFF00B14F), Color(0xFF34D399)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkGradient = LinearGradient(
    colors: [Color(0xFF181B20), Color(0xFF0F1115)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
