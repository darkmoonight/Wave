import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/features/library/application/library_notifiers.dart';
import 'package:wave/features/library/presentation/widgets/track_collection_screen.dart';
import 'package:wave/i18n/display_names.dart';

/// Artist detail with its tracks.
class ArtistDetailScreen extends ConsumerWidget {
  const ArtistDetailScreen({super.key, required this.artistId});

  final String artistId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final artist = ref.watch(artistByIdProvider(artistId)).asData?.value;
    return TrackCollectionScreen(
      title: displayArtistName(artist?.name ?? ''),
      artworkUri: artist?.artworkUri,
      artworkId: artistId,
      icon: IconsaxPlusLinear.user,
      tracks: ref.watch(artistTracksProvider(artistId)),
      onRetry: () => ref.invalidate(artistTracksProvider(artistId)),
    );
  }
}
