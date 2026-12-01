import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:wave/core/audio/source_mapper.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/domain/entities/fm_station.dart';
import 'package:wave/domain/entities/playable_source.dart';
import 'package:wave/domain/entities/radio_station.dart';
import 'package:wave/domain/entities/track.dart';

void main() {
  final localUri = Uri.file('/music/a.mp3');
  final remoteUri = Uri.parse('https://cdn.example.com/a.mp3');

  group('resolveUri', () {
    test('local track uses its file uri', () {
      final s = LocalTrackSource(
        Track(id: '1', title: 'A', sourceUri: localUri),
      );
      expect(SourceMapper.resolveUri(s), localUri);
    });

    test('remote track uses its stream uri', () {
      final s = RemoteTrackSource(
        Track(id: '1', title: 'A', sourceUri: remoteUri),
        providerId: 'audius',
      );
      expect(SourceMapper.resolveUri(s), remoteUri);
    });

    test('radio station uses its url', () {
      const s = InternetRadioSource(
        RadioStation(uuid: 'u', name: 'R', url: 'https://radio.example/live'),
      );
      expect(
        SourceMapper.resolveUri(s),
        Uri.parse('https://radio.example/live'),
      );
    });

    test('fm station uses its stream url', () {
      const s = FmSource(
        FmStation(frequencyKhz: 101700, streamUrl: 'https://fm.example/s'),
      );
      expect(SourceMapper.resolveUri(s), Uri.parse('https://fm.example/s'));
    });

    test('fm station without stream url throws', () {
      const s = FmSource(FmStation(frequencyKhz: 101700));
      expect(() => SourceMapper.resolveUri(s), throwsStateError);
    });

    test('track without source uri throws', () {
      const s = LocalTrackSource(Track(id: '1', title: 'A'));
      expect(() => SourceMapper.resolveUri(s), throwsStateError);
    });
  });

  group('toAudioSource', () {
    test('local files are played directly without headers', () {
      final s = LocalTrackSource(
        Track(id: '1', title: 'A', sourceUri: localUri),
      );
      final audio = SourceMapper.toAudioSource(s);
      expect(audio, isA<UriAudioSource>());
      expect((audio as UriAudioSource).uri, localUri);
      expect(audio.headers, isNull);
    });

    test('remote sources carry the app User-Agent', () {
      final s = RemoteTrackSource(
        Track(id: '1', title: 'A', sourceUri: remoteUri),
        providerId: 'audius',
      );
      final audio = SourceMapper.toAudioSource(s) as UriAudioSource;
      expect(audio.uri, remoteUri);
      expect(audio.headers, {'User-Agent': AppConstants.userAgent});
    });

    test('radio sources carry the app User-Agent', () {
      const s = InternetRadioSource(
        RadioStation(uuid: 'u', name: 'R', url: 'https://radio.example/live'),
      );
      final audio = SourceMapper.toAudioSource(s) as UriAudioSource;
      expect(audio.headers?['User-Agent'], AppConstants.userAgent);
    });

    test('bad sources propagate the error', () {
      const s = RemoteTrackSource(
        Track(id: '1', title: 'A'),
        providerId: 'audius',
      );
      expect(() => SourceMapper.toAudioSource(s), throwsStateError);
    });
  });

  group('isLive', () {
    test('radio and fm are live; tracks are not', () {
      expect(
        SourceMapper.isLive(
          const InternetRadioSource(
            RadioStation(uuid: 'u', name: 'R', url: 'x'),
          ),
        ),
        isTrue,
      );
      expect(
        SourceMapper.isLive(const FmSource(FmStation(frequencyKhz: 1))),
        isTrue,
      );
      expect(
        SourceMapper.isLive(const LocalTrackSource(Track(id: '1', title: 'A'))),
        isFalse,
      );
    });
  });
}
