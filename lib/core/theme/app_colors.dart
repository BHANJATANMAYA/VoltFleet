import 'package:flutter/material.dart';

abstract class AppColors {
  AppColors._();

  static const Color scaffoldBg = Color(0xFF0A0F1E); // Deep midnight navy
  static const Color surface = Color(0xFF0F1629);    // Surface card bg
  static const Color surfaceLight = Color(0xFF1E2A45); // Border / lighter card bg
  static const Color border = Color(0xFF1E2A45);
  static const Color borderGlow = Color(0x3300E676); // Glow on hover
  
  static const Color accent = Color(0xFF00E676);     // Electric green
  static const Color accentDim = Color(0xFF00B860);

  // Status Colors
  static const Color statusAvailable = Color(0xFF00E676); // Green
  static const Color statusCharging = Color(0xFFFFC107);  // Amber
  static const Color statusInUse = Color(0xFFFF5252);     // Red
  static const Color statusOffline = Color(0xFF90A4AE);   // Grey

  // Text Colors
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB0BEC5);
  static const Color textMuted = Color(0xFF607D8B);

  // Chart Colors
  static const Color chartGreen = Color(0xFF00E676);
  static const Color chartAmber = Color(0xFFFFC107);
  static const Color chartRed = Color(0xFFFF5252);
  static const Color chartBlue = Color(0xFF29B6F6);

  // Gradient Colors
  static const Color gradientStart = Color(0xFF0A0F1E);
  static const Color gradientEnd = Color(0xFF172036);

  // Helper method to get color by vehicle status
  static Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'available':
        return statusAvailable;
      case 'charging':
        return statusCharging;
      case 'in_use':
      case 'in-use':
        return statusInUse;
      case 'offline':
      default:
        return statusOffline;
    }
  }

  // Helper method to get color by battery percentage
  static Color batteryColor(int pct) {
    if (pct >= 50) {
      return statusAvailable; // Green
    } else if (pct >= 20) {
      return statusCharging;  // Amber (interpolates intermediate state)
    } else {
      return statusInUse;     // Red
    }
  }
}
