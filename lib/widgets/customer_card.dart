import 'package:flutter/material.dart';
import '../core/theme/theme.dart';
import 'status_chip.dart';

/// Card showing customer avatar, name, phone, subscription type, and status.
class CustomerCard extends StatelessWidget {
  const CustomerCard({
    super.key,
    required this.name,
    required this.phone,
    required this.monthlyAmount,
    required this.numberOfTiffins,
    this.subscriptionType,
    this.statusLabel = 'Active',
    this.statusType = StatusType.active,
    this.avatarUrl,
    this.onTap,
    this.trailing,
  });

  final String name;
  final String phone;
  final double monthlyAmount;
  final int numberOfTiffins;
  final String? subscriptionType;
  final String statusLabel;
  final StatusType statusType;
  final String? avatarUrl;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: AppSpacing.cardPadding,
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: AppSpacing.borderRadiusMd,
          border: Border.all(color: AppColors.border, width: 1),
          boxShadow: AppShadows.sm,
        ),
        child: Row(
          children: [
            // ─── Avatar ─────────────────────────────────────────────
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.secondarySurface,
                borderRadius: AppSpacing.borderRadiusSm,
              ),
              child: avatarUrl != null
                  ? ClipRRect(
                      borderRadius: AppSpacing.borderRadiusSm,
                      child: Image.network(
                        avatarUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _buildInitials(),
                      ),
                    )
                  : _buildInitials(),
            ),
            AppSpacing.hSm,

            // ─── Info ───────────────────────────────────────────────
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          style: AppTypography.title.copyWith(fontWeight: FontWeight.bold),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      StatusChip(
                        label: statusLabel,
                        statusType: statusType,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  
                  // Phone Number & Tiffins Count
                  Row(
                    children: [
                      const Icon(Icons.phone_outlined, size: 13, color: AppColors.textTertiary),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          phone,
                          style: AppTypography.caption,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Icon(Icons.layers_outlined, size: 13, color: AppColors.textTertiary),
                      const SizedBox(width: 4),
                      Text(
                        '$numberOfTiffins ${numberOfTiffins == 1 ? 'Tiffin' : 'Tiffins'}',
                        style: AppTypography.caption.copyWith(fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  
                  // Tiffin Type & Monthly Amount
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (subscriptionType != null)
                        Flexible(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.restaurant_outlined, size: 13, color: AppColors.textTertiary),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  subscriptionType!,
                                  style: AppTypography.caption,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      Text(
                        '₹${monthlyAmount.toStringAsFixed(0)}/mo',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.secondary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // ─── Trailing ───────────────────────────────────────────
            if (trailing != null) ...[
              AppSpacing.hXs,
              trailing!,
            ] else if (onTap != null) ...[
              AppSpacing.hXs,
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textTertiary,
                size: 20,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInitials() {
    final initials = name.trim().split(' ').take(2).map((w) => w.isNotEmpty ? w[0].toUpperCase() : '').join();
    return Center(
      child: Text(
        initials,
        style: AppTypography.label.copyWith(
          color: AppColors.secondary,
          fontWeight: FontWeight.w700,
          fontSize: 14,
        ),
      ),
    );
  }
}
