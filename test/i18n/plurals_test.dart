import 'package:flutter_test/flutter_test.dart';
import 'package:wave/i18n/strings.g.dart';

void main() {
  test('Russian track counts use one/few/many forms', () async {
    final ru = await AppLocale.ruRu.build();
    expect(ru.tracks_count(count: 1), '1 трек');
    expect(ru.tracks_count(count: 2), '2 трека');
    expect(ru.tracks_count(count: 5), '5 треков');
    expect(ru.tracks_count(count: 11), '11 треков');
    expect(ru.tracks_count(count: 21), '21 трек');
    expect(ru.tracks_count(count: 24), '24 трека');
    expect(ru.tracks_count(count: 0), '0 треков');
  });

  test('English track counts use one/other forms', () {
    final en = AppLocale.enUs.buildSync();
    expect(en.tracks_count(count: 1), '1 track');
    expect(en.tracks_count(count: 3), '3 tracks');
  });
}
