import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/audio/playback_controller.dart';
import 'package:wave/core/di/core_providers.dart';
import 'package:wave/core/navigation/app_routes.dart';
import 'package:wave/core/settings/settings_persistence.dart';
import 'package:wave/core/utils/async_utils.dart';
import 'package:wave/core/utils/navigation_helper.dart';
import 'package:wave/core/utils/show_snack_bar.dart';
import 'package:wave/core/widgets/item_actions_sheet.dart';
import 'package:wave/domain/entities/playable_source.dart';
import 'package:wave/domain/entities/track.dart';
import 'package:wave/features/library/application/library_notifiers.dart';
import 'package:wave/i18n/tr.dart';

/// Builds the right [PlayableSource] for [track] (local or remote).
PlayableSource trackSource(Track track, {String? providerId}) {
  final remote = providerId ?? track.providerId;
  if (remote != null && remote.isNotEmpty) {
    return RemoteTrackSource(track, providerId: remote);
  }
  return LocalTrackSource(track);
}

/// Non-UI library operations (playback, folders, cache invalidation).
///
/// Takes a [Ref] so it can be used from notifiers and widgets alike; widgets
/// reach it through [libraryActionsProvider].
class LibraryActions {
  const LibraryActions(this._ref);

  final Ref _ref;

  /// Refreshes every library-derived provider.
  void invalidate() => invalidateLibrary(_ref);

  /// Plays [tracks] starting at [index], using the whole list as queue.
  Future<void> playTracks(List<Track> tracks, int index, {String? providerId}) {
    if (tracks.isEmpty) return Future.value();
    final sources = [
      for (final t in tracks) trackSource(t, providerId: providerId),
    ];
    return _ref
        .read(playbackControllerProvider.notifier)
        .play(sources[index.clamp(0, sources.length - 1)], queue: sources);
  }

  /// Plays [tracks] in random order.
  Future<void> shuffleTracks(List<Track> tracks) async {
    if (tracks.isEmpty) return;
    final controller = _ref.read(playbackControllerProvider.notifier);
    if (!_ref.read(playbackControllerProvider).shuffle) {
      controller.toggleShuffle();
    }
    final shuffled = List<Track>.of(tracks)..shuffle();
    await playTracks(shuffled, 0);
  }

  /// Picks a directory, persists it in settings and starts a scan.
  Future<void> addFolder() async {
    // ignore: deprecated_member_use
    final path = await FilePicker.getDirectoryPath();
    if (path == null || !_ref.mounted) return;
    final folders = _ref.read(settingsProvider).libraryFolders;
    if (folders.contains(path)) return;
    await persistSettings(
      _ref,
      (s) => s.copyWith(libraryFolders: [...s.libraryFolders, path]),
    );
    if (!_ref.mounted) return;
    await _ref.read(scanProgressProvider.notifier).scan();
  }

  /// Removes a folder from settings and rescans.
  Future<void> removeFolder(String path) async {
    await persistSettings(
      _ref,
      (s) => s.copyWith(
        libraryFolders: s.libraryFolders.where((f) => f != path).toList(),
      ),
    );
    if (!_ref.mounted) return;
    await _ref.read(libraryRepositoryProvider).removeTracksUnder(path);
    if (!_ref.mounted) return;
    invalidate();
    await _ref.read(scanProgressProvider.notifier).scan();
  }
}

/// Provider for [LibraryActions].
final libraryActionsProvider = Provider<LibraryActions>(LibraryActions.new);

/// Opens the long-press / overflow actions for a track.
void showTrackActions(
  BuildContext context,
  WidgetRef ref,
  Track track, {
  String? providerId,
  VoidCallback? onRemoveFromPlaylist,
}) {
  final controller = ref.read(playbackControllerProvider.notifier);
  final source = trackSource(track, providerId: providerId);
  final isLocal = source is LocalTrackSource;
  unawaited(
    showItemActionsSheet(
      context: context,
      title: track.title,
      subtitle: track.artist,
      artworkUri: track.artworkUri,
      artworkId: track.id,
      actions: [
        ActionTile(
          icon: IconsaxPlusLinear.play,
          label: 'play'.tr,
          onTap: () => unawaitedGuarded(
            () => controller.play(source),
            tag: 'LibraryActions',
          ),
        ),
        ActionTile(
          icon: IconsaxPlusLinear.next,
          label: 'playNext'.tr,
          onTap: () => unawaitedGuarded(
            () => controller.playNext(source),
            tag: 'LibraryActions',
          ),
        ),
        ActionTile(
          icon: IconsaxPlusLinear.row_vertical,
          label: 'addToQueue'.tr,
          onTap: () => unawaitedGuarded(
            () => controller.addToQueue(source),
            tag: 'LibraryActions',
          ),
        ),
        if (isLocal) ...[
          ActionTile(
            icon: IconsaxPlusLinear.heart,
            label: 'toggleFavorite'.tr,
            onTap: () => unawaitedGuarded(() async {
              final favs = await ref
                  .read(libraryRepositoryProvider)
                  .favorites();
              if (!context.mounted) return;
              final isFav = favs.any((t) => t.id == track.id);
              await ref
                  .read(libraryRepositoryProvider)
                  .setFavorite(track.id, !isFav);
              if (!context.mounted) return;
              ref.read(libraryActionsProvider).invalidate();
            }, tag: 'LibraryActions'),
          ),
          ActionTile(
            icon: IconsaxPlusLinear.music_playlist,
            label: 'addToPlaylist'.tr,
            onTap: () => unawaitedGuarded(
              () => showAddToPlaylistSheet(context, ref, [track.id]),
              tag: 'LibraryActions',
            ),
          ),
        ],
        if (onRemoveFromPlaylist != null)
          ActionTile(
            icon: IconsaxPlusLinear.trash,
            label: 'removeFromPlaylist'.tr,
            isDestructive: true,
            onTap: onRemoveFromPlaylist,
          ),
      ],
    ),
  );
}

/// Sheet to pick (or create) a playlist and append [trackIds].
Future<void> showAddToPlaylistSheet(
  BuildContext context,
  WidgetRef ref,
  List<String> trackIds,
) async {
  final playlists = await ref.read(libraryPlaylistsProvider.future);
  if (!context.mounted) return;
  await showItemActionsSheet(
    context: context,
    title: 'addToPlaylist'.tr,
    actions: [
      ActionTile(
        icon: IconsaxPlusLinear.add_circle,
        label: 'newPlaylist'.tr,
        onTap: () => unawaitedGuarded(() async {
          final name = await promptPlaylistName(context);
          if (name == null || !context.mounted) return;
          final repo = ref.read(libraryRepositoryProvider);
          final created = await repo.createPlaylist(name);
          await repo.addTracksToPlaylist(created.id, trackIds);
          if (!context.mounted) return;
          ref.read(libraryActionsProvider).invalidate();
          showSnackBar('addedToPlaylist'.tr);
        }, tag: 'LibraryActions'),
      ),
      for (final p in playlists)
        ActionTile(
          icon: IconsaxPlusLinear.music_playlist,
          label: p.name,
          onTap: () => unawaitedGuarded(() async {
            await ref
                .read(libraryRepositoryProvider)
                .addTracksToPlaylist(p.id, trackIds);
            if (!context.mounted) return;
            ref.read(libraryActionsProvider).invalidate();
            showSnackBar('addedToPlaylist'.tr);
          }, tag: 'LibraryActions'),
        ),
    ],
  );
}

/// Asks the user for a playlist name. Returns null when cancelled.
Future<String?> promptPlaylistName(
  BuildContext context, {
  String? initial,
}) async {
  final result = await showDialog<String>(
    context: context,
    builder: (context) => _PlaylistNameDialog(initial: initial),
  );
  if (result == null || result.isEmpty) return null;
  return result;
}

class _PlaylistNameDialog extends StatefulWidget {
  const _PlaylistNameDialog({this.initial});

  final String? initial;

  @override
  State<_PlaylistNameDialog> createState() => _PlaylistNameDialogState();
}

class _PlaylistNameDialogState extends State<_PlaylistNameDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('playlistName'.tr),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: InputDecoration(hintText: 'playlistName'.tr),
        onSubmitted: (v) => Navigator.of(context).pop(v.trim()),
      ),
      actions: [
        TextButton(
          onPressed: () => NavigationHelper.back(context),
          child: Text('cancel'.tr),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
          child: Text('save'.tr),
        ),
      ],
    );
  }
}

/// Navigates to the album detail route.
void openAlbum(BuildContext context, String albumId) =>
    unawaited(context.push<void>(AppRoutes.albumPath(albumId)));

/// Navigates to the artist detail route.
void openArtist(BuildContext context, String artistId) =>
    unawaited(context.push<void>(AppRoutes.artistPath(artistId)));
