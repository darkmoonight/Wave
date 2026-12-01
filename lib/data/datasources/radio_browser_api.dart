import 'dart:math';

import 'package:dio/dio.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/core/network/host_race.dart';
import 'package:wave/core/network/network_error.dart';
import 'package:wave/core/utils/debug_log.dart';
import 'package:wave/data/models/radio_browser_api.dart';

/// Client for https://www.radio-browser.info API.
class RadioBrowserApi {
  RadioBrowserApi({Dio? dio}) : _dio = dio ?? Dio() {
    HostRacePolicy.applyTo(_dio);
  }

  static const _fallbackHosts = [
    'de1.api.radio-browser.info',
    'fi1.api.radio-browser.info',
  ];

  final Dio _dio;
  final _random = Random();
  List<String> _hosts = const [];
  String? _userAgent;

  Future<void> ensureReady() async {
    if (_userAgent == null) {
      try {
        final info = await PackageInfo.fromPlatform();
        _userAgent = 'Wave/${info.version}';
      } catch (e) {
        Log.w('RadioBrowser', 'package info failed', e);
        _userAgent = AppConstants.userAgent;
      }
      _dio.options.headers['User-Agent'] = _userAgent;
      HostRacePolicy.applyTo(_dio);
    }
    if (_hosts.isEmpty) {
      await _discoverServers();
    }
  }

  Future<void> _discoverServers() async {
    try {
      final response = await _dio.get<List<dynamic>>(
        AppConstants.radioBrowserServersUrl,
      );
      final servers = (response.data ?? [])
          .whereType<Map>()
          .map(
            (e) => RadioBrowserServerDto.fromJson(Map<String, dynamic>.from(e)),
          )
          .map((s) => s.name)
          .whereType<String>()
          .where((n) => n.isNotEmpty)
          .toList();
      if (servers.isEmpty) {
        _hosts = List<String>.of(_fallbackHosts);
      } else {
        servers.shuffle(_random);
        _hosts = HostRacePolicy.capHosts(servers, fallbacks: _fallbackHosts);
      }
    } catch (e) {
      Log.w('RadioBrowser', 'server discovery failed', e);
      _hosts = List<String>.of(_fallbackHosts);
    }
  }

  Future<T> _withFallback<T>(Future<T> Function(String host) call) async {
    await ensureReady();
    return raceHosts<T>(
      hosts: _hosts,
      call: call,
      shouldAbort: isDnsLookupFailure,
      emptyMessage: 'No radio-browser servers available',
    );
  }

  Future<List<RadioStationDto>> topClick({int limit = 50}) =>
      _stations('/json/stations/topclick/$limit');

  Future<List<RadioStationDto>> topVote({int limit = 50}) =>
      _stations('/json/stations/topvote/$limit');

  Future<List<RadioStationDto>> search({
    String? name,
    String? countryCode,
    String? language,
    String? tag,
    int limit = 50,
  }) {
    return _withFallback((host) async {
      final response = await _dio.get<List<dynamic>>(
        'https://$host/json/stations/search',
        queryParameters: {
          if (name != null && name.isNotEmpty) 'name': name,
          if (countryCode != null && countryCode.isNotEmpty)
            'countrycode': countryCode,
          if (language != null && language.isNotEmpty) 'language': language,
          if (tag != null && tag.isNotEmpty) 'tag': tag,
          'limit': limit,
          'hidebroken': 'true',
          'order': 'clickcount',
          'reverse': 'true',
        },
      );
      return _parseStations(response.data);
    });
  }

  Future<List<RadioStationDto>> byCountry(String code, {int limit = 50}) =>
      _stations('/json/stations/bycountrycodeexact/$code', limit: limit);

  Future<List<RadioStationDto>> byLanguage(String language, {int limit = 50}) =>
      search(language: language, limit: limit);

  Future<List<RadioStationDto>> byTag(String tag, {int limit = 50}) =>
      search(tag: tag, limit: limit);

  Future<List<RadioCountryDto>> countries() => _withFallback((host) async {
    final response = await _dio.get<List<dynamic>>(
      'https://$host/json/countries',
    );
    return (response.data ?? [])
        .whereType<Map>()
        .map((e) => RadioCountryDto.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  });

  Future<List<RadioLanguageDto>> languages() => _withFallback((host) async {
    final response = await _dio.get<List<dynamic>>(
      'https://$host/json/languages',
    );
    return (response.data ?? [])
        .whereType<Map>()
        .map((e) => RadioLanguageDto.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  });

  Future<List<RadioTagDto>> tags({int limit = 200}) =>
      _withFallback((host) async {
        final response = await _dio.get<List<dynamic>>(
          'https://$host/json/tags',
          queryParameters: {
            'order': 'stationcount',
            'reverse': 'true',
            'limit': limit,
          },
        );
        return (response.data ?? [])
            .whereType<Map>()
            .map((e) => RadioTagDto.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      });

  Future<Uri> resolvePlayUrl(String stationUuid) => _withFallback((host) async {
    final response = await _dio.get<Map<String, dynamic>>(
      'https://$host/json/url/$stationUuid',
    );
    final dto = RadioClickDto.fromJson(response.data ?? {});
    final url = dto.url;
    if (url == null || url.isEmpty) {
      throw StateError('Empty play URL for $stationUuid');
    }
    return Uri.parse(url);
  });

  Future<List<RadioStationDto>> _stations(String path, {int? limit}) {
    return _withFallback((host) async {
      final response = await _dio.get<List<dynamic>>(
        'https://$host$path',
        queryParameters: {'limit': ?limit},
      );
      return _parseStations(response.data);
    });
  }

  List<RadioStationDto> _parseStations(List<dynamic>? data) {
    return (data ?? [])
        .whereType<Map>()
        .map((e) => RadioStationDto.fromJson(Map<String, dynamic>.from(e)))
        .where((s) => s.stationuuid != null && s.stationuuid!.isNotEmpty)
        .toList();
  }

  void close() => _dio.close(force: true);
}
