import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/core/widgets/artwork_image.dart';
import 'package:wave/core/widgets/now_playing_indicator.dart';
import 'package:wave/domain/entities/track.dart';
import 'package:wave/i18n/tr.dart';

/// List row for a track with artwork, metadata, and a now-playing indicator.
class TrackTile extends StatelessWidget {
  const TrackTile({
    super.key,
    required this.track,
    this.onTap,
    this.onLongPress,
    this.onMore,
    this.isPlaying = false,
    this.isSelected = false,
    this.showArtwork = true,
    this.trailing,
    this.index,
    this.enableHero = true,
  });

  final Track track;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onMore;
  final bool isPlaying;
  final bool isSelected;
  final bool showArtwork;
  final Widget? trailing;
  final int? index;

  /// Disable when the same track may appear twice on one screen.
  final bool enableHero;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final title = track.title.isEmpty ? 'unknownTitle'.tr : track.title;
    final artist = track.artist.isEmpty ? 'unknownArtist'.tr : track.artist;

    return ListTile(
      selected: isSelected,
      onTap: onTap,
      onLongPress: onLongPress,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppConstants.spacingL,
        vertical: AppConstants.spacingXS,
      ),
      leading: showArtwork
          ? ArtworkImage(
              uri: track.artworkUri,
              id: track.id,
              size: AppConstants.artworkSizeS,
              heroTag: isPlaying && enableHero ? 'artwork-${track.id}' : null,
            )
          : index == null
          ? null
          : SizedBox(
              width: 28,
              child: isPlaying
                  ? LiveNowPlayingIndicator(color: colorScheme.primary)
                  : Text(
                      '$index',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: colorScheme.onSurfaceVariant),
                    ),
            ),
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: isPlaying ? colorScheme.primary : null,
        ),
      ),
      subtitle: Text(artist, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing:
          trailing ??
          (onMore == null
              ? null
              : IconButton(
                  icon: const Icon(
                    IconsaxPlusLinear.more,
                    size: AppConstants.iconSizeMedium,
                  ),
                  onPressed: onMore,
                )),
    );
  }
}
