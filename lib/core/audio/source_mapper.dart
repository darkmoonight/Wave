import 'package:just_audio/just_audio.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/domain/entities/playable_source.dart';
import 'package:wave/domain/entities/track.dart';

/// Converts a [PlayableSource] into the just_audio source that plays it.
abstract final class SourceMapper {
  /// Every remote URI goes through just_audio's Dart proxy (headers present)
  /// so [ResilientHttpOverrides] can resolve DNS via DoH. Local files stay
  /// direct. The proxy forwards ICY request/response headers, so radio titles
  /// keep working.
  static AudioSource toAudioSource(PlayableSource source) {
    final uri = resolveUri(source);
    if (source is LocalTrackSource) {
      return AudioSource.uri(uri);
    }
    return AudioSource.uri(
      uri,
      headers: {'User-Agent': AppConstants.userAgent},
    );
  }

  static Uri resolveUri(PlayableSource source) {
    return switch (source) {
      LocalTrackSource(:final track) => _trackUri(track),
      RemoteTrackSource(:final track) => _trackUri(track),
      InternetRadioSource(:final station) => Uri.parse(station.url),
      FmSource(:final station) =>
        station.streamUrl != null
            ? Uri.parse(station.streamUrl!)
            : throw StateError('fmNoStream'),
    };
  }

  static bool isLive(PlayableSource source) =>
      source is InternetRadioSource || source is FmSource;

  static Uri _trackUri(Track track) {
    final uri = track.sourceUri;
    if (uri == null) throw StateError('Track has no source URI: ${track.id}');
    return uri;
  }
}
