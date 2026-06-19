import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Centralised typography definitions for the VoltFleet design system.
///
/// Two typefaces are used throughout the app:
/// • **Space Grotesk** — headings, display text, and numeric metrics.
/// • **Inter** — body copy, labels, inputs, and UI chrome.
abstract final class AppTextStyles {
  AppTextStyles._();

  // ---------------------------------------------------------------------------
  // Display styles  (Space Grotesk — headings)
  // ---------------------------------------------------------------------------

  /// Hero-size display used for the app name on the login screen.
  static TextStyle get displayLarge => GoogleFonts.spaceGrotesk(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
        letterSpacing: -0.5,
        height: 1.1,
      );

  /// Section headings and large card titles.
  static TextStyle get displayMedium => GoogleFonts.spaceGrotesk(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
        letterSpacing: -0.3,
        height: 1.2,
      );

  /// Sub-section headings, modal titles.
  static TextStyle get displaySmall => GoogleFonts.spaceGrotesk(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
        height: 1.3,
      );

  // ---------------------------------------------------------------------------
  // Headline styles  (Space Grotesk)
  // ---------------------------------------------------------------------------

  /// Dashboard metric values (large numbers).
  static TextStyle get headlineLarge => GoogleFonts.spaceGrotesk(
        fontSize: 36,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
        letterSpacing: -0.5,
      );

  /// Card header rows, list-tile primary text.
  static TextStyle get headlineMedium => GoogleFonts.spaceGrotesk(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
        height: 1.3,
      );

  /// Compact numeric stat labels.
  static TextStyle get headlineSmall => GoogleFonts.spaceGrotesk(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      );

  // ---------------------------------------------------------------------------
  // Title styles  (Inter — UI chrome)
  // ---------------------------------------------------------------------------

  /// AppBar / page title.
  static TextStyle get titleLarge => GoogleFonts.inter(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
        letterSpacing: 0.15,
      );

  /// Section labels, dialog titles.
  static TextStyle get titleMedium => GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: AppColors.textPrimary,
        letterSpacing: 0.15,
      );

  /// Small labels, tab bar items.
  static TextStyle get titleSmall => GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: AppColors.textPrimary,
        letterSpacing: 0.1,
      );

  // ---------------------------------------------------------------------------
  // Body styles  (Inter — body copy)
  // ---------------------------------------------------------------------------

  /// Primary paragraph / description text.
  static TextStyle get bodyLarge => GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: AppColors.textPrimary,
        height: 1.5,
      );

  /// Default body text — list items, card descriptions.
  static TextStyle get bodyMedium => GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: AppColors.textSecondary,
        height: 1.5,
      );

  /// Small supporting text, metadata rows.
  static TextStyle get bodySmall => GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: AppColors.textSecondary,
        height: 1.4,
      );

  // ---------------------------------------------------------------------------
  // Label styles  (Inter — compact UI elements)
  // ---------------------------------------------------------------------------

  /// Button label — primary and outlined buttons.
  static TextStyle get labelLarge => GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
        letterSpacing: 0.1,
      );

  /// Chip labels, badge text, input labels.
  static TextStyle get labelMedium => GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: AppColors.textPrimary,
        letterSpacing: 0.5,
      );

  /// Overlines, helper text, timestamps.
  static TextStyle get labelSmall => GoogleFonts.inter(
        fontSize: 11,
        fontWeight: FontWeight.w400,
        color: AppColors.textSecondary,
        letterSpacing: 0.5,
      );

  // ---------------------------------------------------------------------------
  // Specialised / semantic styles
  // ---------------------------------------------------------------------------

  /// Accent-coloured link text.
  static TextStyle get link => GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: AppColors.accent,
        decoration: TextDecoration.underline,
        decorationColor: AppColors.accent,
      );

  /// Error message text shown beneath form fields.
  static TextStyle get error => GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: AppColors.error,
        height: 1.4,
      );

  /// Input field hint / label text.
  static TextStyle get inputLabel => GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: AppColors.textHint,
      );

  /// Numeric accent values in metric / stat widgets (Space Grotesk).
  static TextStyle get metricValue => GoogleFonts.spaceGrotesk(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: AppColors.accent,
        letterSpacing: -0.5,
      );

  /// Status badge text.
  static TextStyle get statusBadge => GoogleFonts.inter(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.8,
      );
}
