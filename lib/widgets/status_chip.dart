import 'package:flutter/material.dart';
import '../core/theme/theme.dart';

/// Status types with semantic color mapping.
enum StatusType {
  active,
  pending,
  completed,
  cancelled,
  overdue,
  paused,
  stopped,
  inquiry,
  custom,
}

/// Colored chip for displaying statuses (Active, Pending, Cancelled, etc.)
/// using semantic colors from the design system.
class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.label,
    this.statusType = StatusType.custom,
    this.backgroundColor,
    this.textColor,
    this.icon,
    this.showDot = true,
  });

  final String label;
  final StatusType statusType;
  final Color? backgroundColor;
  final Color? textColor;
  final IconData? icon;
  final bool showDot;

  Color get _backgroundColor {
    if (backgroundColor != null) return backgroundColor!;
    switch (statusType) {
      case StatusType.active:
        return AppColors.successSurface;
      case StatusType.pending:
        return AppColors.warningSurface;
      case StatusType.completed:
        return AppColors.secondarySurface;
      case StatusType.cancelled:
        return AppColors.dangerSurface;
      case StatusType.stopped:
        return AppColors.dangerSurface;
      case StatusType.overdue:
        return AppColors.dangerBg;
      case StatusType.paused:
        return AppColors.surface;
      case StatusType.inquiry:
        return AppColors.secondarySurface;
      case StatusType.custom:
        return AppColors.surface;
    }
  }

  Color get _textColor {
    if (textColor != null) return textColor!;
    switch (statusType) {
      case StatusType.active:
        return AppColors.successDark;
      case StatusType.pending:
        return AppColors.warningDark;
      case StatusType.completed:
        return AppColors.secondaryDark;
      case StatusType.cancelled:
        return AppColors.dangerDark;
      case StatusType.stopped:
        return AppColors.dangerDark;
      case StatusType.overdue:
        return AppColors.danger;
      case StatusType.paused:
        return AppColors.primaryMuted;
      case StatusType.inquiry:
        return AppColors.primary;
      case StatusType.custom:
        return AppColors.textSecondary;
    }
  }

  Color get _dotColor {
    switch (statusType) {
      case StatusType.active:
        return AppColors.success;
      case StatusType.pending:
        return AppColors.warning;
      case StatusType.completed:
        return AppColors.secondary;
      case StatusType.cancelled:
        return AppColors.danger;
      case StatusType.stopped:
        return AppColors.danger;
      case StatusType.overdue:
        return AppColors.dangerLight;
      case StatusType.paused:
        return AppColors.primaryMuted;
      case StatusType.inquiry:
        return AppColors.primary;
      case StatusType.custom:
        return AppColors.textTertiary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs + 1,
      ),
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: AppSpacing.borderRadiusFull,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot && icon == null) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: _dotColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
          ],
          if (icon != null) ...[
            Icon(icon, size: 12, color: _textColor),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: AppTypography.caption.copyWith(
              color: _textColor,
              fontWeight: FontWeight.w600,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
