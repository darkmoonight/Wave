import 'dart:math';

import 'package:dio/dio.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/core/network/host_race.dart';
import 'package:wave/core/network/network_error.dart';
import 'package:wave/core/utils/debug_log.dart';
import 'package:wave/domain/entities/album.dart';
import 'package:wave/domain/entities/track.dart';
import 'package:wave/domain/repositories/music_catalog_repository.dart';

/// Audius (https://audius.co) catalog: free, no API key required.
class AudiusProvider implements MusicProvider {
  AudiusProvider({Dio? dio})
    : _dio =
          dio ??
          Dio(BaseOptions(headers: const {'Accept': 'application/json'})) {
    HostRacePolicy.applyTo(_dio);
  }

  static const providerId = 'audius';
  static const _discoveryUrl = 'https://api.audius.co';
  static const _fallbackHosts = [
    'https://api.audius.co',
    'https://discoveryprovider.audius.co',
    'https://discoveryprovider2.audius.co',
    'https://discoveryprovider3.audius.co',
  ];
  static const _appName = 'wave';
  static const _pageSize = 30;
  static const _idPrefix = 'audius:';

  /// Genre names as understood by the Audius `genre` query parameter.
  static const audiusGenres = <String>[
    'Electronic',
    'Hip-Hop/Rap',
    'Pop',
    'Rock',
    'Alternative',
    'Ambient',
    'Lo-Fi',
    'Jazz',
    'R&B/Soul',
    'Acoustic',
    'Folk',
    'Metal',
    'Classical',
    'Country',
    'Reggae',
    'Latin',
    'Funk',
    'Experimental',
    'Soundtrack',
    'World',
  ];

  final Dio _dio;
  final _random = Random();
  List<String> _hosts = const [];
  String? _host;
  bool _ready = false;

  @override
  String get id => providerId;

  @override
  String get displayName => 'Audius';

  @override
  List<String> get genres => audiusGenres;

  Future<void> _ensureReady() async {
    if (_ready) return;
    HostRacePolicy.applyTo(_dio);
    try {
      final info = await PackageInfo.fromPlatform();
      _dio.options.headers['User-Agent'] =
          'Wave/${info.version} (${AppConstants.userAgentPackageName})';
    } catch (e) {
      Log.w('Audius', 'package info failed', e);
      _dio.options.headers['User-Agent'] = AppConstants.userAgent;
    }
    await _discoverHosts();
    _ready = true;
  }

  Future<void> _discoverHosts() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(_discoveryUrl);
      final data = response.data?['data'];
      final found = <String>[];
      if (data is List) {
        for (final item in data) {
          if (item is String && item.startsWith('https://')) {
            found.add(
              item.endsWith('/') ? item.substring(0, item.length - 1) : item,
            );
          }
        }
      }
      if (found.isNotEmpty) {
        found.shuffle(_random);
        _hosts = HostRacePolicy.capHosts(found, fallbacks: _fallbackHosts);
        return;
      }
    } catch (e) {
      Log.w('Audius', 'host discovery failed', e);
      // Fall through to hardcoded list.
    }
    final fallback = List<String>.of(_fallbackHosts)..shuffle(_random);
    _hosts = HostRacePolicy.capHosts(fallback);
  }

  /// Ordered host list: prefer the last successful host, then the rest.
  List<String> get _hostOrder {
    final preferred = _host;
    if (preferred == null) return List<String>.of(_hosts);
    return [
      preferred,
      for (final host in _hosts)
        if (host != preferred) host,
    ];
  }

  /// Runs [call] against candidate hosts (parallel race + overall deadline).
  Future<T> _withHost<T>(Future<T> Function(String host) call) async {
    await _ensureReady();
    final (host, value) = await raceHosts<(String, T)>(
      hosts: _hostOrder,
      call: (host) async => (host, await call(host)),
      shouldAbort: isDnsLookupFailure,
      shouldRetry: _shouldTryNextHost,
      emptyMessage: 'No Audius hosts available',
    );
    _host = host;
    return value;
  }

  static bool _shouldTryNextHost(Object error) {
    if (error is! DioException) return true;
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return true;
      case DioExceptionType.badResponse:
        final code = error.response?.statusCode ?? 0;
        return code == 401 || code == 403 || code == 429 || code >= 500;
      case DioExceptionType.badCertificate:
      case DioExceptionType.cancel:
      case DioExceptionType.unknown:
      case DioExceptionType.transformTimeout:
        return false;
    }
  }

  Future<List<dynamic>> _getList(String path, [Map<String, dynamic>? query]) =>
      _withHost((host) async {
        final response = await _dio.get<dynamic>(
          '$host$path',
          queryParameters: {'app_name': _appName, ...?query},
          options: Options(
            validateStatus: (code) => code != null && code >= 200 && code < 300,
          ),
        );
        final body = response.data;
        if (body is! Map) {
          throw DioException(
            requestOptions: response.requestOptions,
            response: response,
            type: DioExceptionType.badResponse,
            message: 'Unexpected Audius payload',
          );
        }
        final data = body['data'];
        return data is List ? data : const [];
      });

  @override
  Future<List<Track>> trending({int page = 0, String? genre}) async {
    final data = await _getList('/v1/tracks/trending', {
      'limit': _pageSize,
      'offset': page * _pageSize,
      if (genre != null && genre.isNotEmpty) 'genre': genre,
    });
    return _mapTracks(data);
  }

  @override
  Future<List<Track>> search(String query, {int page = 0}) async {
    final q = query.trim();
    if (q.isEmpty) return const [];
    final data = await _getList('/v1/tracks/search', {
      'query': q,
      'limit': _pageSize,
      'offset': page * _pageSize,
    });
    return _mapTracks(data);
  }

  @override
  Future<List<Album>> albums({String? query, int page = 0}) async {
    final q = query?.trim() ?? '';
    final paging = {'limit': _pageSize, 'offset': page * _pageSize};
    final data = q.isEmpty
        ? await _getList('/v1/playlists/trending', paging)
        : await _getList('/v1/playlists/search', {'query': q, ...paging});
    return [
      for (final item in data.whereType<Map>())
        ?_mapPlaylist(Map<String, dynamic>.from(item)),
    ];
  }

  @override
  Future<Album?> album(String albumId) async {
    final data = await _getList('/v1/playlists/${_rawId(albumId)}');
    final first = data.whereType<Map>().firstOrNull;
    return first == null
        ? null
        : _mapPlaylist(Map<String, dynamic>.from(first));
  }

  @override
  Future<List<Track>> albumTracks(String albumId) async {
    final data = await _getList('/v1/playlists/${_rawId(albumId)}/tracks');
    return _mapTracks(data);
  }

  @override
  Future<Uri> resolveStreamUrl(Track track) async {
    await _ensureReady();
    final host =
        _host ?? (_hosts.isNotEmpty ? _hosts.first : _fallbackHosts.first);
    return Uri.parse(
      '$host/v1/tracks/${_rawId(track.id)}/stream?app_name=$_appName',
    );
  }

  static String _rawId(String id) =>
      id.startsWith(_idPrefix) ? id.substring(_idPrefix.length) : id;

  List<Track> _mapTracks(List<dynamic> data) => [
    for (final item in data.whereType<Map>())
      ?_mapTrack(Map<String, dynamic>.from(item)),
  ];

  Track? _mapTrack(Map<String, dynamic> json) {
    final rawId = json['id']?.toString();
    final title = json['title'] as String?;
    if (rawId == null || rawId.isEmpty || title == null) return null;
    if (json['is_streamable'] == false || json['is_delete'] == true) {
      return null;
    }
    final user = json['user'];
    final seconds = (json['duration'] as num?)?.toInt();
    final releaseYear = _year(
      (json['release_date'] ?? json['created_at']) as String?,
    );
    return Track(
      id: '$_idPrefix$rawId',
      title: title,
      artist: user is Map ? (user['name'] as String? ?? '') : '',
      duration: seconds == null || seconds <= 0
          ? null
          : Duration(seconds: seconds),
      artworkUri: _artwork(json['artwork']),
      providerId: providerId,
      year: releaseYear,
    );
  }

  Album? _mapPlaylist(Map<String, dynamic> json) {
    final rawId = json['id']?.toString();
    final name = json['playlist_name'] as String?;
    if (rawId == null || rawId.isEmpty || name == null) return null;
    final user = json['user'];
    return Album(
      id: rawId,
      title: name,
      artist: user is Map ? (user['name'] as String? ?? '') : '',
      artworkUri: _artwork(json['artwork']),
      year: _year((json['release_date'] ?? json['created_at']) as String?),
      trackCount:
          (json['track_count'] as num?)?.toInt() ??
          (json['playlist_contents'] is List
              ? (json['playlist_contents'] as List).length
              : 0),
      providerId: providerId,
    );
  }

  static Uri? _artwork(Object? artwork) {
    if (artwork is! Map) return null;
    for (final key in const ['480x480', '1000x1000', '150x150']) {
      final url = artwork[key];
      if (url is String && url.isNotEmpty) return Uri.tryParse(url);
    }
    return null;
  }

  static int? _year(String? date) {
    if (date == null || date.length < 4) return null;
    return int.tryParse(date.substring(0, 4));
  }

  void close() => _dio.close(force: true);
}
