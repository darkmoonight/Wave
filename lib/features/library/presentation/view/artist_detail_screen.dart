import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/domain/entities/artist.dart';
import 'package:wave/features/library/application/library_notifiers.dart';
import 'package:wave/features/library/presentation/widgets/track_collection_screen.dart';
import 'package:wave/i18n/display_names.dart';

class ArtistDetailScreen extends ConsumerWidget {
  const ArtistDetailScreen({super.key, required this.artistId});

  final String artistId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final artists = ref.watch(libraryArtistsProvider).asData?.value ?? const [];
    final Artist? artist = artists
        .where((a) => a.id.toLowerCase() == artistId.toLowerCase())
        .firstOrNull;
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
