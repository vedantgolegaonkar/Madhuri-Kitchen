import 'package:flutter/material.dart';
import '../core/theme/theme.dart';

/// Compact upcoming event card for dashboard — shows event name, date,
/// and a prominent "days remaining" badge.
class UpcomingEventCard extends StatelessWidget {
  const UpcomingEventCard({
    super.key,
    required this.eventName,
    required this.eventDate,
    required this.daysRemaining,
    this.eventType,
    this.accentColor,
    this.onTap,
  });

  final String eventName;
  final String eventDate;
  final int daysRemaining;
  final String? eventType;
  final Color? accentColor;
  final VoidCallback? onTap;

  Color get _accentColor => accentColor ?? AppColors.secondary;

  String get _daysLabel {
    if (daysRemaining == 0) return 'Today';
    if (daysRemaining == 1) return 'Tomorrow';
    return '$daysRemaining days';
  }

  Color get _daysColor {
    if (daysRemaining <= 1) return AppColors.danger;
    if (daysRemaining <= 3) return AppColors.warning;
    return AppColors.secondary;
  }

  Color get _daysBgColor {
    if (daysRemaining <= 1) return AppColors.dangerSurface;
    if (daysRemaining <= 3) return AppColors.warningSurface;
    return AppColors.secondarySurface;
  }

  @override
  Widget build(BuildContext context) {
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
            // ─── Accent date block ──────────────────────────────────
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: _accentColor.withValues(alpha: 0.08),
                borderRadius: AppSpacing.borderRadiusSm,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.event_rounded,
                    size: 20,
                    color: _accentColor,
                  ),
                ],
              ),
            ),
            AppSpacing.hSm,

            // ─── Event info ─────────────────────────────────────────
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          eventName,
                          style: AppTypography.bodyMedium.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today_rounded,
                        size: 11,
                        color: AppColors.textTertiary,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          eventDate,
                          style: AppTypography.caption.copyWith(fontSize: 11),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (eventType != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          width: 3,
                          height: 3,
                          decoration: const BoxDecoration(
                            color: AppColors.textTertiary,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            eventType!,
                            style: AppTypography.caption.copyWith(
                              fontSize: 11,
                              color: AppColors.textTertiary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            AppSpacing.hXs,

            // ─── Days remaining badge ───────────────────────────────
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: _daysBgColor,
                borderRadius: AppSpacing.borderRadiusFull,
              ),
              child: Text(
                _daysLabel,
                style: AppTypography.caption.copyWith(
                  color: _daysColor,
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
