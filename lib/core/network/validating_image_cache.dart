import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:http/http.dart' as http;
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/core/network/resilient_http.dart';
import 'package:wave/core/utils/debug_log.dart';

/// Cache that only stores responses whose payload looks like a real image.
///
/// Radio favicons and CDNs often return HTML/JSON/SVG error bodies with a 200
/// (or a 403 HTML page). Feeding those bytes to Android's ImageDecoder yields
/// `Failed to create image decoder with message 'unimplemented'`.
CacheManager createWaveArtworkCache() => CacheManager(
  Config(
    'waveArtworkCache',
    stalePeriod: const Duration(days: 14),
    maxNrOfCacheObjects: 400,
    fileService: ValidatingImageFileService(),
  ),
);

/// True when [uri] is http(s) and not an obviously non-raster asset (SVG).
bool isDecodableNetworkImageUri(Uri uri) {
  if (!(uri.isScheme('http') || uri.isScheme('https'))) return false;
  if (uri.host.isEmpty) return false;
  final path = uri.path.toLowerCase();
  if (path.endsWith('.svg') || path.endsWith('.svgz')) return false;
  return true;
}

const int _maxImageBytes = 5 * 1024 * 1024;
const Duration _requestTimeout = Duration(seconds: 15);

/// [HttpFileService] that rejects non-image payloads before they are cached.
class ValidatingImageFileService extends FileService {
  ValidatingImageFileService({http.Client? httpClient})
    : _httpClient = httpClient ?? createResilientHttpPackageClient();

  final http.Client _httpClient;

  @override
  Future<FileServiceResponse> get(String url, {Map<String, String>? headers}) {
    return _fetch(
      url,
      headers: headers,
    ).timeout(_requestTimeout, onTimeout: () => const _RejectedImageResponse());
  }

  Future<FileServiceResponse> _fetch(
    String url, {
    Map<String, String>? headers,
  }) async {
    final uri = Uri.tryParse(url);
    if (uri == null || !isDecodableNetworkImageUri(uri)) {
      return const _RejectedImageResponse();
    }

    // Upgrade http:// artwork to https:// first; fall back to the original
    // http URL if the secure attempt fails or is rejected.
    if (uri.isScheme('http')) {
      try {
        final secure = await _fetchUri(
          uri.replace(scheme: 'https'),
          headers: headers,
        );
        if (secure is! _RejectedImageResponse) return secure;
      } catch (e) {
        Log.w('ImageCache', 'https upgrade failed for $uri', e);
        // Fall through to the plain-http attempt.
      }
    }
    return _fetchUri(uri, headers: headers);
  }

  Future<FileServiceResponse> _fetchUri(
    Uri uri, {
    Map<String, String>? headers,
  }) async {
    final req = http.Request('GET', uri);
    if (headers != null) req.headers.addAll(headers);
    // Many CDNs (incl. Audius creator nodes) return HTML 403 without a UA,
    // which then blows up Android's ImageDecoder as "unimplemented".
    req.headers.putIfAbsent('User-Agent', () => AppConstants.userAgent);
    req.headers.putIfAbsent(
      'Accept',
      () => 'image/avif,image/webp,image/apng,image/*,*/*;q=0.8',
    );

    final streamed = await _httpClient.send(req);
    final status = streamed.statusCode;

    final declared = int.tryParse(streamed.headers['content-length'] ?? '');
    if (declared != null && declared > _maxImageBytes) {
      return const _RejectedImageResponse();
    }

    final builder = BytesBuilder(copy: false);
    var total = 0;
    await for (final chunk in streamed.stream) {
      total += chunk.length;
      if (total > _maxImageBytes) {
        return const _RejectedImageResponse();
      }
      builder.add(chunk);
    }
    final bytes = builder.takeBytes();

    if (status < 200 || status >= 300 || !_looksLikeImage(bytes)) {
      return const _RejectedImageResponse();
    }

    return _BufferedImageResponse(
      bytes: bytes,
      statusCode: status,
      eTag: streamed.headers['etag'],
      cacheControl: streamed.headers['cache-control'],
      contentType: streamed.headers['content-type'],
      uri: uri,
    );
  }
}

bool _looksLikeImage(Uint8List bytes) {
  if (bytes.length < 12) return false;
  // HTML / XML / SVG / JSON masquerading as an image.
  final b0 = bytes[0];
  if (b0 == 0x3C /* < */ || b0 == 0x7B /* { */ || b0 == 0x5B /* [ */ ) {
    return false;
  }
  // JPEG
  if (bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF) return true;
  // PNG
  if (bytes[0] == 0x89 &&
      bytes[1] == 0x50 &&
      bytes[2] == 0x4E &&
      bytes[3] == 0x47) {
    return true;
  }
  // GIF
  if (bytes[0] == 0x47 && bytes[1] == 0x49 && bytes[2] == 0x46) return true;
  // WEBP (RIFF....WEBP)
  if (bytes[0] == 0x52 &&
      bytes[1] == 0x49 &&
      bytes[2] == 0x46 &&
      bytes[3] == 0x46 &&
      bytes[8] == 0x57 &&
      bytes[9] == 0x45 &&
      bytes[10] == 0x42 &&
      bytes[11] == 0x50) {
    return true;
  }
  // BMP
  if (bytes[0] == 0x42 && bytes[1] == 0x4D) return true;
  // ICO / CUR
  if (bytes[0] == 0x00 &&
      bytes[1] == 0x00 &&
      (bytes[2] == 0x01 || bytes[2] == 0x02) &&
      bytes[3] == 0x00) {
    return true;
  }
  return false;
}

class _RejectedImageResponse implements FileServiceResponse {
  const _RejectedImageResponse();

  @override
  Stream<List<int>> get content => const Stream.empty();

  @override
  int? get contentLength => 0;

  @override
  int get statusCode => 415;

  @override
  DateTime get validTill => DateTime.fromMillisecondsSinceEpoch(0);

  @override
  String? get eTag => null;

  @override
  String get fileExtension => '';
}

class _BufferedImageResponse implements FileServiceResponse {
  _BufferedImageResponse({
    required this.bytes,
    required this.statusCode,
    required this.uri,
    this.eTag,
    this.cacheControl,
    this.contentType,
  }) : _received = DateTime.now();

  final Uint8List bytes;
  final Uri uri;
  final String? cacheControl;
  final String? contentType;
  final DateTime _received;

  @override
  final int statusCode;

  @override
  final String? eTag;

  @override
  Stream<List<int>> get content => Stream<List<int>>.value(bytes);

  @override
  int get contentLength => bytes.length;

  @override
  DateTime get validTill {
    var age = const Duration(days: 7);
    final control = cacheControl;
    if (control != null) {
      for (final part in control.split(',')) {
        final setting = part.trim().toLowerCase();
        if (setting == 'no-cache') {
          age = Duration.zero;
        } else if (setting.startsWith('max-age=')) {
          final seconds = int.tryParse(setting.substring(8)) ?? 0;
          if (seconds > 0) age = Duration(seconds: seconds);
        }
      }
    }
    return _received.add(age);
  }

  @override
  String get fileExtension {
    final type = contentType?.split(';').first.trim().toLowerCase();
    return switch (type) {
      'image/jpeg' || 'image/jpg' => '.jpg',
      'image/png' => '.png',
      'image/gif' => '.gif',
      'image/webp' => '.webp',
      'image/bmp' || 'image/x-ms-bmp' => '.bmp',
      'image/x-icon' || 'image/vnd.microsoft.icon' => '.ico',
      _ => _extensionFromMagic(bytes) ?? _extensionFromPath(uri) ?? '.img',
    };
  }
}

String? _extensionFromMagic(Uint8List bytes) {
  if (bytes.length >= 3 &&
      bytes[0] == 0xFF &&
      bytes[1] == 0xD8 &&
      bytes[2] == 0xFF) {
    return '.jpg';
  }
  if (bytes.length >= 4 &&
      bytes[0] == 0x89 &&
      bytes[1] == 0x50 &&
      bytes[2] == 0x4E &&
      bytes[3] == 0x47) {
    return '.png';
  }
  if (bytes.length >= 3 &&
      bytes[0] == 0x47 &&
      bytes[1] == 0x49 &&
      bytes[2] == 0x46) {
    return '.gif';
  }
  if (bytes.length >= 12 &&
      bytes[0] == 0x52 &&
      bytes[8] == 0x57 &&
      bytes[9] == 0x45) {
    return '.webp';
  }
  return null;
}

String? _extensionFromPath(Uri uri) {
  final path = uri.path.toLowerCase();
  for (final ext in [
    '.jpg',
    '.jpeg',
    '.png',
    '.gif',
    '.webp',
    '.bmp',
    '.ico',
  ]) {
    if (path.endsWith(ext)) return ext == '.jpeg' ? '.jpg' : ext;
  }
  return null;
}
