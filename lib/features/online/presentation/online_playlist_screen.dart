import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/features/library/presentation/widgets/track_collection_screen.dart';
import 'package:wave/features/online/application/online_notifiers.dart';
import 'package:wave/i18n/tr.dart';

/// Detail screen for an online playlist / album; loads and plays its tracks.
class OnlinePlaylistScreen extends ConsumerWidget {
  const OnlinePlaylistScreen({
    super.key,
    required this.playlistId,
    required this.providerId,
  });

  final String playlistId;
  final String providerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final key = (providerId: providerId, albumId: playlistId);
    final album = ref.watch(onlineAlbumProvider(key)).asData?.value;
    final tracks = ref.watch(onlineAlbumTracksProvider(key));
    return TrackCollectionScreen(
      title: album?.title ?? 'playlists'.tr,
      subtitle: album?.artist,
      artworkUri: album?.artworkUri,
      artworkId: 'online:$providerId:$playlistId',
      icon: IconsaxPlusLinear.music_playlist,
      tracks: tracks,
      emptyText: 'emptyOnline'.tr,
      onRetry: () {
        ref.invalidate(onlineAlbumProvider(key));
        ref.invalidate(onlineAlbumTracksProvider(key));
      },
    );
  }
}
