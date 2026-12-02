import 'package:wave/data/providers/audius_provider.dart';
import 'package:wave/domain/entities/album.dart';
import 'package:wave/domain/entities/track.dart';
import 'package:wave/domain/repositories/music_catalog_repository.dart';

/// Looks up [MusicProvider]s by id and forwards catalog calls to them.
class MusicProviderRegistry implements MusicCatalogRepository {
  MusicProviderRegistry({required this._providers});

  final List<MusicProvider> _providers;

  @override
  List<MusicProvider> get providers => List.unmodifiable(_providers);

  @override
  MusicProvider? providerById(String id) {
    for (final p in _providers) {
      if (p.id == id) return p;
    }
    return null;
  }

  @override
  Future<List<Track>> search(
    String providerId,
    String query, {
    int page = 0,
  }) async {
    final provider = providerById(providerId);
    if (provider == null) return [];
    return provider.search(query, page: page);
  }

  @override
  Future<List<Track>> trending(
    String providerId, {
    int page = 0,
    String? genre,
  }) async {
    final provider = providerById(providerId);
    if (provider == null) return [];
    return provider.trending(page: page, genre: genre);
  }

  @override
  Future<List<Album>> albums(
    String providerId, {
    String? query,
    int page = 0,
  }) async {
    final provider = providerById(providerId);
    if (provider == null) return [];
    return provider.albums(query: query, page: page);
  }

  @override
  Future<Album?> album(String providerId, String albumId) async =>
      providerById(providerId)?.album(albumId);

  @override
  Future<List<Track>> albumTracks(String providerId, String albumId) async {
    final provider = providerById(providerId);
    if (provider == null) return [];
    return provider.albumTracks(albumId);
  }

  @override
  Future<Uri> resolveStreamUrl(String providerId, Track track) async {
    final provider = providerById(providerId);
    if (provider == null) {
      throw StateError('Unknown music provider: $providerId');
    }
    return provider.resolveStreamUrl(track);
  }

  void close() {
    for (final provider in _providers) {
      if (provider is AudiusProvider) provider.close();
    }
  }
}
