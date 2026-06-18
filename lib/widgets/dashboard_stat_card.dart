import 'package:flutter/material.dart';
import '../core/theme/theme.dart';

/// Compact stat card for dashboards — icon, label, value, and optional trend.
class DashboardStatCard extends StatelessWidget {
  const DashboardStatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.iconColor,
    this.iconBackgroundColor,
    this.trend,
    this.trendIsPositive,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color? iconColor;
  final Color? iconBackgroundColor;

  /// e.g. "+12%" or "−3%"
  final String? trend;

  /// Whether the trend is positive (green) or negative (red).
  final bool? trendIsPositive;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final iColor = iconColor ?? AppColors.secondary;
    final iBgColor = iconBackgroundColor ?? AppColors.secondarySurface;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: AppSpacing.borderRadiusMd,
          border: Border.all(color: AppColors.border, width: 1),
          boxShadow: AppShadows.sm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // ─── Icon + Trend ─────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: iBgColor,
                    borderRadius: AppSpacing.borderRadiusSm,
                  ),
                  child: Icon(icon, size: 18, color: iColor),
                ),
                if (trend != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: trendIsPositive == true
                          ? AppColors.successBg
                          : trendIsPositive == false
                              ? AppColors.dangerBg
                              : AppColors.surface,
                      borderRadius: AppSpacing.borderRadiusFull,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (trendIsPositive != null)
                          Icon(
                            trendIsPositive!
                                ? Icons.trending_up_rounded
                                : Icons.trending_down_rounded,
                            size: 12,
                            color: trendIsPositive!
                                ? AppColors.successDark
                                : AppColors.dangerDark,
                          ),
                        if (trendIsPositive != null) const SizedBox(width: 2),
                        Text(
                          trend!,
                          style: AppTypography.caption.copyWith(
                            color: trendIsPositive == true
                                ? AppColors.successDark
                                : trendIsPositive == false
                                    ? AppColors.dangerDark
                                    : AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const Spacer(),

            // ─── Value ────────────────────────────────────────────
            Text(
              value,
              style: AppTypography.h3.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 20,
              ),
            ),
            const SizedBox(height: 2),

            // ─── Label ────────────────────────────────────────────
            Text(
              label,
              style: AppTypography.caption.copyWith(
                color: AppColors.textTertiary,
                fontSize: 11,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
