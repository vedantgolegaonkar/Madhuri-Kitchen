import 'package:flutter/material.dart';
import '../core/theme/theme.dart';
import 'status_chip.dart';

/// Card showing event name, date/time, guest count, venue, and status.
class EventCard extends StatelessWidget {
  const EventCard({
    super.key,
    required this.eventName,
    required this.dateTime,
    this.guestCount,
    this.venue,
    this.statusLabel = 'Upcoming',
    this.statusType = StatusType.pending,
    this.eventType,
    this.onTap,
    this.accentColor,
    this.totalAmount,
    this.pendingAmount,
  });

  final String eventName;
  final String dateTime;
  final int? guestCount;
  final String? venue;
  final String statusLabel;
  final StatusType statusType;
  final String? eventType;
  final VoidCallback? onTap;
  final Color? accentColor;
  final String? totalAmount;
  final String? pendingAmount;

  @override
  Widget build(BuildContext context) {
    final accent = accentColor ?? AppColors.secondary;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: AppSpacing.borderRadiusMd,
          border: Border.all(color: AppColors.border, width: 1),
          boxShadow: AppShadows.sm,
        ),
        child: IntrinsicHeight(
          child: Row(
            children: [
              // ─── Color accent bar ───────────────────────────────────
              Container(
                width: 4,
                decoration: BoxDecoration(
                  color: accent,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(AppSpacing.radiusMd),
                    bottomLeft: Radius.circular(AppSpacing.radiusMd),
                  ),
                ),
              ),

              // ─── Content ────────────────────────────────────────────
              Expanded(
                child: Padding(
                  padding: AppSpacing.cardPadding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header row
                      Row(
                        children: [
                          if (eventType != null) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.1),
                                borderRadius: AppSpacing.borderRadiusFull,
                              ),
                              child: Text(
                                eventType!,
                                style: AppTypography.overline.copyWith(
                                  color: accent,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                            const Spacer(),
                          ],
                          StatusChip(
                            label: statusLabel,
                            statusType: statusType,
                          ),
                        ],
                      ),
                      if (eventType != null) const SizedBox(height: 8),

                      // Event name
                      Text(
                        eventName,
                        style: AppTypography.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),

                      // Meta row
                      Wrap(
                        spacing: 16,
                        runSpacing: 6,
                        children: [
                          _MetaItem(
                            icon: Icons.calendar_today_rounded,
                            text: dateTime,
                          ),
                          if (guestCount != null)
                            _MetaItem(
                              icon: Icons.people_alt_outlined,
                              text: '$guestCount guests',
                            ),
                          if (venue != null)
                            _MetaItem(
                              icon: Icons.location_on_outlined,
                              text: venue!,
                            ),
                        ],
                      ),
                      
                      // Amounts
                      if (totalAmount != null || pendingAmount != null) ...[
                        const SizedBox(height: 12),
                        const Divider(height: 1),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            if (totalAmount != null)
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Total', style: AppTypography.caption),
                                    Text(
                                      totalAmount!,
                                      style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              ),
                            if (pendingAmount != null)
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Pending', style: AppTypography.caption),
                                    Text(
                                      pendingAmount!,
                                      style: AppTypography.bodyMedium.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.dangerDark,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              // ─── Chevron ────────────────────────────────────────────
              if (onTap != null)
                const Padding(
                  padding: EdgeInsets.only(right: 12),
                  child: Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textTertiary,
                    size: 20,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: AppColors.textTertiary),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            style: AppTypography.caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
