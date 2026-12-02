import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wave/core/audio/metered_guard.dart';
import 'package:wave/core/di/core_providers.dart';
import 'package:wave/core/utils/debug_log.dart';
import 'package:wave/domain/entities/playable_source.dart';

/// Turns a queued [PlayableSource] into one that is ready to hand to the
/// engine (fresh radio URL, resolved remote stream, FM stream binding) and
/// applies the metered-data check.
class PlayableSourceResolver {
  PlayableSourceResolver(this._ref);

  final Ref _ref;

  /// Whether playback may start (prompts on mobile data when [interactive]).
  Future<bool> isAllowed(PlayableSource source, {bool interactive = true}) {
    return _ref
        .read(meteredGuardProvider)
        .check(
          source,
          warningEnabled: _ref.read(settingsProvider).meteredWarning,
          interactive: interactive,
        );
  }

  /// Resolves [source] for playback. Radio / remote lookups fall back to the
  /// unresolved [source] when they fail.
  Future<PlayableSource> resolve(PlayableSource source) async {
    switch (source) {
      case InternetRadioSource():
        try {
          return await resolveRadio(source);
        } catch (e) {
          Log.w('PlayableSourceResolver', 'radio resolve failed, retrying', e);
          return source;
        }
      case RemoteTrackSource():
        try {
          return await resolveRemote(source);
        } catch (e) {
          Log.w('PlayableSourceResolver', 'remote resolve failed, retrying', e);
          return source;
        }
      case FmSource():
        return resolveFm(source);
      case LocalTrackSource():
        return source;
    }
  }

  Future<InternetRadioSource> resolveRadio(InternetRadioSource source) async {
    final url = await _ref
        .read(radioRepositoryProvider)
        .resolvePlayUrl(source.station.uuid);
    return InternetRadioSource(source.station.copyWith(url: url.toString()));
  }

  /// Throws when the provider cannot produce a stream URL.
  Future<RemoteTrackSource> resolveRemote(RemoteTrackSource source) async {
    final url = await _ref
        .read(musicCatalogRepositoryProvider)
        .resolveStreamUrl(source.providerId, source.track);
    return RemoteTrackSource(
      source.track.copyWith(sourceUri: url),
      providerId: source.providerId,
    );
  }

  /// Fills a missing FM stream URL from presets / scan results.
  Future<FmSource> resolveFm(FmSource source) async {
    final url = source.station.streamUrl;
    if (url != null && url.isNotEmpty) return source;
    final known = await _ref
        .read(fmRepositoryProvider)
        .lookup(source.station.frequencyKhz);
    if (known == null || (known.streamUrl ?? '').isEmpty) return source;
    return FmSource(
      source.station.copyWith(
        name: source.station.name ?? known.name,
        radioBrowserUuid: known.radioBrowserUuid,
        streamUrl: known.streamUrl,
      ),
    );
  }
}

/// Provider for [PlayableSourceResolver].
final playableSourceResolverProvider = Provider<PlayableSourceResolver>(
  PlayableSourceResolver.new,
);
