import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/di/core_providers.dart';
import 'package:wave/core/audio/playback_controller.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/core/network/network_providers.dart';
import 'package:wave/core/network/validating_image_cache.dart';
import 'package:wave/core/utils/debug_log.dart';
import 'package:wave/core/utils/riverpod_cache.dart';
import 'package:wave/domain/entities/fm_station.dart';
import 'package:wave/domain/entities/playable_source.dart';
import 'package:wave/features/fm/application/fm_notifiers.dart';
import 'package:wave/features/library/application/library_notifiers.dart';
import 'package:wave/features/radio/application/radio_notifiers.dart';

/// Key for [artworkColorSchemeProvider].
typedef ArtworkSchemeKey = ({Uri? uri, Brightness brightness});

/// Color scheme extracted from artwork, or null when unavailable.
final artworkColorSchemeProvider = FutureProvider.autoDispose
    .family<ColorScheme?, ArtworkSchemeKey>((ref, key) async {
      final uri = key.uri;
      if (uri == null) return null;
      ImageProvider? provider;
      if (uri.isScheme('http') || uri.isScheme('https')) {
        if (!isDecodableNetworkImageUri(uri)) return null;
        provider = CachedNetworkImageProvider(
          uri.toString(),
          cacheManager: ref.watch(artworkCacheProvider),
          headers: const {'User-Agent': AppConstants.userAgent},
        );
      } else if (uri.isScheme('file') || uri.scheme.isEmpty) {
        final file = File(uri.toFilePath());
        if (await file.exists()) provider = FileImage(file);
      }
      if (provider == null) return null;
      try {
        return await ColorScheme.fromImageProvider(
          provider: ResizeImage(provider, width: 120),
          brightness: key.brightness,
        );
      } catch (e) {
        // Broken hosts / VPN DNS — fall back to the theme colors quietly.
        Log.w('Palette', 'artwork palette failed for $uri', e);
        return null;
      }
    });

/// Whether the current source is marked as favorite (false when unsupported).
final nowPlayingFavoriteProvider = FutureProvider.autoDispose<bool>((
  ref,
) async {
  ref.cacheFor(const Duration(seconds: 60));
  final source = ref.watch(playbackControllerProvider.select((s) => s.source));
  switch (source) {
    case LocalTrackSource(:final track):
      final favs = await ref.watch(libraryRepositoryProvider).favorites();
      return favs.any((t) => t.id == track.id);
    case InternetRadioSource(:final station):
      final favs = await ref.watch(radioFavoritesProvider.future);
      return favs.any((s) => s.uuid == station.uuid);
    case FmSource(:final station):
      final presets = await ref.watch(fmPresetsProvider.future);
      return presets.any((p) => p.frequencyKhz == station.frequencyKhz);
    case RemoteTrackSource():
    case null:
      return false;
  }
});

/// True when [source] supports the favorite action.
bool supportsFavorite(PlayableSource? source) =>
    source != null && source is! RemoteTrackSource;

/// Toggles favorite state of the current source.
Future<void> toggleNowPlayingFavorite(Ref ref) async {
  final source = ref.read(playbackControllerProvider).source;
  final isFav = await ref
      .read(nowPlayingFavoriteProvider.future)
      .catchError((Object _) => false);
  switch (source) {
    case LocalTrackSource(:final track):
      await ref.read(libraryRepositoryProvider).setFavorite(track.id, !isFav);
      ref.invalidate(nowPlayingFavoriteProvider);
      invalidateLibrary(ref);
    case InternetRadioSource(:final station):
      await ref
          .read(radioActionsProvider)
          .toggleFavorite(station, isFavorite: isFav);
      ref.invalidate(nowPlayingFavoriteProvider);
    case FmSource(:final station):
      final repo = ref.read(fmRepositoryProvider);
      if (isFav) {
        await repo.removePreset(station.frequencyKhz);
      } else {
        await repo.savePreset(
          FmStation(
            frequencyKhz: station.frequencyKhz,
            name: station.name,
            rdsPs: station.rdsPs,
          ),
        );
      }
      ref.invalidate(fmPresetsProvider);
    case RemoteTrackSource():
    case null:
      break;
  }
}

/// Provider handle so widgets can toggle the favorite without a [Ref].
final toggleNowPlayingFavoriteProvider = Provider<Future<void> Function()>(
  (ref) =>
      () => toggleNowPlayingFavorite(ref),
);

/// Formats a duration as `m:ss` / `h:mm:ss`.
String formatDuration(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes.remainder(60);
  final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  return h > 0 ? '$h:${m.toString().padLeft(2, '0')}:$s' : '$m:$s';
}
