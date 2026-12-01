import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:wave/data/mappers/history_payload.dart';
import 'package:wave/domain/entities/fm_station.dart';
import 'package:wave/domain/entities/playable_source.dart';
import 'package:wave/domain/entities/radio_station.dart';
import 'package:wave/domain/entities/track.dart';

void main() {
  group('remote tracks', () {
    final track = Track(
      id: 'abc',
      title: 'Song',
      artist: 'Artist',
      album: 'Album',
      duration: const Duration(seconds: 200),
      artworkUri: Uri.parse('https://cdn.example.com/a.jpg'),
      sourceUri: Uri.parse('https://cdn.example.com/a.mp3'),
      providerId: 'audius',
    );

    test('encode then decode keeps the track and provider', () {
      final json = HistoryPayload.encode(
        RemoteTrackSource(track, providerId: 'audius'),
      );
      expect(json, isNotNull);
      final decoded = HistoryPayload.decodeRemote(json)!;
      expect(decoded.providerId, 'audius');
      expect(decoded.track.id, 'abc');
      expect(decoded.track.title, 'Song');
      expect(decoded.track.artist, 'Artist');
      expect(decoded.track.album, 'Album');
      expect(decoded.track.duration, const Duration(seconds: 200));
      expect(decoded.track.artworkUri, track.artworkUri);
      expect(decoded.track.sourceUri, track.sourceUri);
      expect(decoded.key, 'remote:audius:abc');
    });

    test('missing optional fields decode to defaults', () {
      final json = jsonEncode({
        'providerId': 'p',
        'track': {'id': '1', 'title': 'T'},
      });
      final d = HistoryPayload.decodeRemote(json)!;
      expect(d.track.artist, '');
      expect(d.track.duration, isNull);
      expect(d.track.sourceUri, isNull);
    });

    test('invalid payloads decode to null', () {
      expect(HistoryPayload.decodeRemote(null), isNull);
      expect(HistoryPayload.decodeRemote(''), isNull);
      expect(HistoryPayload.decodeRemote('not json'), isNull);
      expect(HistoryPayload.decodeRemote('[1,2]'), isNull);
      expect(HistoryPayload.decodeRemote('{"track":{}}'), isNull);
      expect(
        HistoryPayload.decodeRemote('{"providerId":"p","track":{"id":"1"}}'),
        isNull,
      );
    });
  });

  group('fm stations', () {
    test('encode then decode keeps the station', () {
      const station = FmStation(
        frequencyKhz: 101700,
        name: 'Jazz',
        radioBrowserUuid: 'uuid',
        streamUrl: 'https://fm.example/s',
      );
      final json = HistoryPayload.encode(const FmSource(station));
      final d = HistoryPayload.decodeFm(json, frequencyKhz: 0)!;
      expect(d.frequencyKhz, 101700);
      expect(d.name, 'Jazz');
      expect(d.radioBrowserUuid, 'uuid');
      expect(d.streamUrl, 'https://fm.example/s');
    });

    test('falls back to the provided frequency', () {
      final d = HistoryPayload.decodeFm('{"name":"X"}', frequencyKhz: 88500)!;
      expect(d.frequencyKhz, 88500);
      expect(d.name, 'X');
    });

    test('invalid payloads decode to null', () {
      expect(HistoryPayload.decodeFm(null, frequencyKhz: 1), isNull);
      expect(HistoryPayload.decodeFm('nope', frequencyKhz: 1), isNull);
    });
  });

  test('local and radio sources need no payload', () {
    expect(
      HistoryPayload.encode(const LocalTrackSource(Track(id: '1', title: 'T'))),
      isNull,
    );
    expect(
      HistoryPayload.encode(
        const InternetRadioSource(RadioStation(uuid: 'u', name: 'R', url: 'x')),
      ),
      isNull,
    );
  });
}
