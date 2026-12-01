import 'package:freezed_annotation/freezed_annotation.dart';

part 'album.freezed.dart';

@freezed
abstract class Album with _$Album {
  const factory Album({
    required String id,
    required String title,
    @Default('') String artist,
    Uri? artworkUri,
    int? year,
    @Default(0) int trackCount,
    String? providerId,
  }) = _Album;
}
