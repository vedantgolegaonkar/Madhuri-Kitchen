import 'package:flutter/material.dart';

/// Elevation shadow tokens inspired by Stripe's soft card style.
///
/// Three levels: sm, md, lg — each uses subtle, diffused shadows
/// for a clean, premium feel.
class AppShadows {
  AppShadows._();

  /// Subtle shadow for flat cards and inputs.
  static List<BoxShadow> get sm => [
        const BoxShadow(
          color: Color(0x0A000000),
          blurRadius: 4,
          offset: Offset(0, 1),
        ),
        const BoxShadow(
          color: Color(0x06000000),
          blurRadius: 8,
          offset: Offset(0, 2),
        ),
      ];

  /// Medium shadow for elevated cards and dropdowns.
  static List<BoxShadow> get md => [
        const BoxShadow(
          color: Color(0x0D000000),
          blurRadius: 8,
          offset: Offset(0, 2),
        ),
        const BoxShadow(
          color: Color(0x08000000),
          blurRadius: 16,
          offset: Offset(0, 4),
        ),
      ];

  /// Large shadow for modals, FABs, and floating elements.
  static List<BoxShadow> get lg => [
        const BoxShadow(
          color: Color(0x14000000),
          blurRadius: 16,
          offset: Offset(0, 4),
        ),
        const BoxShadow(
          color: Color(0x0A000000),
          blurRadius: 32,
          offset: Offset(0, 8),
        ),
      ];

  /// Colored shadow (blue glow) for primary CTAs.
  static List<BoxShadow> get primaryGlow => [
        const BoxShadow(
          color: Color(0x332563EB),
          blurRadius: 16,
          offset: Offset(0, 4),
        ),
      ];
}
