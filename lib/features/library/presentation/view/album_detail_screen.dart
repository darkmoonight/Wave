import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/features/library/application/library_notifiers.dart';
import 'package:wave/features/library/presentation/widgets/track_collection_screen.dart';
import 'package:wave/i18n/tr.dart';
import 'package:wave/i18n/display_names.dart';

/// Album detail with its track list and play actions.
class AlbumDetailScreen extends ConsumerWidget {
  const AlbumDetailScreen({super.key, required this.albumId});

  final String albumId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final album = ref.watch(albumByIdProvider(albumId)).asData?.value;
    return TrackCollectionScreen(
      title: album == null ? 'albums'.tr : displayAlbumTitle(album.title),
      subtitle: album == null ? null : displayArtistName(album.artist),
      artworkUri: album?.artworkUri,
      artworkId: albumId,
      icon: IconsaxPlusLinear.music_square,
      tracks: ref.watch(albumTracksProvider(albumId)),
      onRetry: () => ref.invalidate(albumTracksProvider(albumId)),
    );
  }
}
