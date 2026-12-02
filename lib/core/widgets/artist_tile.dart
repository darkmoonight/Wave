import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/core/widgets/artwork_image.dart';
import 'package:wave/domain/entities/artist.dart';
import 'package:wave/i18n/display_names.dart';

/// List row for an artist with avatar and counts.
class ArtistTile extends StatelessWidget {
  const ArtistTile({
    super.key,
    required this.artist,
    this.onTap,
    this.onLongPress,
  });

  final Artist artist;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final name = displayArtistName(artist.name);
    return ListTile(
      onTap: onTap,
      onLongPress: onLongPress,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppConstants.spacingL,
        vertical: AppConstants.spacingXS,
      ),
      leading: ArtworkImage(
        uri: artist.artworkUri,
        id: artist.id,
        size: AppConstants.artworkSizeM,
        borderRadius: AppConstants.artworkSizeM / 2,
        icon: IconsaxPlusLinear.user,
      ),
      title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(tracksCountLabel(artist.trackCount)),
    );
  }
}
