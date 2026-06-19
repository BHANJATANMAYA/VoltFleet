import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

abstract class AppTextStyles {
  AppTextStyles._();

  static TextStyle get displayLarge => GoogleFonts.spaceGrotesk(
        color: AppColors.textPrimary,
        fontSize: 32.0,
        fontWeight: FontWeight.bold,
      );

  static TextStyle get displayMedium => GoogleFonts.spaceGrotesk(
        color: AppColors.textPrimary,
        fontSize: 24.0,
        fontWeight: FontWeight.bold,
      );

  static TextStyle get displaySmall => GoogleFonts.spaceGrotesk(
        color: AppColors.textPrimary,
        fontSize: 20.0,
        fontWeight: FontWeight.bold,
      );

  static TextStyle get headingLarge => GoogleFonts.spaceGrotesk(
        color: AppColors.textPrimary,
        fontSize: 18.0,
        fontWeight: FontWeight.w600,
      );

  static TextStyle get headingMedium => GoogleFonts.spaceGrotesk(
        color: AppColors.textPrimary,
        fontSize: 16.0,
        fontWeight: FontWeight.w600,
      );

  static TextStyle get bodyLarge => GoogleFonts.inter(
        color: AppColors.textPrimary,
        fontSize: 16.0,
        fontWeight: FontWeight.normal,
      );

  static TextStyle get bodyMedium => GoogleFonts.inter(
        color: AppColors.textSecondary,
        fontSize: 14.0,
        fontWeight: FontWeight.normal,
      );

  static TextStyle get bodySmall => GoogleFonts.inter(
        color: AppColors.textMuted,
        fontSize: 12.0,
        fontWeight: FontWeight.normal,
      );

  static TextStyle get labelLarge => GoogleFonts.inter(
        color: AppColors.textPrimary,
        fontSize: 14.0,
        fontWeight: FontWeight.w500,
      );

  static TextStyle get labelMedium => GoogleFonts.inter(
        color: AppColors.textSecondary,
        fontSize: 13.0,
        fontWeight: FontWeight.w500,
      );

  static TextStyle get labelSmall => GoogleFonts.inter(
        color: AppColors.textMuted,
        fontSize: 11.0,
        fontWeight: FontWeight.w500,
      );

  static TextStyle get statNumber => GoogleFonts.spaceGrotesk(
        color: AppColors.textPrimary,
        fontSize: 32.0,
        fontWeight: FontWeight.bold,
      );

  static TextStyle get batteryText => GoogleFonts.spaceGrotesk(
        color: AppColors.textPrimary,
        fontSize: 36.0,
        fontWeight: FontWeight.bold,
      );
}
