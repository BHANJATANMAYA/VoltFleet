import 'package:flutter/material.dart';

/// Centralized colour palette for the VoltFleet design system.
///
/// All colours must be referenced via this class — never use raw hex literals
/// anywhere else in the codebase.
abstract final class AppColors {
  AppColors._();

  // ---------------------------------------------------------------------------
  // Core backgrounds
  // ---------------------------------------------------------------------------

  /// Primary scaffold / page background — deep midnight navy.
  static const Color scaffoldBg = Color(0xFF0A0F1E);

  /// Surface colour for cards, sheets, and elevated containers.
  static const Color surface = Color(0xFF0F1629);

  /// Slightly lighter surface for nested or secondary containers.
  static const Color surfaceVariant = Color(0xFF141C35);

  // ---------------------------------------------------------------------------
  // Borders & dividers
  // ---------------------------------------------------------------------------

  /// Standard 1 px glassmorphism border colour.
  static const Color border = Color(0xFF1E2A45);

  /// Focused / highlighted border (used on form fields when active).
  static const Color borderFocused = accent;

  // ---------------------------------------------------------------------------
  // Accent / primary
  // ---------------------------------------------------------------------------

  /// Electric green — the primary action and highlight colour.
  static const Color accent = Color(0xFF00E676);

  /// Slightly dimmed accent for subtle highlights (e.g. chip backgrounds).
  static const Color accentDim = Color(0x2600E676); // 15 % opacity

  // ---------------------------------------------------------------------------
  // Status colours
  // ---------------------------------------------------------------------------

  /// Vehicle / driver is available and ready.
  static const Color statusAvailable = Color(0xFF00E676);

  /// Vehicle is currently charging.
  static const Color statusCharging = Color(0xFFFFB300);

  /// Vehicle is actively in use / on a trip.
  static const Color statusInUse = Color(0xFFEF5350);

  /// Vehicle is offline or unreachable.
  static const Color statusOffline = Color(0xFF546E7A);

  // ---------------------------------------------------------------------------
  // Text colours
  // ---------------------------------------------------------------------------

  /// Primary body text on dark backgrounds.
  static const Color textPrimary = Color(0xFFFFFFFF);

  /// Secondary / muted text — captions, labels, subtitles.
  static const Color textSecondary = Color(0xFF8A9BB8);

  /// Hint / placeholder text inside form fields.
  static const Color textHint = Color(0xFF4A5568);

  /// Text on accent-coloured buttons (must contrast with [accent]).
  static const Color textOnAccent = Color(0xFF0A0F1E);

  // ---------------------------------------------------------------------------
  // Semantic / feedback colours
  // ---------------------------------------------------------------------------

  /// Error / destructive actions.
  static const Color error = Color(0xFFEF5350);

  /// Warning state.
  static const Color warning = Color(0xFFFFB300);

  /// Success state (alias for [accent]).
  static const Color success = Color(0xFF00E676);

  /// Informational highlight.
  static const Color info = Color(0xFF42A5F5);

  // ---------------------------------------------------------------------------
  // Gradients
  // ---------------------------------------------------------------------------

  /// Vertical gradient applied to the login hero / splash background.
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF0D1426), Color(0xFF0A0F1E)],
  );

  /// Accent glow gradient — used in metric cards and stat widgets.
  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF00E676), Color(0xFF00B84C)],
  );

  // ---------------------------------------------------------------------------
  // Glassmorphism helpers
  // ---------------------------------------------------------------------------

  /// Semi-transparent white overlay for glass cards.
  static const Color glassOverlay = Color(0x0DFFFFFF); // ~5 % white

  /// Shadow / blur tint for bottom sheets and modals.
  static const Color glassShadow = Color(0x33000000); // 20 % black
}
