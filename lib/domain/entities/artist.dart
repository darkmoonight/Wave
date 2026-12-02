import 'package:freezed_annotation/freezed_annotation.dart';

part 'artist.freezed.dart';

/// Artist aggregated from library tracks.
@freezed
abstract class Artist with _$Artist {
  const factory Artist({
    required String id,
    required String name,
    Uri? artworkUri,
    @Default(0) int trackCount,
    String? providerId,
  }) = _Artist;
}
