import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/utils/async_utils.dart';
import 'package:wave/features/library/application/library_actions.dart';
import 'package:wave/app/di/provider_refs.dart';
import 'package:wave/core/utils/navigation_helper.dart';
import 'package:wave/core/widgets/confirmation_dialog.dart';
import 'package:wave/domain/entities/playlist.dart';
import 'package:wave/features/library/application/library_notifiers.dart';
import 'package:wave/features/library/presentation/widgets/track_collection_screen.dart';
import 'package:wave/i18n/tr.dart';

class PlaylistDetailScreen extends ConsumerWidget {
  const PlaylistDetailScreen({super.key, required this.playlistId});

  final String playlistId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playlists =
        ref.watch(libraryPlaylistsProvider).asData?.value ?? const [];
    final Playlist? playlist = playlists
        .where((p) => p.id == playlistId)
        .firstOrNull;
    final repo = ref.read(libraryRepositoryProvider);

    return TrackCollectionScreen(
      title: playlist?.name ?? 'playlists'.tr,
      artworkId: playlistId,
      icon: IconsaxPlusLinear.music_playlist,
      emptyText: 'emptyPlaylist'.tr,
      tracks: ref.watch(playlistTracksProvider(playlistId)),
      onRetry: () => ref.invalidate(playlistTracksProvider(playlistId)),
      onRemoveTrack: (track) => runGuarded(() async {
        await repo.removeTrackFromPlaylist(playlistId, track.id);
        ref.read(libraryActionsProvider).invalidate();
      }, tag: 'Playlist'),
      actions: [
        IconButton(
          tooltip: 'deletePlaylist'.tr,
          icon: const Icon(IconsaxPlusLinear.trash),
          onPressed: () => unawaitedGuarded(() async {
            final ok = await showConfirmationDialog(
              context,
              title: 'deletePlaylist'.tr,
              message: playlist?.name ?? '',
            );
            if (!ok) return;
            await repo.deletePlaylist(playlistId);
            ref.read(libraryActionsProvider).invalidate();
            if (context.mounted) NavigationHelper.back(context);
          }, tag: 'Playlist'),
        ),
      ],
    );
  }
}
