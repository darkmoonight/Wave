import 'package:material_ui/material_ui.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/core/widgets/shimmer.dart';
import 'package:wave/core/widgets/shimmer_bone.dart';
import 'package:wave/features/settings/presentation/widgets/settings_card_shape.dart';

/// Shimmer placeholder while the license page loads.
class AppLicensePageShimmer extends StatelessWidget {
  /// Creates a [AppLicensePageShimmer].
  const AppLicensePageShimmer({super.key});

  /// Package tile height.
  static const _packageTileHeight = AppConstants.iconSizeXXL;

  /// Header logo bone size.
  static const _logoSize = AppConstants.iconSizeHero;

  /// Header title bone size.
  static const _titleWidth = 72.0;
  static const _titleHeight = 22.0;

  /// Header version chip bone size.
  static const _chipWidth = 56.0;
  static const _chipHeight = 20.0;

  /// Description line bones.
  static const _lineHeight = 14.0;
  static const _lineWidth = 220.0;
  static const _metaWidth = 96.0;

  /// Section header bones.
  static const _sectionIconSize = 20.0;
  static const _sectionTitleWidth = 120.0;
  static const _sectionTitleHeight = 16.0;

  /// Package tile trailing bones.
  static const _tileTitleHeight = 16.0;
  static const _tileBadgeWidth = 20.0;
  static const _tileBadgeHeight = 16.0;
  static const _tileTrailingSize = 20.0;

  /// Divider height.
  static const _dividerHeight = 1.0;

  /// Tile count for height.
  static int _tileCountForHeight(double height) {
    if (height <= _packageTileHeight) return 1;

    var count = 1;
    var used = _packageTileHeight;
    while (used + _dividerHeight + _packageTileHeight <= height) {
      count++;
      used += _dividerHeight + _packageTileHeight;
    }
    return count;
  }

  /// Tiles height.
  static double _tilesHeight(int tileCount) {
    if (tileCount <= 0) return 0;
    return tileCount * _packageTileHeight + (tileCount - 1) * _dividerHeight;
  }

  @override
  /// Builds the widget subtree.
  Widget build(BuildContext context) {
    final bone = ShimmerBone.placeholderColor(context);
    final dividerColor = SettingsCardShape.settingsDividerColor(
      Theme.of(context).colorScheme,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.spacingL,
        vertical: AppConstants.spacingM,
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: AppConstants.spacingL),
            child: MyShimmer.wrap(
              context,
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(AppConstants.spacingXL),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          ShimmerBone(
                            width: _logoSize,
                            height: _logoSize,
                            color: bone,
                            borderRadius: AppConstants.borderRadiusLarge,
                          ),
                          const SizedBox(width: AppConstants.spacingL),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ShimmerBone(
                                  width: _titleWidth,
                                  height: _titleHeight,
                                  color: bone,
                                ),
                                const SizedBox(height: AppConstants.spacingS),
                                ShimmerBone(
                                  width: _chipWidth,
                                  height: _chipHeight,
                                  color: bone,
                                  borderRadius: AppConstants.borderRadiusSmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppConstants.spacingL),
                      ShimmerBone(
                        width: double.infinity,
                        height: _lineHeight,
                        color: bone,
                      ),
                      const SizedBox(height: AppConstants.spacingS),
                      ShimmerBone(
                        width: _lineWidth,
                        height: _lineHeight,
                        color: bone,
                      ),
                      const SizedBox(height: AppConstants.spacingS),
                      Row(
                        children: [
                          ShimmerBone(
                            width: AppConstants.iconSizeSmall,
                            height: AppConstants.iconSizeSmall,
                            color: bone,
                            borderRadius: AppConstants.borderRadiusSmall,
                          ),
                          const SizedBox(width: AppConstants.spacingXS),
                          ShimmerBone(
                            width: _metaWidth,
                            height: _lineHeight,
                            color: bone,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(
              left: AppConstants.spacingL,
              bottom: AppConstants.spacingM,
            ),
            child: MyShimmer.wrap(
              context,
              Row(
                children: [
                  ShimmerBone(
                    width: _sectionIconSize,
                    height: _sectionIconSize,
                    color: bone,
                    borderRadius: AppConstants.borderRadiusSmall,
                  ),
                  const SizedBox(width: AppConstants.spacingS),
                  ShimmerBone(
                    width: _sectionTitleWidth,
                    height: _sectionTitleHeight,
                    color: bone,
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: MyShimmer.wrap(
              context,
              Card(
                margin: EdgeInsets.zero,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final tileCount = _tileCountForHeight(
                      constraints.maxHeight,
                    );
                    final usedHeight = _tilesHeight(tileCount);
                    final remainder = constraints.maxHeight - usedHeight;

                    return Column(
                      children: [
                        for (var i = 0; i < tileCount; i++) ...[
                          _PackageTileShimmer(bone: bone),
                          if (i < tileCount - 1)
                            Divider(height: 1, color: dividerColor),
                        ],
                        if (remainder > 0)
                          SizedBox(
                            height: remainder,
                            width: double.infinity,
                            child: ShimmerBone(
                              width: double.infinity,
                              height: remainder,
                              color: bone,
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PackageTileShimmer extends StatelessWidget {
  /// Creates a [_PackageTileShimmer].
  const _PackageTileShimmer({required this.bone});

  /// The bone.
  final Color bone;

  @override
  /// Builds the widget subtree.
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppLicensePageShimmer._packageTileHeight,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingL),
        child: Row(
          children: [
            ShimmerBone(
              width: AppConstants.iconSizeLarge,
              height: AppConstants.iconSizeLarge,
              color: bone,
              borderRadius: AppConstants.borderRadiusSmall,
            ),
            const SizedBox(width: AppConstants.spacingL),
            Expanded(
              child: ShimmerBone(
                width: double.infinity,
                height: AppLicensePageShimmer._tileTitleHeight,
                color: bone,
              ),
            ),
            const SizedBox(width: AppConstants.spacingS),
            ShimmerBone(
              width: AppLicensePageShimmer._tileBadgeWidth,
              height: AppLicensePageShimmer._tileBadgeHeight,
              color: bone,
            ),
            const SizedBox(width: AppConstants.spacingS),
            ShimmerBone(
              width: AppLicensePageShimmer._tileTrailingSize,
              height: AppLicensePageShimmer._tileTrailingSize,
              color: bone,
              borderRadius: AppConstants.borderRadiusSmall,
            ),
          ],
        ),
      ),
    );
  }
}
