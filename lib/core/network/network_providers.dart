import 'package:dio/dio.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wave/core/network/validating_image_cache.dart';

/// Shared HTTP client; DNS fallback comes from `HttpOverrides.global`.
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio();
  ref.onDispose(dio.close);
  return dio;
});

/// Artwork cache shared by widgets, palette extraction and the audio handler.
///
/// The app overrides this with the instance created at startup (the audio
/// handler is built before the [ProviderScope]).
final artworkCacheProvider = Provider<CacheManager>(
  (ref) => createWaveArtworkCache(),
);
