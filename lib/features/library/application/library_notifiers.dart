import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderOrFamily;
import 'package:wave/app/di/provider_refs.dart';
import 'package:wave/core/utils/debug_log.dart';
import 'package:wave/core/utils/riverpod_cache.dart';
import 'package:wave/core/widgets/sort_menu.dart';
import 'package:wave/domain/entities/album.dart';
import 'package:wave/domain/entities/artist.dart';
import 'package:wave/domain/entities/genre_bucket.dart';
import 'package:wave/domain/entities/library_folder.dart';
import 'package:wave/domain/entities/playlist.dart';
import 'package:wave/domain/entities/scan_progress.dart';
import 'package:wave/domain/entities/track.dart';

// ---------------------------------------------------------------------------
// Sorting helpers (persisted as `field` or `field:desc`)
// ---------------------------------------------------------------------------

SortOption parseSortOption(String raw) {
  final parts = raw.split(':');
  final field = SortField.values.firstWhere(
    (f) => f.name == parts.first,
    orElse: () => SortField.title,
  );
  return SortOption(field: field, ascending: parts.length < 2);
}

String encodeSortOption(SortOption option) =>
    option.ascending ? option.field.name : '${option.field.name}:desc';

int _cmp(String a, String b) => a.toLowerCase().compareTo(b.toLowerCase());

List<Track> sortTracks(List<Track> tracks, SortOption option) {
  final list = List<Track>.of(tracks);
  switch (option.field) {
    case SortField.title:
      list.sort((a, b) => _cmp(a.title, b.title));
    case SortField.artist:
      list.sort((a, b) => _cmp(a.artist, b.artist));
    case SortField.album:
      list.sort((a, b) => _cmp(a.album, b.album));
    case SortField.duration:
      list.sort(
        (a, b) => (a.duration ?? Duration.zero).compareTo(
          b.duration ?? Duration.zero,
        ),
      );
    case SortField.dateAdded:
    case SortField.playCount:
      break; // repository order == insertion order
  }
  return option.ascending ? list : list.reversed.toList();
}

List<Album> sortAlbums(List<Album> albums, SortOption option) {
  final list = List<Album>.of(albums);
  switch (option.field) {
    case SortField.artist:
      list.sort((a, b) => _cmp(a.artist, b.artist));
    case SortField.dateAdded:
      break;
    default:
      list.sort((a, b) => _cmp(a.title, b.title));
  }
  return option.ascending ? list : list.reversed.toList();
}

// ---------------------------------------------------------------------------
// Library data providers
// ---------------------------------------------------------------------------

final libraryTracksProvider = FutureProvider<List<Track>>(
  (ref) => ref.watch(libraryRepositoryProvider).getTracks(),
);

/// Tracks sorted by `settings.trackSort`.
final sortedTracksProvider = FutureProvider<List<Track>>((ref) async {
  final tracks = await ref.watch(libraryTracksProvider.future);
  final sort = ref.watch(settingsProvider.select((s) => s.trackSort));
  return sortTracks(tracks, parseSortOption(sort));
});

final libraryAlbumsProvider = FutureProvider<List<Album>>((ref) async {
  final albums = await ref.watch(libraryRepositoryProvider).getAlbums();
  final sort = ref.watch(settingsProvider.select((s) => s.albumSort));
  return sortAlbums(albums, parseSortOption(sort));
});

final libraryArtistsProvider = FutureProvider<List<Artist>>(
  (ref) => ref.watch(libraryRepositoryProvider).getArtists(),
);

final libraryGenresProvider = FutureProvider<List<GenreBucket>>(
  (ref) => ref.watch(libraryRepositoryProvider).getGenres(),
);

final libraryFoldersProvider = FutureProvider<List<LibraryFolder>>(
  (ref) => ref.watch(libraryRepositoryProvider).getFolders(),
);

final libraryPlaylistsProvider = FutureProvider<List<Playlist>>(
  (ref) => ref.watch(libraryRepositoryProvider).getPlaylists(),
);

final albumTracksProvider = FutureProvider.autoDispose
    .family<List<Track>, String>((ref, id) {
      ref.cacheFor(const Duration(seconds: 60));
      return ref.watch(libraryRepositoryProvider).getTracksForAlbum(id);
    });

final artistTracksProvider = FutureProvider.autoDispose
    .family<List<Track>, String>((ref, id) {
      ref.cacheFor(const Duration(seconds: 60));
      return ref.watch(libraryRepositoryProvider).getTracksForArtist(id);
    });

final genreTracksProvider = FutureProvider.autoDispose
    .family<List<Track>, String>((ref, genre) {
      ref.cacheFor(const Duration(seconds: 60));
      return ref.watch(libraryRepositoryProvider).getTracksForGenre(genre);
    });

final folderTracksProvider = FutureProvider.autoDispose
    .family<List<Track>, String>((ref, path) {
      ref.cacheFor(const Duration(seconds: 60));
      return ref.watch(libraryRepositoryProvider).getTracksForFolder(path);
    });

/// Tracks of a playlist, in playlist order.
final playlistTracksProvider = FutureProvider.autoDispose
    .family<List<Track>, String>((ref, playlistId) async {
      ref.cacheFor(const Duration(seconds: 60));
      final playlists = await ref.watch(libraryPlaylistsProvider.future);
      final playlist = playlists.where((p) => p.id == playlistId).firstOrNull;
      if (playlist == null) return const [];
      final all = await ref.watch(libraryTracksProvider.future);
      final byId = {for (final t in all) t.id: t};
      return [
        for (final id in playlist.trackIds)
          if (byId[id] != null) byId[id]!,
      ];
    });

final librarySearchProvider = FutureProvider.autoDispose
    .family<List<Track>, String>((ref, query) {
      ref.cacheFor(const Duration(seconds: 60));
      if (query.trim().isEmpty) return const <Track>[];
      return ref.watch(libraryRepositoryProvider).search(query.trim());
    });

/// Aggregated numbers + shelves for the Overview chip.
class LibraryOverview {
  const LibraryOverview({
    required this.trackCount,
    required this.albumCount,
    required this.artistCount,
    required this.recent,
    required this.mostPlayed,
    required this.favorites,
    required this.recentlyAdded,
  });

  final int trackCount;
  final int albumCount;
  final int artistCount;
  final List<Track> recent;
  final List<Track> mostPlayed;
  final List<Track> favorites;
  final List<Track> recentlyAdded;
}

final libraryOverviewProvider = FutureProvider<LibraryOverview>((ref) async {
  final repo = ref.watch(libraryRepositoryProvider);
  final tracks = await ref.watch(libraryTracksProvider.future);
  final albums = await ref.watch(libraryAlbumsProvider.future);
  final artists = await ref.watch(libraryArtistsProvider.future);
  return LibraryOverview(
    trackCount: tracks.length,
    albumCount: albums.length,
    artistCount: artists.length,
    recent: await repo.recent(limit: 10),
    mostPlayed: await repo.mostPlayed(limit: 10),
    favorites: await repo.favorites(),
    recentlyAdded: await repo.recentlyAdded(limit: 10),
  );
});

List<ProviderOrFamily> _libraryProviders() => [
  libraryTracksProvider,
  libraryAlbumsProvider,
  libraryArtistsProvider,
  libraryGenresProvider,
  libraryFoldersProvider,
  libraryPlaylistsProvider,
  libraryOverviewProvider,
  albumTracksProvider,
  artistTracksProvider,
  genreTracksProvider,
  folderTracksProvider,
  playlistTracksProvider,
];

/// Refreshes every library-derived provider (after scan / favorite changes).
void invalidateLibrary(Ref ref) {
  for (final p in _libraryProviders()) {
    ref.invalidate(p);
  }
}

// ---------------------------------------------------------------------------
// Scan progress
// ---------------------------------------------------------------------------

class ScanState {
  const ScanState({this.scanning = false, this.progress, this.error});

  final bool scanning;
  final ScanProgress? progress;
  final Object? error;
}

final scanProgressProvider = NotifierProvider<ScanProgressNotifier, ScanState>(
  ScanProgressNotifier.new,
);

class ScanProgressNotifier extends Notifier<ScanState> {
  StreamSubscription<ScanProgress>? _sub;
  Completer<void>? _completer;
  bool _disposed = false;

  @override
  ScanState build() {
    _disposed = false;
    ref.onDispose(() {
      _disposed = true;
      _sub?.cancel();
      final c = _completer;
      if (c != null && !c.isCompleted) c.complete();
    });
    return const ScanState();
  }

  /// Scans all configured library folders, reporting progress.
  Future<void> scan() async {
    if (state.scanning) return;
    final settings = ref.read(settingsProvider);
    if (settings.libraryFolders.isEmpty) return;
    state = const ScanState(scanning: true);
    Object? error;
    final completer = Completer<void>();
    _completer = completer;
    _sub = ref
        .read(libraryRepositoryProvider)
        .scanFoldersWithProgress(
          settings.libraryFolders,
          excluded: settings.excludedFolders,
          minTrackSeconds: settings.minTrackSeconds,
        )
        .listen(
          (p) {
            if (_disposed) return;
            if (p.error != null) error = p.error;
            state = ScanState(scanning: true, progress: p, error: error);
          },
          onError: (Object e) {
            Log.e('LibraryScan', 'scan failed', e);
            error = e;
            if (!completer.isCompleted) completer.complete();
          },
          onDone: () {
            if (!completer.isCompleted) completer.complete();
          },
          cancelOnError: true,
        );
    await completer.future;
    if (_disposed) return;
    state = ScanState(error: error);
    invalidateLibrary(ref);
  }
}
