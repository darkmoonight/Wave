import 'package:freezed_annotation/freezed_annotation.dart';

part 'radio_station.freezed.dart';

@freezed
abstract class RadioStation with _$RadioStation {
  const factory RadioStation({
    required String uuid,
    required String name,
    required String url,
    String? homepage,
    String? favicon,
    String? country,
    String? countryCode,
    String? language,
    String? tags,
    String? codec,
    int? bitrate,
    double? geoLat,
    double? geoLon,
    int? clickCount,
    int? votes,
  }) = _RadioStation;
}
