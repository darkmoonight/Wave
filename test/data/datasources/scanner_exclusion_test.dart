import 'package:flutter_test/flutter_test.dart';
import 'package:wave/data/datasources/local_media_scanner.dart';

void main() {
  bool excluded(String path, List<String> list) =>
      LocalMediaScanner.isExcluded(path, list);

  test('files inside an excluded folder are excluded', () {
    expect(excluded('/music/podcasts/a.mp3', ['/music/podcasts']), isTrue);
    expect(
      excluded('/music/podcasts/deep/er/a.mp3', ['/music/podcasts']),
      isTrue,
    );
  });

  test('the excluded folder itself is excluded', () {
    expect(excluded('/music/podcasts', ['/music/podcasts']), isTrue);
  });

  test('sibling folders sharing a name prefix are NOT excluded', () {
    // Regression class: naive startsWith("/music") also matched "/music2".
    expect(excluded('/music2/a.mp3', ['/music']), isFalse);
    expect(excluded('/music/a.mp3', ['/music2']), isFalse);
    expect(excluded('/music/podcasts2/a.mp3', ['/music/podcasts']), isFalse);
    expect(excluded('/music-old/a.mp3', ['/music']), isFalse);
  });

  test('trailing separators on the excluded path are tolerated', () {
    expect(excluded('/music/podcasts/a.mp3', ['/music/podcasts/']), isTrue);
    expect(excluded('/music2/a.mp3', ['/music/']), isFalse);
  });

  test('parents of an excluded folder are not excluded', () {
    expect(excluded('/music/a.mp3', ['/music/podcasts']), isFalse);
  });

  test('empty entries and empty lists exclude nothing', () {
    expect(excluded('/music/a.mp3', const []), isFalse);
    expect(excluded('/music/a.mp3', ['']), isFalse);
  });

  test('any matching entry wins', () {
    expect(excluded('/b/x.mp3', ['/a', '/b', '/c']), isTrue);
    expect(excluded('/d/x.mp3', ['/a', '/b', '/c']), isFalse);
  });
}
