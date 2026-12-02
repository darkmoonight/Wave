import 'package:json_annotation/json_annotation.dart';
import 'package:wave/domain/entities/radio_station.dart';

part 'radio_browser_api.g.dart';

/// Radio Browser mirror server from the server list endpoint.
@JsonSerializable(createToJson: false)
class RadioBrowserServerDto {
  RadioBrowserServerDto({this.name, this.ip});

  final String? name;
  final String? ip;

  factory RadioBrowserServerDto.fromJson(Map<String, dynamic> json) =>
      _$RadioBrowserServerDtoFromJson(json);
}

/// Radio Browser station as returned by the API.
@JsonSerializable(createToJson: false)
class RadioStationDto {
  RadioStationDto({
    this.stationuuid,
    this.name,
    this.url,
    this.url_resolved,
    this.homepage,
    this.favicon,
    this.country,
    this.countrycode,
    this.language,
    this.tags,
    this.codec,
    this.bitrate,
    this.geo_lat,
    this.geo_long,
    this.clickcount,
    this.votes,
    this.lastcheckok,
  });

  final String? stationuuid;
  final String? name;
  final String? url;
  // ignore: non_constant_identifier_names
  final String? url_resolved;
  final String? homepage;
  final String? favicon;
  final String? country;
  final String? countrycode;
  final String? language;
  final String? tags;
  final String? codec;
  final int? bitrate;
  // ignore: non_constant_identifier_names
  final double? geo_lat;
  // ignore: non_constant_identifier_names
  final double? geo_long;
  final int? clickcount;
  final int? votes;
  final int? lastcheckok;

  factory RadioStationDto.fromJson(Map<String, dynamic> json) =>
      _$RadioStationDtoFromJson(json);

  RadioStation toDomain() => RadioStation(
    uuid: stationuuid ?? '',
    name: name ?? 'Unknown',
    url: (url_resolved?.isNotEmpty == true ? url_resolved : url) ?? '',
    homepage: homepage,
    favicon: (favicon == null || favicon!.trim().isEmpty || favicon == 'null')
        ? null
        : favicon,
    country: country,
    countryCode: countrycode,
    language: language,
    tags: tags,
    codec: codec,
    bitrate: bitrate,
    geoLat: geo_lat,
    geoLon: geo_long,
    clickCount: clickcount,
    votes: votes,
  );

  bool get isOk => lastcheckok == null || lastcheckok == 1;
}

/// Radio Browser country with its station count.
@JsonSerializable(createToJson: false)
class RadioCountryDto {
  RadioCountryDto({this.name, this.iso_3166_1, this.stationcount});

  final String? name;
  // ignore: non_constant_identifier_names
  final String? iso_3166_1;
  final int? stationcount;

  factory RadioCountryDto.fromJson(Map<String, dynamic> json) =>
      _$RadioCountryDtoFromJson(json);
}

/// Radio Browser language with its station count.
@JsonSerializable(createToJson: false)
class RadioLanguageDto {
  RadioLanguageDto({this.name, this.iso_639, this.stationcount});

  final String? name;
  // ignore: non_constant_identifier_names
  final String? iso_639;
  final int? stationcount;

  factory RadioLanguageDto.fromJson(Map<String, dynamic> json) =>
      _$RadioLanguageDtoFromJson(json);
}

/// Radio Browser tag with its station count.
@JsonSerializable(createToJson: false)
class RadioTagDto {
  RadioTagDto({this.name, this.stationcount});

  final String? name;
  final int? stationcount;

  factory RadioTagDto.fromJson(Map<String, dynamic> json) =>
      _$RadioTagDtoFromJson(json);
}

/// Response from registering a station click with Radio Browser.
@JsonSerializable(createToJson: false)
class RadioClickDto {
  RadioClickDto({this.ok, this.url});

  final bool? ok;
  final String? url;

  factory RadioClickDto.fromJson(Map<String, dynamic> json) =>
      _$RadioClickDtoFromJson(json);
}
