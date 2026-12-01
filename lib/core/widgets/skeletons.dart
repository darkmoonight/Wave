import 'package:material_ui/material_ui.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/core/widgets/shimmer.dart';
import 'package:wave/core/widgets/shimmer_bone.dart';

/// One list-row placeholder: artwork bone + two text lines.
class ListTileSkeleton extends StatelessWidget {
  const ListTileSkeleton({super.key, this.circleLeading = false});

  /// When true, the leading artwork bone is circular (artists).
  final bool circleLeading;

  @override
  Widget build(BuildContext context) {
    final bone = ShimmerBone.placeholderColor(context);
    const size = AppConstants.artworkSizeM;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.spacingL,
        vertical: AppConstants.spacingS,
      ),
      child: Row(
        children: [
          ShimmerBone(
            width: size,
            height: size,
            color: bone,
            borderRadius: circleLeading
                ? size / 2
                : AppConstants.borderRadiusMedium,
          ),
          const SizedBox(width: AppConstants.spacingL),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBone(width: double.infinity, height: 14, color: bone),
                const SizedBox(height: AppConstants.spacingS),
                ShimmerBone(width: 120, height: 12, color: bone),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Vertical list of [ListTileSkeleton] rows for content loading states.
class SkeletonList extends StatelessWidget {
  const SkeletonList({
    super.key,
    this.count = 8,
    this.circleLeading = false,
    this.physics,
    this.shrinkWrap = false,
  });

  final int count;
  final bool circleLeading;
  final ScrollPhysics? physics;
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    return MyShimmer.wrap(
      context,
      ListView.builder(
        itemCount: count,
        physics: physics,
        shrinkWrap: shrinkWrap,
        itemBuilder: (_, _) => ListTileSkeleton(circleLeading: circleLeading),
      ),
    );
  }
}
