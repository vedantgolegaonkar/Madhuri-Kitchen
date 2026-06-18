import 'package:flutter/material.dart';

/// Application color palette.
///
/// Primary   #0F172A  (Slate 900 — deep navy)
/// Secondary #2563EB  (Blue 600 — confident blue)
/// Success   #22C55E  (Green 500)
/// Warning   #F59E0B  (Amber 500)
/// Danger    #EF4444  (Red 500)
/// Background#F8FAFC  (Slate 50)
/// Card      #FFFFFF
class AppColors {
  AppColors._();

  // ─── Primary ────────────────────────────────────────────────────────
  static const Color primary = Color(0xFF0F172A);
  static const Color primaryLight = Color(0xFF1E293B);
  static const Color primaryLighter = Color(0xFF334155);
  static const Color primarySubtle = Color(0xFF475569);
  static const Color primaryMuted = Color(0xFF64748B);

  // ─── Secondary (Brand Blue) ─────────────────────────────────────────
  static const Color secondary = Color(0xFF2563EB);
  static const Color secondaryDark = Color(0xFF1D4ED8);
  static const Color secondaryLight = Color(0xFF3B82F6);
  static const Color secondaryLighter = Color(0xFF60A5FA);
  static const Color secondarySurface = Color(0xFFDBEAFE);
  static const Color secondaryBg = Color(0xFFEFF6FF);

  // ─── Success ────────────────────────────────────────────────────────
  static const Color success = Color(0xFF22C55E);
  static const Color successDark = Color(0xFF16A34A);
  static const Color successLight = Color(0xFF4ADE80);
  static const Color successSurface = Color(0xFFDCFCE7);
  static const Color successBg = Color(0xFFF0FDF4);

  // ─── Warning ────────────────────────────────────────────────────────
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningDark = Color(0xFFD97706);
  static const Color warningLight = Color(0xFFFBBF24);
  static const Color warningSurface = Color(0xFFFEF3C7);
  static const Color warningBg = Color(0xFFFFFBEB);

  // ─── Danger ─────────────────────────────────────────────────────────
  static const Color danger = Color(0xFFEF4444);
  static const Color dangerDark = Color(0xFFDC2626);
  static const Color dangerLight = Color(0xFFF87171);
  static const Color dangerSurface = Color(0xFFFEE2E2);
  static const Color dangerBg = Color(0xFFFEF2F2);

  // ─── Neutrals & Surfaces ────────────────────────────────────────────
  static const Color background = Color(0xFFF8FAFC);
  static const Color card = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFF1F5F9);
  static const Color border = Color(0xFFE2E8F0);
  static const Color borderLight = Color(0xFFF1F5F9);
  static const Color divider = Color(0xFFE2E8F0);

  // ─── Text ───────────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textTertiary = Color(0xFF94A3B8);
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textOnSecondary = Color(0xFFFFFFFF);

  // ─── Event Types ────────────────────────────────────────────────────
  static const Color eventBirthday = Color(0xFFD946EF);    // Fuchsia 500
  static const Color eventMarriage = Color(0xFFF59E0B);    // Amber 500
  static const Color eventCorporate = Color(0xFF3B82F6);   // Blue 500
  static const Color eventHousewarming = Color(0xFF10B981); // Emerald 500
  static const Color eventReligious = Color(0xFFF97316);   // Orange 500
  static const Color eventCustom = Color(0xFF8B5CF6);      // Violet 500

  // ─── Misc ───────────────────────────────────────────────────────────
  static const Color disabled = Color(0xFFCBD5E1);
  static const Color shimmerBase = Color(0xFFE2E8F0);
  static const Color shimmerHighlight = Color(0xFFF8FAFC);
  static const Color overlay = Color(0x80000000);
  static const Color scrim = Color(0x33000000);
}
