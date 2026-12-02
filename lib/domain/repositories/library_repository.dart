import 'package:wave/domain/entities/album.dart';
import 'package:wave/domain/entities/artist.dart';
import 'package:wave/domain/entities/genre_bucket.dart';
import 'package:wave/domain/entities/library_folder.dart';
import 'package:wave/domain/entities/playlist.dart';
import 'package:wave/domain/entities/scan_progress.dart';
import 'package:wave/domain/entities/track.dart';

/// Local library queries, playlists, favorites, and folder scanning.
abstract interface class LibraryRepository {
  Future<List<Track>> getTracks();
  Future<List<Album>> getAlbums();
  Future<List<Artist>> getArtists();
  Future<List<GenreBucket>> getGenres();
  Future<List<LibraryFolder>> getFolders();
  Future<List<Playlist>> getPlaylists();

  /// Number of indexed tracks, without loading them.
  Future<int> countTracks();

  /// Number of distinct (album, artist) pairs, without loading tracks.
  Future<int> countAlbums();

  /// Number of distinct artists, without loading tracks.
  Future<int> countArtists();
  Future<List<Track>> getTracksForAlbum(String albumId);
  Future<List<Track>> getTracksForArtist(String artistId);
  Future<List<Track>> getTracksForGenre(String genre);
  Future<List<Track>> getTracksForFolder(String folderPath);
  Future<List<Track>> search(String query);
  Future<List<Track>> recent({int limit = 20});
  Future<List<Track>> mostPlayed({int limit = 20});
  Future<List<Track>> favorites();
  Future<List<Track>> recentlyAdded({int limit = 20});
  Future<void> setFavorite(String trackId, bool favorite);
  Future<void> markPlayed(String trackId);
  Future<Playlist> createPlaylist(String name);
  Future<void> addTracksToPlaylist(String playlistId, List<String> trackIds);
  Future<void> removeTrackFromPlaylist(String playlistId, String trackId);
  Future<void> reorderPlaylist(String playlistId, List<String> trackIds);
  Future<void> deletePlaylist(String playlistId);
  Future<void> removeTracksUnder(String path);
  Future<void> clearTracks();
  Future<void> scanFolders(List<String> folders);
  Stream<ScanProgress> scanFoldersWithProgress(
    List<String> folders, {
    List<String> excluded = const [],
    int minTrackSeconds = 30,
  });
}
