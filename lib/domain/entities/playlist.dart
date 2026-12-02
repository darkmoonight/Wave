import 'package:freezed_annotation/freezed_annotation.dart';

part 'playlist.freezed.dart';

/// User playlist of track ids.
@freezed
abstract class Playlist with _$Playlist {
  const factory Playlist({
    required String id,
    required String name,
    @Default([]) List<String> trackIds,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _Playlist;
}
