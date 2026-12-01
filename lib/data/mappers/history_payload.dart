import 'dart:convert';

import 'package:wave/core/utils/debug_log.dart';
import 'package:wave/domain/entities/fm_station.dart';
import 'package:wave/domain/entities/playable_source.dart';
import 'package:wave/domain/entities/track.dart';

/// JSON payloads stored in `HistoryDb.payloadJson` so remote tracks and FM
/// stations can be replayed without a local library row.
abstract final class HistoryPayload {
  /// Returns the payload for [source], or null when none is needed.
  static String? encode(PlayableSource source) => switch (source) {
    RemoteTrackSource(:final track, :final providerId) => jsonEncode({
      'providerId': providerId,
      'track': _trackToJson(track),
    }),
    FmSource(:final station) => jsonEncode({
      'frequencyKhz': station.frequencyKhz,
      'name': station.name,
      'radioBrowserUuid': station.radioBrowserUuid,
      'streamUrl': station.streamUrl,
    }),
    _ => null,
  };

  static Map<String, dynamic>? _decodeMap(String? json) {
    if (json == null || json.isEmpty) return null;
    try {
      final decoded = jsonDecode(json);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (e) {
      Log.w('HistoryPayload', 'decode failed', e);
      return null;
    }
  }

  static RemoteTrackSource? decodeRemote(String? json) {
    final map = _decodeMap(json);
    if (map == null) return null;
    final providerId = map['providerId'] as String?;
    final trackJson = map['track'];
    if (providerId == null || trackJson is! Map) return null;
    final track = _trackFromJson(Map<String, dynamic>.from(trackJson));
    if (track == null) return null;
    return RemoteTrackSource(track, providerId: providerId);
  }

  static FmStation? decodeFm(String? json, {required int frequencyKhz}) {
    final map = _decodeMap(json);
    if (map == null) return null;
    return FmStation(
      frequencyKhz: (map['frequencyKhz'] as num?)?.toInt() ?? frequencyKhz,
      name: map['name'] as String?,
      radioBrowserUuid: map['radioBrowserUuid'] as String?,
      streamUrl: map['streamUrl'] as String?,
    );
  }

  static Map<String, dynamic> _trackToJson(Track t) => {
    'id': t.id,
    'title': t.title,
    'artist': t.artist,
    'album': t.album,
    'durationMs': t.duration?.inMilliseconds,
    'artworkUri': t.artworkUri?.toString(),
    'sourceUri': t.sourceUri?.toString(),
    'providerId': t.providerId,
  };

  static Track? _trackFromJson(Map<String, dynamic> j) {
    final id = j['id'] as String?;
    final title = j['title'] as String?;
    if (id == null || title == null) return null;
    final durationMs = (j['durationMs'] as num?)?.toInt();
    return Track(
      id: id,
      title: title,
      artist: j['artist'] as String? ?? '',
      album: j['album'] as String? ?? '',
      duration: durationMs == null ? null : Duration(milliseconds: durationMs),
      artworkUri: _uri(j['artworkUri']),
      sourceUri: _uri(j['sourceUri']),
      providerId: j['providerId'] as String?,
    );
  }

  static Uri? _uri(Object? v) => v is String ? Uri.tryParse(v) : null;
}
