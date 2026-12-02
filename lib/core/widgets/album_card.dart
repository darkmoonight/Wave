import 'package:material_ui/material_ui.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/core/widgets/artwork_image.dart';
import 'package:wave/domain/entities/album.dart';
import 'package:wave/i18n/display_names.dart';

/// Grid card with artwork, title, and artist for an album.
class AlbumCard extends StatelessWidget {
  const AlbumCard({
    super.key,
    required this.album,
    this.onTap,
    this.onLongPress,
    this.compact = false,
  });

  final Album album;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final title = displayAlbumTitle(album.title);
    final artist = displayArtistName(album.artist);

    if (compact) {
      return ListTile(
        onTap: onTap,
        onLongPress: onLongPress,
        leading: ArtworkImage(
          uri: album.artworkUri,
          id: album.id,
          size: AppConstants.artworkSizeM,
          borderRadius: AppConstants.borderRadiusMedium,
        ),
        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(artist, maxLines: 1, overflow: TextOverflow.ellipsis),
      );
    }

    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: ArtworkImage(
              uri: album.artworkUri,
              id: album.id,
              size: double.infinity,
              borderRadius: AppConstants.borderRadiusMedium,
            ),
          ),
          const SizedBox(height: AppConstants.spacingS),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          Text(
            artist,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
