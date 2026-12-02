import 'package:wave/domain/entities/album.dart';
import 'package:wave/domain/entities/track.dart';

/// Abstraction over online music backends (Audius, Subsonic, …).
abstract interface class MusicProvider {
  String get id;
  String get displayName;

  /// Genre names accepted by [trending]'s `genre` filter.
  List<String> get genres;

  Future<List<Track>> search(String query, {int page = 0});
  Future<List<Track>> trending({int page = 0, String? genre});

  /// Albums / playlists, optionally filtered by [query]; trending when empty.
  Future<List<Album>> albums({String? query, int page = 0});

  /// Loads a single album / playlist; null when it does not exist.
  Future<Album?> album(String albumId);

  /// Tracks contained in an album / playlist.
  Future<List<Track>> albumTracks(String albumId);

  Future<Uri> resolveStreamUrl(Track track);
}

/// Catalog access across [MusicProvider]s, addressed by provider id.
abstract interface class MusicCatalogRepository {
  List<MusicProvider> get providers;
  MusicProvider? providerById(String id);
  Future<List<Track>> search(String providerId, String query, {int page = 0});
  Future<List<Track>> trending(
    String providerId, {
    int page = 0,
    String? genre,
  });
  Future<List<Album>> albums(String providerId, {String? query, int page = 0});
  Future<Album?> album(String providerId, String albumId);
  Future<List<Track>> albumTracks(String providerId, String albumId);
  Future<Uri> resolveStreamUrl(String providerId, Track track);
}
