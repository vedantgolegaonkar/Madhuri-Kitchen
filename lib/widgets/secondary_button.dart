import 'package:flutter/material.dart';
import '../core/theme/theme.dart';

/// Outlined secondary action button — used for cancel, secondary CTAs, etc.
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.isFullWidth = true,
    this.isSmall = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool isFullWidth;
  final bool isSmall;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: isLoading ? null : onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        elevation: 0,
        padding: EdgeInsets.symmetric(
          horizontal: isSmall ? AppSpacing.md : AppSpacing.xl,
          vertical: isSmall ? AppSpacing.xs : AppSpacing.sm + 2,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: AppSpacing.borderRadiusSm,
        ),
        side: const BorderSide(color: AppColors.border, width: 1.5),
        minimumSize: isFullWidth
            ? const Size(double.infinity, 48)
            : null,
      ),
      child: isLoading
          ? SizedBox(
              height: isSmall ? 16 : 20,
              width: isSmall ? 16 : 20,
              child: const CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.secondary),
              ),
            )
          : Row(
              mainAxisSize:
                  isFullWidth ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: isSmall ? 16 : 18),
                  SizedBox(width: isSmall ? 6 : 8),
                ],
                Text(
                  label,
                  style: AppTypography.label.copyWith(
                    color: AppColors.primary,
                    fontSize: isSmall ? 12 : 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
    );
  }
}
