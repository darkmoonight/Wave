import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/core/di/core_providers.dart';
import 'package:wave/core/navigation/route_transitions.dart';
import 'package:wave/core/network/network_error.dart';
import 'package:wave/core/utils/async_utils.dart';
import 'package:wave/core/widgets/album_card.dart';
import 'package:wave/core/widgets/artist_tile.dart';
import 'package:wave/core/widgets/async_state_views.dart';
import 'package:wave/core/widgets/skeletons.dart';
import 'package:wave/core/widgets/list_empty.dart';
import 'package:wave/core/widgets/view_mode_toggle.dart';
import 'package:wave/domain/entities/album.dart';
import 'package:wave/features/library/application/library_actions.dart';
import 'package:wave/features/library/application/library_notifiers.dart';
import 'package:wave/features/library/presentation/view/folder_detail_screen.dart';
import 'package:wave/features/library/presentation/view/genre_detail_screen.dart';
import 'package:wave/features/library/presentation/view/playlist_detail_screen.dart';
import 'package:wave/features/library/presentation/widgets/track_list_view.dart';
import 'package:wave/i18n/tr.dart';
import 'package:wave/i18n/display_names.dart';

/// Wraps an [AsyncValue] list with loading / error / add-folder empty states.
class _LibraryAsyncList<T> extends ConsumerWidget {
  const _LibraryAsyncList({
    required this.value,
    required this.onRetry,
    required this.builder,
  });

  final AsyncValue<List<T>> value;
  final VoidCallback onRetry;
  final Widget Function(List<T> items) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return value.when(
      loading: () => const SkeletonList(),
      error: (e, _) =>
          ErrorRetryStateView(message: userErrorMessage(e), onRetry: onRetry),
      data: (items) {
        if (items.isEmpty) {
          return ListEmpty(
            text: 'emptyLibrary'.tr,
            actionText: 'addFolder'.tr,
            onAction: () => unawaitedGuarded(
              () => ref.read(libraryActionsProvider).addFolder(),
              tag: 'Library',
            ),
          );
        }
        return builder(items);
      },
    );
  }
}

/// Library Tracks tab.
class LibraryTracksView extends ConsumerWidget {
  const LibraryTracksView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => _LibraryAsyncList(
    value: ref.watch(sortedTracksProvider),
    onRetry: () => ref.invalidate(libraryTracksProvider),
    builder: (tracks) => TrackListView(tracks: tracks),
  );
}

/// Library Albums tab.
class LibraryAlbumsView extends ConsumerWidget {
  const LibraryAlbumsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(
      settingsProvider.select(
        (s) => (libraryViewMode: s.libraryViewMode, gridColumns: s.gridColumns),
      ),
    );
    final grid = view.libraryViewMode == LibraryViewMode.grid.name;
    return _LibraryAsyncList<Album>(
      value: ref.watch(libraryAlbumsProvider),
      onRetry: () => ref.invalidate(libraryAlbumsProvider),
      builder: (albums) {
        if (!grid) {
          return ListView.builder(
            itemCount: albums.length,
            itemBuilder: (context, i) => AlbumCard(
              album: albums[i],
              compact: true,
              onTap: () => openAlbum(context, albums[i].id),
            ),
          );
        }
        return GridView.builder(
          padding: const EdgeInsets.all(AppConstants.spacingL),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: view.gridColumns.clamp(2, 5),
            mainAxisSpacing: AppConstants.spacingL,
            crossAxisSpacing: AppConstants.spacingL,
            childAspectRatio: 0.78,
          ),
          itemCount: albums.length,
          itemBuilder: (context, i) => AlbumCard(
            album: albums[i],
            onTap: () => openAlbum(context, albums[i].id),
          ),
        );
      },
    );
  }
}

/// Library Artists tab.
class LibraryArtistsView extends ConsumerWidget {
  const LibraryArtistsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => _LibraryAsyncList(
    value: ref.watch(libraryArtistsProvider),
    onRetry: () => ref.invalidate(libraryArtistsProvider),
    builder: (artists) => ListView.builder(
      itemCount: artists.length,
      itemBuilder: (context, i) => ArtistTile(
        artist: artists[i],
        onTap: () => openArtist(context, artists[i].id),
      ),
    ),
  );
}

/// Library Genres tab.
class LibraryGenresView extends ConsumerWidget {
  const LibraryGenresView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => _LibraryAsyncList(
    value: ref.watch(libraryGenresProvider),
    onRetry: () => ref.invalidate(libraryGenresProvider),
    builder: (genres) => ListView.builder(
      itemCount: genres.length,
      itemBuilder: (context, i) {
        final g = genres[i];
        return ListTile(
          leading: const Icon(IconsaxPlusLinear.music_filter),
          title: Text(displayGenreName(g.name)),
          subtitle: Text(tracksCountLabel(g.trackCount)),
          onTap: () => context.pushRouteSide(GenreDetailScreen(genre: g.name)),
        );
      },
    ),
  );
}

/// Library Folders tab.
class LibraryFoldersView extends ConsumerWidget {
  const LibraryFoldersView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => _LibraryAsyncList(
    value: ref.watch(libraryFoldersProvider),
    onRetry: () => ref.invalidate(libraryFoldersProvider),
    builder: (folders) => ListView.builder(
      itemCount: folders.length,
      itemBuilder: (context, i) {
        final f = folders[i];
        return ListTile(
          leading: const Icon(IconsaxPlusLinear.folder_2),
          title: Text(f.path, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text(tracksCountLabel(f.trackCount)),
          onTap: () => context.pushRouteSide(FolderDetailScreen(path: f.path)),
        );
      },
    ),
  );
}

/// Library Playlists tab.
class LibraryPlaylistsView extends ConsumerWidget {
  const LibraryPlaylistsView({super.key});

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final name = await promptPlaylistName(context);
    if (name == null || !context.mounted) return;
    await ref.read(libraryRepositoryProvider).createPlaylist(name);
    if (!context.mounted) return;
    ref.invalidate(libraryPlaylistsProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(libraryPlaylistsProvider);
    return async.when(
      loading: () => const SkeletonList(),
      error: (e, _) => ErrorRetryStateView(
        message: userErrorMessage(e),
        onRetry: () => ref.invalidate(libraryPlaylistsProvider),
      ),
      data: (playlists) {
        if (playlists.isEmpty) {
          return ListEmpty(
            text: 'emptyPlaylists'.tr,
            icon: IconsaxPlusLinear.music_playlist,
            actionText: 'newPlaylist'.tr,
            onAction: () =>
                unawaitedGuarded(() => _create(context, ref), tag: 'Library'),
          );
        }
        return ListView.builder(
          itemCount: playlists.length + 1,
          itemBuilder: (context, i) {
            if (i == 0) {
              return ListTile(
                leading: const Icon(IconsaxPlusLinear.add_circle),
                title: Text('newPlaylist'.tr),
                onTap: () => unawaitedGuarded(
                  () => _create(context, ref),
                  tag: 'Library',
                ),
              );
            }
            final p = playlists[i - 1];
            return ListTile(
              leading: const Icon(IconsaxPlusLinear.music_playlist),
              title: Text(p.name),
              subtitle: Text(tracksCountLabel(p.trackIds.length)),
              onTap: () =>
                  context.pushRouteSide(PlaylistDetailScreen(playlistId: p.id)),
            );
          },
        );
      },
    );
  }
}
