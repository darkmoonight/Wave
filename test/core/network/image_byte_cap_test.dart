import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:wave/core/network/validating_image_cache.dart';

void main() {
  test('rejects responses whose Content-Length exceeds 5 MB', () async {
    final service = ValidatingImageFileService(
      httpClient: MockClient(
        (_) async => http.Response.bytes(
          Uint8List(0),
          200,
          headers: {'content-length': '${6 * 1024 * 1024}'},
        ),
      ),
    );
    final res = await service.get('https://example.com/huge.jpg');
    expect(res.statusCode, 415);
  });

  test('rejects bodies that grow past 5 MB without Content-Length', () async {
    final service = ValidatingImageFileService(
      httpClient: MockClient((request) async {
        // JPEG magic so validation would otherwise accept a small image.
        final chunk = Uint8List(256 * 1024);
        chunk[0] = 0xFF;
        chunk[1] = 0xD8;
        chunk[2] = 0xFF;
        final parts = List.generate(24, (_) => chunk); // 6 MB
        return http.Response.bytes(
          Uint8List.fromList(parts.expand((e) => e).toList()),
          200,
        );
      }),
    );
    final res = await service.get('https://example.com/stream.jpg');
    expect(res.statusCode, 415);
  });
}
