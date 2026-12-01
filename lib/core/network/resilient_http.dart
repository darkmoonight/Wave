import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/io.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import 'package:wave/core/utils/debug_log.dart';

/// DNS resolver that falls back to DNS-over-HTTPS when the system resolver
/// fails (VPN / captive DNS / emulator forwarding issues).
///
/// DoH requests go straight to IP literals (Cloudflare / Google), so they work
/// even when every hostname lookup is broken.
class ResilientDns {
  ResilientDns._();

  static final ResilientDns instance = ResilientDns._();

  static const _systemTimeout = Duration(seconds: 3);
  static const _dohTimeout = Duration(seconds: 4);
  static const _systemBackoff = Duration(minutes: 2);
  static const _dohEndpoints = [
    'https://1.1.1.1/dns-query',
    'https://8.8.8.8/resolve',
    'https://1.0.0.1/dns-query',
  ];

  static const _maxCacheEntries = 256;

  /// Insertion-ordered (LinkedHashMap) so the oldest entry can be evicted.
  final Map<String, _CacheEntry> _cache = <String, _CacheEntry>{};
  DateTime? _systemFailedAt;

  /// Skips the system resolver entirely (diagnostics / tests).
  bool forceDoh = false;

  /// Resolves [host] to IPv4-first addresses.
  Future<List<InternetAddress>> lookup(String host) async {
    final literal = InternetAddress.tryParse(host);
    if (literal != null) return [literal];

    final cached = _cache[host];
    if (cached != null && cached.expires.isAfter(DateTime.now())) {
      return cached.addresses;
    }

    final skipSystem =
        forceDoh ||
        (_systemFailedAt != null &&
            DateTime.now().difference(_systemFailedAt!) < _systemBackoff);

    if (!skipSystem) {
      try {
        final result = await InternetAddress.lookup(host)
            .timeout(_systemTimeout);
        if (result.isNotEmpty) {
          _systemFailedAt = null;
          return _store(host, result, const Duration(minutes: 5));
        }
      } catch (e) {
        Log.w('ResilientHttp', 'system DNS lookup failed for $host', e);
        _systemFailedAt = DateTime.now();
      }
    }

    final viaDoh = await _lookupDoh(host);
    if (viaDoh.isNotEmpty) {
      return _store(host, viaDoh, const Duration(minutes: 5));
    }

    // Last resort: try the system once more even during backoff.
    if (skipSystem) {
      final result = await InternetAddress.lookup(host).timeout(_systemTimeout);
      return _store(host, result, const Duration(minutes: 1));
    }
    throw SocketException(
      'Failed host lookup: \'$host\'',
      osError: const OSError('No address associated with hostname', 7),
    );
  }

  List<InternetAddress> _store(
    String host,
    List<InternetAddress> addresses,
    Duration ttl,
  ) {
    final sorted = [...addresses]
      ..sort((a, b) {
        final av4 = a.type == InternetAddressType.IPv4 ? 0 : 1;
        final bv4 = b.type == InternetAddressType.IPv4 ? 0 : 1;
        return av4.compareTo(bv4);
      });
    _cache.remove(host);
    while (_cache.length >= _maxCacheEntries) {
      _cache.remove(_cache.keys.first);
    }
    _cache[host] = _CacheEntry(sorted, DateTime.now().add(ttl));
    return sorted;
  }

  Future<List<InternetAddress>> _lookupDoh(String host) {
    final completer = Completer<List<InternetAddress>>();
    var remaining = _dohEndpoints.length;
    for (final endpoint in _dohEndpoints) {
      unawaited(
        _queryDoh(endpoint, host).then(
          (addresses) {
            if (addresses.isNotEmpty && !completer.isCompleted) {
              completer.complete(addresses);
              return;
            }
            if (--remaining == 0 && !completer.isCompleted) {
              completer.complete(const []);
            }
          },
          onError: (Object _) {
            if (--remaining == 0 && !completer.isCompleted) {
              completer.complete(const []);
            }
          },
        ),
      );
    }
    return completer.future;
  }

  Future<List<InternetAddress>> _queryDoh(String endpoint, String host) async {
    final v4 = await _queryDohType(endpoint, host, 'A', 1);
    if (v4.isNotEmpty) return v4;
    return _queryDohType(endpoint, host, 'AAAA', 28);
  }

  Future<List<InternetAddress>> _queryDohType(
    String endpoint,
    String host,
    String typeName,
    int typeCode,
  ) async {
    final client = HttpClient()..connectionTimeout = _dohTimeout;
    try {
      final uri = Uri.parse(endpoint)
          .replace(queryParameters: {'name': host, 'type': typeName});
      final request = await client.getUrl(uri).timeout(_dohTimeout);
      request.headers.set(HttpHeaders.acceptHeader, 'application/dns-json');
      final response = await request.close().timeout(_dohTimeout);
      if (response.statusCode != 200) return const [];
      final body = await response
          .transform(utf8.decoder)
          .join()
          .timeout(_dohTimeout);
      final json = jsonDecode(body);
      final answers = json is Map ? json['Answer'] : null;
      if (answers is! List) return const [];
      return [
        for (final answer in answers.whereType<Map>())
          if (answer['type'] == typeCode && answer['data'] is String)
            ?InternetAddress.tryParse(answer['data'] as String),
      ];
    } finally {
      client.close(force: true);
    }
  }
}

class _CacheEntry {
  _CacheEntry(this.addresses, this.expires);
  final List<InternetAddress> addresses;
  final DateTime expires;
}

/// Applies the DoH-backed [HttpClient.connectionFactory] to [client].
void _applyResilientFactory(HttpClient client, [SecurityContext? context]) {
  client
    ..connectionTimeout = const Duration(seconds: 6)
    ..connectionFactory = (uri, proxyHost, proxyPort) {
      final host = proxyHost ?? uri.host;
      final port = proxyPort ?? uri.port;
      final secure = proxyHost == null && uri.isScheme('https');
      var cancelled = false;
      final socket = _connect(
        host: host,
        port: port,
        secure: secure,
        context: context,
        isCancelled: () => cancelled,
      );
      return Future.value(
        ConnectionTask.fromSocket<Socket>(socket, () => cancelled = true),
      );
    };
}

/// Global override so every Dart [HttpClient] (audio_service artUri,
/// google_fonts, just_audio's proxy, connectivity probes) gets DoH fallback.
///
/// Uses [HttpOverrides.createHttpClient]'s `super` path — never `HttpClient()`
/// — so installing it cannot recurse.
class ResilientHttpOverrides extends HttpOverrides {
  ResilientHttpOverrides();

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    final client = super.createHttpClient(context);
    _applyResilientFactory(client, context);
    return client;
  }
}

/// [HttpClient] whose connections resolve names through [ResilientDns].
///
/// When [ResilientHttpOverrides] is already installed, `HttpClient()` itself
/// is resilient; this helper still works in tests before the override is set.
HttpClient createResilientHttpClient() {
  final client = HttpClient();
  if (HttpOverrides.current is! ResilientHttpOverrides) {
    _applyResilientFactory(client);
  } else {
    client.connectionTimeout = const Duration(seconds: 6);
  }
  return client;
}

Future<Socket> _connect({
  required String host,
  required int port,
  required bool secure,
  required bool Function() isCancelled,
  SecurityContext? context,
}) async {
  final addresses = await ResilientDns.instance.lookup(host);
  Object? lastError;
  for (final address in addresses) {
    if (isCancelled()) break;
    try {
      final socket = await Socket.connect(
        address,
        port,
        timeout: const Duration(seconds: 5),
      );
      if (!secure) return socket;
      return await SecureSocket.secure(socket, host: host, context: context);
    } catch (e) {
      lastError = e;
    }
  }
  throw lastError ?? SocketException('Connection cancelled for $host');
}

/// Dio adapter backed by [createResilientHttpClient].
IOHttpClientAdapter createResilientDioAdapter() =>
    IOHttpClientAdapter(createHttpClient: createResilientHttpClient);

/// `package:http` client with DNS fallback (images, Google Fonts).
http.Client createResilientHttpPackageClient() =>
    IOClient(createResilientHttpClient());
