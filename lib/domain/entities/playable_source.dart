import 'package:wave/domain/entities/fm_station.dart';
import 'package:wave/domain/entities/radio_station.dart';
import 'package:wave/domain/entities/track.dart';

/// Parses [raw] as an http(s) URI with a host, or returns null.
///
/// SVG favicons are skipped — Android's ImageDecoder cannot rasterize them and
/// logs `Failed to create image decoder with message 'unimplemented'`.
Uri? httpUriOrNull(String? raw) {
  final s = raw?.trim();
  if (s == null || s.isEmpty || s == 'null') return null;
  final u = Uri.tryParse(s);
  if (u == null ||
      !(u.isScheme('http') || u.isScheme('https')) ||
      u.host.isEmpty) {
    return null;
  }
  final path = u.path.toLowerCase();
  if (path.endsWith('.svg') || path.endsWith('.svgz')) return null;
  return u;
}

/// Unified playback source routed to stream or FM engines.
sealed class PlayableSource {
  const PlayableSource();

  String get displayTitle;
  String get displaySubtitle;
  Uri? get artworkUri;

  /// Stable identity for queue / "now playing" comparisons.
  String get key;
}

/// Track stored on this device.
class LocalTrackSource extends PlayableSource {
  const LocalTrackSource(this.track);

  final Track track;

  @override
  String get displayTitle => track.title;

  @override
  String get displaySubtitle => track.artist;

  @override
  Uri? get artworkUri => track.artworkUri;

  @override
  String get key => 'local:${track.id}';
}

/// Track streamed from an online [providerId].
class RemoteTrackSource extends PlayableSource {
  const RemoteTrackSource(this.track, {required this.providerId});

  final Track track;
  final String providerId;

  @override
  String get displayTitle => track.title;

  @override
  String get displaySubtitle => track.artist;

  @override
  Uri? get artworkUri => track.artworkUri;

  @override
  String get key => 'remote:$providerId:${track.id}';
}

/// Internet radio station played by the stream engine.
class InternetRadioSource extends PlayableSource {
  const InternetRadioSource(this.station);

  final RadioStation station;

  @override
  String get displayTitle => station.name;

  @override
  String get displaySubtitle =>
      station.tags?.split(',').firstOrNull?.trim() ?? station.country ?? '';

  @override
  Uri? get artworkUri => httpUriOrNull(station.favicon);

  @override
  String get key => 'radio:${station.uuid}';
}

/// FM frequency played via hardware or stream fallback.
class FmSource extends PlayableSource {
  const FmSource(this.station);

  final FmStation station;

  @override
  String get displayTitle => station.name ?? '${station.frequencyMhzLabel} FM';

  @override
  String get displaySubtitle =>
      station.rdsPs ?? '${station.frequencyMhzLabel} MHz';

  @override
  Uri? get artworkUri => null;

  @override
  String get key => 'fm:${station.frequencyKhz}';
}
