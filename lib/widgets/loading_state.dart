import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../core/theme/theme.dart';

/// Shimmer/skeleton loading placeholder.
///
/// Provides preset variants for common loading patterns:
/// [LoadingState.card], [LoadingState.list], [LoadingState.stats].
class LoadingState extends StatelessWidget {
  const LoadingState({
    super.key,
    this.itemCount = 3,
    this.variant = LoadingVariant.list,
  });

  /// Number of placeholder items to show.
  final int itemCount;

  /// Visual variant.
  final LoadingVariant variant;

  /// Card loading placeholder.
  const LoadingState.card({super.key})
      : itemCount = 2,
        variant = LoadingVariant.card;

  /// List loading placeholder.
  const LoadingState.list({super.key, this.itemCount = 3})
      : variant = LoadingVariant.list;

  /// Stats row loading placeholder.
  const LoadingState.stats({super.key})
      : itemCount = 4,
        variant = LoadingVariant.stats;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.shimmerBase,
      highlightColor: AppColors.shimmerHighlight,
      child: _buildVariant(),
    );
  }

  Widget _buildVariant() {
    switch (variant) {
      case LoadingVariant.list:
        return _buildListShimmer();
      case LoadingVariant.card:
        return _buildCardShimmer();
      case LoadingVariant.stats:
        return _buildStatsShimmer();
    }
  }

  Widget _buildListShimmer() {
    return Column(
      children: List.generate(
        itemCount,
        (index) => Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          child: Container(
            height: 72,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: AppSpacing.borderRadiusMd,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCardShimmer() {
    return Column(
      children: List.generate(
        itemCount,
        (index) => Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          child: Container(
            height: 120,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: AppSpacing.borderRadiusMd,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatsShimmer() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: AppSpacing.sm,
        crossAxisSpacing: AppSpacing.sm,
        childAspectRatio: 1.5,
        children: List.generate(
          itemCount,
          (index) => Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: AppSpacing.borderRadiusMd,
            ),
          ),
        ),
      ),
    );
  }
}

/// Loading variant types.
enum LoadingVariant { list, card, stats }
