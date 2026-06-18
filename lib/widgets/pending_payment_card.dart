import 'package:flutter/material.dart';
import '../core/theme/theme.dart';

/// Pending payment summary card for the dashboard — shows a payment
/// category with amount and an icon.
class PendingPaymentCard extends StatelessWidget {
  const PendingPaymentCard({
    super.key,
    required this.label,
    required this.amount,
    required this.icon,
    this.iconColor,
    this.iconBackgroundColor,
    this.onTap,
  });

  final String label;
  final String amount;
  final IconData icon;
  final Color? iconColor;
  final Color? iconBackgroundColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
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
        child: Row(
          children: [
            // ─── Icon ─────────────────────────────────────────────
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconBackgroundColor ?? AppColors.dangerSurface,
                borderRadius: AppSpacing.borderRadiusSm,
              ),
              child: Icon(
                icon,
                size: 18,
                color: iconColor ?? AppColors.dangerDark,
              ),
            ),
            AppSpacing.hSm,

            // ─── Label ────────────────────────────────────────────
            Expanded(
              child: Text(
                label,
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),

            // ─── Amount ───────────────────────────────────────────
            Text(
              amount,
              style: AppTypography.title.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),

            if (onTap != null) ...[
              const SizedBox(width: 4),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: AppColors.textTertiary,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
