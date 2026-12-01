import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:wave/data/datasources/local_media_scanner.dart';

void main() {
  test('large covers are shrunk to the max edge, keeping aspect ratio', () {
    final source = img.encodePng(img.Image(width: 1200, height: 800));
    final out = img.decodeImage(downscaleArtwork(source))!;
    expect(out.width, artworkMaxEdge);
    expect(out.height, closeTo(341, 1));
  });

  test('small covers are kept byte-for-byte', () {
    final source = img.encodeJpg(img.Image(width: 300, height: 300));
    expect(identical(downscaleArtwork(source), source), isTrue);
  });

  test('undecodable bytes are returned unchanged', () {
    final junk = img.encodePng(img.Image(width: 1, height: 1)).sublist(0, 8);
    expect(downscaleArtwork(junk), junk);
  });
}
