import 'package:flutter/material.dart';
import '../core/theme/theme.dart';

/// Full-width primary action button with loading state, icon support,
/// and a subtle blue glow on hover/press.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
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
    final button = AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        borderRadius: AppSpacing.borderRadiusSm,
        boxShadow: onPressed != null && !isLoading
            ? AppShadows.primaryGlow
            : null,
      ),
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.secondary,
          foregroundColor: AppColors.textOnSecondary,
          disabledBackgroundColor: AppColors.disabled,
          disabledForegroundColor: AppColors.textTertiary,
          elevation: 0,
          padding: EdgeInsets.symmetric(
            horizontal: isSmall ? AppSpacing.md : AppSpacing.xl,
            vertical: isSmall ? AppSpacing.xs : AppSpacing.sm + 2,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: AppSpacing.borderRadiusSm,
          ),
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
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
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
                      color: AppColors.textOnSecondary,
                      fontSize: isSmall ? 12 : 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
      ),
    );

    return button;
  }
}
