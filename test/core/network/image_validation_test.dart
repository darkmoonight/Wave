import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:wave/core/network/validating_image_cache.dart';
import 'package:wave/domain/entities/playable_source.dart';

Uint8List padded(List<int> head) {
  final out = Uint8List(32);
  out.setRange(0, head.length, head);
  return out;
}

Future<int> statusFor(Uint8List body, {int status = 200}) async {
  final service = ValidatingImageFileService(
    httpClient: MockClient((_) async => http.Response.bytes(body, status)),
  );
  final res = await service.get('https://example.com/cover');
  return res.statusCode;
}

void main() {
  group('httpUriOrNull', () {
    test('accepts http and https', () {
      expect(httpUriOrNull('http://a.com/x.png'), isNotNull);
      expect(httpUriOrNull('https://a.com/x.png')?.host, 'a.com');
    });

    test('trims whitespace', () {
      expect(httpUriOrNull('  https://a.com/x.png  ')?.host, 'a.com');
    });

    test('rejects null, empty and "null"', () {
      expect(httpUriOrNull(null), isNull);
      expect(httpUriOrNull(''), isNull);
      expect(httpUriOrNull('   '), isNull);
      expect(httpUriOrNull('null'), isNull);
    });

    test('rejects non-http schemes and hostless URIs', () {
      expect(httpUriOrNull('ftp://a.com/x.png'), isNull);
      expect(httpUriOrNull('file:///tmp/x.png'), isNull);
      expect(httpUriOrNull('https:///x.png'), isNull);
      expect(httpUriOrNull('not a uri'), isNull);
    });

    test('rejects SVG favicons', () {
      expect(httpUriOrNull('https://a.com/icon.svg'), isNull);
      expect(httpUriOrNull('https://a.com/icon.SVGZ'), isNull);
    });
  });

  group('isDecodableNetworkImageUri', () {
    test('accepts raster http(s)', () {
      expect(
        isDecodableNetworkImageUri(Uri.parse('https://a.com/a.jpg')),
        isTrue,
      );
    });

    test('rejects svg and other schemes', () {
      expect(
        isDecodableNetworkImageUri(Uri.parse('https://a.com/a.svg')),
        isFalse,
      );
      expect(
        isDecodableNetworkImageUri(Uri.parse('ftp://a.com/a.jpg')),
        isFalse,
      );
    });
  });

  group('image magic validation', () {
    test('accepts JPEG, PNG, GIF, WEBP, BMP and ICO', () async {
      expect(await statusFor(padded([0xFF, 0xD8, 0xFF, 0xE0])), 200);
      expect(await statusFor(padded([0x89, 0x50, 0x4E, 0x47])), 200);
      expect(await statusFor(padded([0x47, 0x49, 0x46, 0x38])), 200);
      expect(
        await statusFor(
          padded([0x52, 0x49, 0x46, 0x46, 0, 0, 0, 0, 0x57, 0x45, 0x42, 0x50]),
        ),
        200,
      );
      expect(await statusFor(padded([0x42, 0x4D])), 200);
      expect(await statusFor(padded([0x00, 0x00, 0x01, 0x00])), 200);
    });

    test('rejects HTML, JSON and XML payloads served with 200', () async {
      expect(await statusFor(padded('<!DOCTYPE html>'.codeUnits)), 415);
      expect(await statusFor(padded('{"error":"nope"}'.codeUnits)), 415);
      expect(await statusFor(padded('[1,2,3]'.codeUnits)), 415);
    });

    test('rejects truncated payloads', () async {
      expect(await statusFor(Uint8List.fromList([0xFF, 0xD8, 0xFF])), 415);
    });

    test('rejects non-2xx responses even with image bytes', () async {
      expect(await statusFor(padded([0xFF, 0xD8, 0xFF]), status: 403), 415);
    });

    test('rejects svg URLs without hitting the network', () async {
      var hits = 0;
      final service = ValidatingImageFileService(
        httpClient: MockClient((_) async {
          hits++;
          return http.Response('', 200);
        }),
      );
      final res = await service.get('https://example.com/a.svg');
      expect(res.statusCode, 415);
      expect(hits, 0);
    });
  });
}
