import 'package:freezed_annotation/freezed_annotation.dart';

part 'track.freezed.dart';

/// A playable audio track from any source (local, remote, radio metadata).
@freezed
abstract class Track with _$Track {
  const factory Track({
    required String id,
    required String title,
    @Default('') String artist,
    @Default('') String album,
    Duration? duration,
    Uri? artworkUri,
    Uri? sourceUri,
    String? providerId,
    int? trackNumber,
    int? year,
  }) = _Track;
}
