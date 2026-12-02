import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wave/core/di/core_providers.dart';
import 'package:wave/core/utils/riverpod_cache.dart';
import 'package:wave/domain/entities/album.dart';
import 'package:wave/domain/entities/track.dart';

/// Id of the online provider in use (Audius is the only provider).
final activeOnlineProviderIdProvider = Provider<String?>(
  (ref) => ref.watch(musicCatalogRepositoryProvider).providers.firstOrNull?.id,
);

/// Genre names offered by [providerId].
final onlineGenresProvider = Provider.autoDispose.family<List<String>, String>((
  ref,
  providerId,
) {
  ref.cacheFor(const Duration(seconds: 60));
  return ref
          .watch(musicCatalogRepositoryProvider)
          .providerById(providerId)
          ?.genres ??
      const [];
});

/// Trending tracks for a provider id; cached briefly.
final onlineTrendingProvider = FutureProvider.autoDispose
    .family<List<Track>, String>((ref, providerId) {
      ref.cacheFor(const Duration(seconds: 60));
      return ref.watch(musicCatalogRepositoryProvider).trending(providerId);
    });

/// Trending tracks within a genre; the key is `(providerId, genre)`.
final onlineGenreTrendingProvider = FutureProvider.autoDispose
    .family<List<Track>, ({String providerId, String genre})>(
      (ref, key) => ref
          .watch(musicCatalogRepositoryProvider)
          .trending(key.providerId, genre: key.genre),
    );

/// Albums / playlists for a provider id; cached briefly.
final onlineAlbumsProvider = FutureProvider.autoDispose
    .family<List<Album>, String>((ref, providerId) {
      ref.cacheFor(const Duration(seconds: 60));
      return ref.watch(musicCatalogRepositoryProvider).albums(providerId);
    });

/// Search within a provider; the key is `(providerId, query)`.
final onlineSearchProvider = FutureProvider.autoDispose
    .family<List<Track>, ({String providerId, String query})>((ref, key) {
      if (key.query.trim().isEmpty) return const <Track>[];
      return ref
          .watch(musicCatalogRepositoryProvider)
          .search(key.providerId, key.query.trim());
    });

/// A playlist / album from a provider; the key is `(providerId, albumId)`.
final onlineAlbumProvider = FutureProvider.autoDispose
    .family<Album?, ({String providerId, String albumId})>(
      (ref, key) => ref
          .watch(musicCatalogRepositoryProvider)
          .album(key.providerId, key.albumId),
    );

/// Tracks of a provider playlist / album.
final onlineAlbumTracksProvider = FutureProvider.autoDispose
    .family<List<Track>, ({String providerId, String albumId})>(
      (ref, key) => ref
          .watch(musicCatalogRepositoryProvider)
          .albumTracks(key.providerId, key.albumId),
    );
