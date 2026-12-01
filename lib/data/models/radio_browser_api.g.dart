// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'radio_browser_api.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RadioBrowserServerDto _$RadioBrowserServerDtoFromJson(
  Map<String, dynamic> json,
) => RadioBrowserServerDto(
  name: json['name'] as String?,
  ip: json['ip'] as String?,
);

RadioStationDto _$RadioStationDtoFromJson(Map<String, dynamic> json) =>
    RadioStationDto(
      stationuuid: json['stationuuid'] as String?,
      name: json['name'] as String?,
      url: json['url'] as String?,
      url_resolved: json['url_resolved'] as String?,
      homepage: json['homepage'] as String?,
      favicon: json['favicon'] as String?,
      country: json['country'] as String?,
      countrycode: json['countrycode'] as String?,
      language: json['language'] as String?,
      tags: json['tags'] as String?,
      codec: json['codec'] as String?,
      bitrate: (json['bitrate'] as num?)?.toInt(),
      geo_lat: (json['geo_lat'] as num?)?.toDouble(),
      geo_long: (json['geo_long'] as num?)?.toDouble(),
      clickcount: (json['clickcount'] as num?)?.toInt(),
      votes: (json['votes'] as num?)?.toInt(),
      lastcheckok: (json['lastcheckok'] as num?)?.toInt(),
    );

RadioCountryDto _$RadioCountryDtoFromJson(Map<String, dynamic> json) =>
    RadioCountryDto(
      name: json['name'] as String?,
      iso_3166_1: json['iso_3166_1'] as String?,
      stationcount: (json['stationcount'] as num?)?.toInt(),
    );

RadioLanguageDto _$RadioLanguageDtoFromJson(Map<String, dynamic> json) =>
    RadioLanguageDto(
      name: json['name'] as String?,
      iso_639: json['iso_639'] as String?,
      stationcount: (json['stationcount'] as num?)?.toInt(),
    );

RadioTagDto _$RadioTagDtoFromJson(Map<String, dynamic> json) => RadioTagDto(
  name: json['name'] as String?,
  stationcount: (json['stationcount'] as num?)?.toInt(),
);

RadioClickDto _$RadioClickDtoFromJson(Map<String, dynamic> json) =>
    RadioClickDto(ok: json['ok'] as bool?, url: json['url'] as String?);
