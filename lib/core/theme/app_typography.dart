import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Application typography hierarchy using the Inter font family.
///
/// Display    — 32 / Bold
/// H1         — 26 / Bold
/// H2         — 22 / SemiBold
/// H3         — 18 / SemiBold
/// Title      — 16 / SemiBold
/// Body       — 14 / Regular
/// BodyMedium — 14 / Medium
/// Label      — 13 / Medium
/// Caption    — 12 / Regular
/// Overline   — 11 / SemiBold
class AppTypography {
  AppTypography._();

  static String? get _fontFamily => GoogleFonts.inter().fontFamily;

  // ─── Display ────────────────────────────────────────────────────────
  static TextStyle get display => TextStyle(
        fontFamily: _fontFamily,
        fontSize: 32,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: -0.5,
        color: AppColors.textPrimary,
      );

  // ─── Headings ───────────────────────────────────────────────────────
  static TextStyle get h1 => TextStyle(
        fontFamily: _fontFamily,
        fontSize: 26,
        fontWeight: FontWeight.w700,
        height: 1.3,
        letterSpacing: -0.3,
        color: AppColors.textPrimary,
      );

  static TextStyle get h2 => TextStyle(
        fontFamily: _fontFamily,
        fontSize: 22,
        fontWeight: FontWeight.w600,
        height: 1.3,
        letterSpacing: -0.2,
        color: AppColors.textPrimary,
      );

  static TextStyle get h3 => TextStyle(
        fontFamily: _fontFamily,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 1.35,
        color: AppColors.textPrimary,
      );

  // ─── Title ──────────────────────────────────────────────────────────
  static TextStyle get title => TextStyle(
        fontFamily: _fontFamily,
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.4,
        color: AppColors.textPrimary,
      );

  // ─── Body ───────────────────────────────────────────────────────────
  static TextStyle get body => TextStyle(
        fontFamily: _fontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: AppColors.textPrimary,
      );

  static TextStyle get bodyMedium => TextStyle(
        fontFamily: _fontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 1.5,
        color: AppColors.textPrimary,
      );

  // ─── Label ──────────────────────────────────────────────────────────
  static TextStyle get label => TextStyle(
        fontFamily: _fontFamily,
        fontSize: 13,
        fontWeight: FontWeight.w500,
        height: 1.4,
        color: AppColors.textPrimary,
      );

  // ─── Caption ────────────────────────────────────────────────────────
  static TextStyle get caption => TextStyle(
        fontFamily: _fontFamily,
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: AppColors.textSecondary,
      );

  // ─── Overline ───────────────────────────────────────────────────────
  static TextStyle get overline => TextStyle(
        fontFamily: _fontFamily,
        fontSize: 11,
        fontWeight: FontWeight.w600,
        height: 1.5,
        letterSpacing: 0.8,
        color: AppColors.textTertiary,
      );
}
