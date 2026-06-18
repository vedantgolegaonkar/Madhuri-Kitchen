import 'package:flutter/material.dart';
import '../core/theme/theme.dart';

/// Reminder card for the dashboard — shows a reminder with icon, title,
/// subtitle, and an optional time/date badge.
class ReminderCard extends StatelessWidget {
  const ReminderCard({
    super.key,
    required this.title,
    this.subtitle,
    this.time,
    this.icon,
    this.iconColor,
    this.iconBackgroundColor,
    this.onTap,
    this.onDismiss,
  });

  final String title;
  final String? subtitle;
  final String? time;
  final IconData? icon;
  final Color? iconColor;
  final Color? iconBackgroundColor;
  final VoidCallback? onTap;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final iColor = iconColor ?? AppColors.warningDark;
    final iBgColor = iconBackgroundColor ?? AppColors.warningSurface;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm + 2),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: AppSpacing.borderRadiusMd,
          border: Border.all(color: AppColors.border, width: 1),
          boxShadow: AppShadows.sm,
        ),
        child: Row(
          children: [
            // ─── Icon ───────────────────────────────────────────────
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iBgColor,
                borderRadius: AppSpacing.borderRadiusSm,
              ),
              child: Icon(
                icon ?? Icons.notifications_active_rounded,
                size: 18,
                color: iColor,
              ),
            ),
            AppSpacing.hSm,

            // ─── Content ────────────────────────────────────────────
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.bodyMedium.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: AppTypography.caption.copyWith(fontSize: 11),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),

            // ─── Time badge + dismiss ───────────────────────────────
            if (time != null) ...[
              AppSpacing.hXs,
              Text(
                time!,
                style: AppTypography.caption.copyWith(
                  fontSize: 11,
                  color: AppColors.textTertiary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],

            if (onDismiss != null) ...[
              const SizedBox(width: 4),
              GestureDetector(
                onTap: onDismiss,
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(
                    Icons.close_rounded,
                    size: 16,
                    color: AppColors.textTertiary,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
