import 'package:isar_community/isar.dart';
import 'package:wave/data/datasources/local_media_scanner.dart';
import 'package:wave/data/mappers/domain_mapper.dart';
import 'package:wave/data/models/db.dart';
import 'package:wave/domain/entities/album.dart';
import 'package:wave/domain/entities/artist.dart';
import 'package:wave/domain/entities/genre_bucket.dart';
import 'package:wave/domain/entities/library_folder.dart';
import 'package:wave/domain/entities/playlist.dart';
import 'package:wave/domain/entities/scan_progress.dart';
import 'package:wave/domain/entities/track.dart';
import 'package:wave/domain/repositories/library_repository.dart';
import 'package:wave/domain/entities/unknown_labels.dart';

class IsarLibraryRepository implements LibraryRepository {
  IsarLibraryRepository(this._isar, {required this._scanner});

  final Isar _isar;
  final LocalMediaScanner _scanner;

  Stream<ScanProgress>? _activeScan;

  Stream<ScanProgress>? get activeScan => _activeScan;

  @override
  Future<List<Track>> getTracks() async {
    final rows = await _isar.trackDbs.where().findAll();
    return rows.map(DomainMapper.trackToDomain).toList();
  }

  @override
  Future<List<Album>> getAlbums() async {
    final tracks = await getTracks();
    final map = <String, Album>{};
    for (final t in tracks) {
      final key = '${t.album}|${t.artist}'.toLowerCase();
      final existing = map[key];
      if (existing == null) {
        map[key] = Album(
          id: key,
          title: t.album.isEmpty ? unknownAlbumKey : t.album,
          artist: t.artist,
          artworkUri: t.artworkUri,
          year: t.year,
          trackCount: 1,
        );
      } else {
        map[key] = existing.copyWith(trackCount: existing.trackCount + 1);
      }
    }
    return map.values.toList()
      ..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
  }

  @override
  Future<List<Artist>> getArtists() async {
    final tracks = await getTracks();
    final map = <String, Artist>{};
    for (final t in tracks) {
      final key = t.artist.toLowerCase();
      final existing = map[key];
      if (existing == null) {
        map[key] = Artist(
          id: key,
          name: t.artist.isEmpty ? unknownArtistKey : t.artist,
          artworkUri: t.artworkUri,
          trackCount: 1,
        );
      } else {
        map[key] = existing.copyWith(trackCount: existing.trackCount + 1);
      }
    }
    return map.values.toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }

  @override
  Future<List<GenreBucket>> getGenres() async {
    final rows = await _isar.trackDbs.where().findAll();
    final map = <String, int>{};
    for (final t in rows) {
      final g = t.genre.trim().isEmpty ? unknownGenreKey : t.genre.trim();
      map[g] = (map[g] ?? 0) + 1;
    }
    return [
      for (final e in map.entries)
        GenreBucket(name: e.key, trackCount: e.value),
    ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }

  @override
  Future<List<LibraryFolder>> getFolders() async {
    final rows = await _isar.trackDbs.where().findAll();
    final map = <String, int>{};
    for (final t in rows) {
      map[t.folderPath] = (map[t.folderPath] ?? 0) + 1;
    }
    return [
      for (final e in map.entries)
        LibraryFolder(path: e.key, trackCount: e.value),
    ]..sort((a, b) => a.path.compareTo(b.path));
  }

  @override
  Future<List<Playlist>> getPlaylists() async {
    final rows = await _isar.playlistDbs.where().findAll();
    return rows.map(DomainMapper.playlistToDomain).toList();
  }

  @override
  Future<List<Track>> getTracksForAlbum(String albumId) async {
    final sep = albumId.indexOf('|');
    if (sep < 0) return const [];
    final album = albumId.substring(0, sep);
    final artist = albumId.substring(sep + 1);
    final rows = await _isar.trackDbs
        .filter()
        .albumEqualTo(album, caseSensitive: false)
        .artistEqualTo(artist, caseSensitive: false)
        .findAll();
    return rows.map(DomainMapper.trackToDomain).toList();
  }

  @override
  Future<List<Track>> getTracksForArtist(String artistId) async {
    final rows = await _isar.trackDbs
        .filter()
        .artistEqualTo(artistId, caseSensitive: false)
        .findAll();
    return rows.map(DomainMapper.trackToDomain).toList();
  }

  @override
  Future<List<Track>> getTracksForGenre(String genre) async {
    if (genre == unknownGenreKey) {
      final rows = await _isar.trackDbs.filter().genreEqualTo('').findAll();
      return rows.map(DomainMapper.trackToDomain).toList();
    }
    final rows = await _isar.trackDbs.filter().genreEqualTo(genre).findAll();
    return rows.map(DomainMapper.trackToDomain).toList();
  }

  @override
  Future<List<Track>> getTracksForFolder(String folderPath) async {
    final rows = await _isar.trackDbs
        .filter()
        .folderPathEqualTo(folderPath)
        .findAll();
    return rows.map(DomainMapper.trackToDomain).toList();
  }

  @override
  Future<List<Track>> search(String query) async {
    final q = query.trim();
    if (q.isEmpty) return const [];
    final rows = await _isar.trackDbs
        .filter()
        .titleContains(q, caseSensitive: false)
        .or()
        .artistContains(q, caseSensitive: false)
        .or()
        .albumContains(q, caseSensitive: false)
        .findAll();
    return rows.map(DomainMapper.trackToDomain).toList();
  }

  @override
  Future<List<Track>> recent({int limit = 20}) async {
    final rows = await _isar.trackDbs
        .filter()
        .lastPlayedAtIsNotNull()
        .sortByLastPlayedAtDesc()
        .limit(limit)
        .findAll();
    return rows.map(DomainMapper.trackToDomain).toList();
  }

  @override
  Future<List<Track>> mostPlayed({int limit = 20}) async {
    final rows = await _isar.trackDbs
        .filter()
        .playCountGreaterThan(0)
        .sortByPlayCountDesc()
        .limit(limit)
        .findAll();
    return rows.map(DomainMapper.trackToDomain).toList();
  }

  @override
  Future<List<Track>> favorites() async {
    final rows = await _isar.trackDbs
        .filter()
        .isFavoriteEqualTo(true)
        .findAll();
    return rows.map(DomainMapper.trackToDomain).toList();
  }

  @override
  Future<List<Track>> recentlyAdded({int limit = 20}) async {
    final rows = await _isar.trackDbs
        .where()
        .sortByIndexedAtDesc()
        .limit(limit)
        .findAll();
    return rows.map(DomainMapper.trackToDomain).toList();
  }

  @override
  Future<void> setFavorite(String trackId, bool favorite) async {
    final row = await _isar.trackDbs
        .filter()
        .trackIdEqualTo(trackId)
        .findFirst();
    if (row == null) return;
    await _isar.writeTxn(() async {
      row.isFavorite = favorite;
      await _isar.trackDbs.put(row);
    });
  }

  @override
  Future<void> markPlayed(String trackId) async {
    final row = await _isar.trackDbs
        .filter()
        .trackIdEqualTo(trackId)
        .findFirst();
    if (row == null) return;
    await _isar.writeTxn(() async {
      row.playCount += 1;
      row.lastPlayedAt = DateTime.now();
      await _isar.trackDbs.put(row);
    });
  }

  @override
  Future<Playlist> createPlaylist(String name) async {
    final id = 'pl-${DateTime.now().millisecondsSinceEpoch}';
    final row = PlaylistDb()
      ..playlistId = id
      ..name = name
      ..trackIds = []
      ..createdAt = DateTime.now()
      ..updatedAt = DateTime.now();
    await _isar.writeTxn(() => _isar.playlistDbs.put(row));
    return DomainMapper.playlistToDomain(row);
  }

  @override
  Future<void> addTracksToPlaylist(
    String playlistId,
    List<String> trackIds,
  ) async {
    final row = await _isar.playlistDbs
        .filter()
        .playlistIdEqualTo(playlistId)
        .findFirst();
    if (row == null) return;
    await _isar.writeTxn(() async {
      final next = [...row.trackIds];
      for (final id in trackIds) {
        if (!next.contains(id)) next.add(id);
      }
      row.trackIds = next;
      row.updatedAt = DateTime.now();
      await _isar.playlistDbs.put(row);
    });
  }

  @override
  Future<void> removeTrackFromPlaylist(
    String playlistId,
    String trackId,
  ) async {
    final row = await _isar.playlistDbs
        .filter()
        .playlistIdEqualTo(playlistId)
        .findFirst();
    if (row == null) return;
    await _isar.writeTxn(() async {
      row.trackIds = row.trackIds.where((id) => id != trackId).toList();
      row.updatedAt = DateTime.now();
      await _isar.playlistDbs.put(row);
    });
  }

  @override
  Future<void> reorderPlaylist(String playlistId, List<String> trackIds) async {
    final row = await _isar.playlistDbs
        .filter()
        .playlistIdEqualTo(playlistId)
        .findFirst();
    if (row == null) return;
    await _isar.writeTxn(() async {
      row.trackIds = trackIds;
      row.updatedAt = DateTime.now();
      await _isar.playlistDbs.put(row);
    });
  }

  @override
  Future<void> deletePlaylist(String playlistId) async {
    await _isar.writeTxn(() async {
      await _isar.playlistDbs
          .filter()
          .playlistIdEqualTo(playlistId)
          .deleteAll();
    });
  }

  @override
  Future<void> removeTracksUnder(String path) => _isar.writeTxn(
    () => _isar.trackDbs.filter().folderPathStartsWith(path).deleteAll(),
  );

  @override
  Future<void> clearTracks() => _isar.writeTxn(() => _isar.trackDbs.clear());

  @override
  Future<void> scanFolders(List<String> folders) async {
    await scanFoldersWithProgress(
      folders,
      excluded: const [],
      minTrackSeconds: 30,
    ).drain();
  }

  @override
  Stream<ScanProgress> scanFoldersWithProgress(
    List<String> folders, {
    List<String> excluded = const [],
    int minTrackSeconds = 30,
  }) {
    final controller = _scanner.scanFolders(
      folders,
      excluded: excluded,
      minTrackSeconds: minTrackSeconds,
      onBatch: (batch) async {
        await _isar.writeTxn(() async {
          final existing = await _isar.trackDbs
              .filter()
              .anyOf(
                batch.map((t) => t.trackId),
                (q, id) => q.trackIdEqualTo(id),
              )
              .findAll();
          final byId = {for (final row in existing) row.trackId: row};
          final now = DateTime.now();
          final rows = <TrackDb>[];
          for (final t in batch) {
            final row = byId[t.trackId] ?? TrackDb();
            row.trackId = t.trackId;
            row.title = t.title;
            row.artist = t.artist;
            row.album = t.album;
            row.genre = t.genre;
            row.folderPath = t.folderPath;
            row.sourcePath = t.sourcePath;
            row.durationMs = t.durationMs;
            row.artworkPath = t.artworkPath;
            row.trackNumber = t.trackNumber;
            row.year = t.year;
            row.indexedAt ??= now;
            rows.add(row);
          }
          await _isar.trackDbs.putAll(rows);
        });
      },
    );
    _activeScan = controller;
    return controller;
  }
}
