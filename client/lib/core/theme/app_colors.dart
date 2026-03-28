import 'package:flutter/material.dart';

/// GoShield color palette — dark-first design.
class AppColors {
  AppColors._();

  // Primary
  static const Color primary = Color(0xFF6C63FF);
  static const Color primaryLight = Color(0xFF8B5CF6);
  static const Color primaryDark = Color(0xFF4F46E5);

  // Background
  static const Color bgDark = Color(0xFF0F0F23);
  static const Color bgCard = Color(0xFF1A1A3E);
  static const Color bgElevated = Color(0xFF1E1E42);
  static const Color bgInput = Color(0xFF2A2A5A);

  // Text
  static const Color textPrimary = Color(0xFFE4E4F0);
  static const Color textSecondary = Color(0xFF9999BB);
  static const Color textMuted = Color(0xFF6666AA);

  // Status
  static const Color success = Color(0xFF4ADE80);
  static const Color warning = Color(0xFFFBBF24);
  static const Color error = Color(0xFFF87171);
  static const Color info = Color(0xFF60A5FA);

  // Chat
  static const Color messageSent = Color(0xFF6C63FF);
  static const Color messageReceived = Color(0xFF1E1E42);
  static const Color online = Color(0xFF4ADE80);
  static const Color offline = Color(0xFF6666AA);

  // Gradient
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient bgGradient = LinearGradient(
    colors: [bgDark, Color(0xFF1A1A3E)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
