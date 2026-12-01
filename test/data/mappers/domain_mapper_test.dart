import 'package:flutter_test/flutter_test.dart';
import 'package:wave/data/mappers/domain_mapper.dart';
import 'package:wave/data/models/db.dart';
import 'package:wave/domain/entities/app_settings.dart';
import 'package:wave/domain/entities/radio_station.dart';

void main() {
  group('settings', () {
    test('defaults round-trip domain -> isar -> domain', () {
      const settings = AppSettings();
      final db = Settings();
      DomainMapper.applySettingsToIsar(settings, db);
      expect(DomainMapper.settingsToDomain(db), settings);
    });

    test('customised settings round-trip', () {
      const settings = AppSettings(
        onboard: true,
        theme: 'dark',
        materialColor: true,
        colorPalette: 'teal',
        amoledTheme: true,
        appFont: 'roboto',
        language: 'ru-RU',
        gridColumns: 3,
        libraryViewMode: 'grid',
        defaultTab: 2,
        gapless: true,
        crossfadeSeconds: 6,
        skipSilence: true,
        playbackSpeed: 1.25,
        pauseOnHeadsetUnplug: false,
        resumeOnHeadsetConnect: true,
        duckOnFocusLoss: false,
        libraryFolders: ['/music', '/music2'],
        excludedFolders: ['/music/podcasts'],
        minTrackSeconds: 45,
        trackSort: 'artist:desc',
        albumSort: 'artist',
        radioCountryCode: 'DE',
        hideBrokenStations: false,
        minBitrate: 128,
        codecFilter: 'mp3',
        meteredWarning: false,
        fmRegion: 'usa',
        fmStepKhz: 200,
        fmRds: false,
        equalizerEnabled: true,
        equalizerBands: [1.0, -2.5, 0.0],
      );
      final db = Settings();
      DomainMapper.applySettingsToIsar(settings, db);
      expect(DomainMapper.settingsToDomain(db), settings);
    });

    test('null theme falls back to system', () {
      final db = Settings()..theme = null;
      expect(DomainMapper.settingsToDomain(db).theme, 'system');
    });

    test('lists are copied, not aliased', () {
      final db = Settings();
      final folders = ['/a'];
      DomainMapper.applySettingsToIsar(
        AppSettings(libraryFolders: folders),
        db,
      );
      folders.add('/b');
      expect(db.libraryFolders, ['/a']);
    });
  });

  group('track', () {
    test('maps all fields and builds file uris', () {
      final db = TrackDb()
        ..trackId = 't1'
        ..title = 'Song'
        ..artist = 'Artist'
        ..album = 'Album'
        ..durationMs = 183000
        ..artworkPath = '/art/a.jpg'
        ..sourcePath = '/music/a.mp3'
        ..providerId = 'local'
        ..trackNumber = 3
        ..year = 1999;
      final t = DomainMapper.trackToDomain(db);
      expect(t.id, 't1');
      expect(t.title, 'Song');
      expect(t.artist, 'Artist');
      expect(t.album, 'Album');
      expect(t.duration, const Duration(milliseconds: 183000));
      expect(t.artworkUri, Uri.file('/art/a.jpg'));
      expect(t.sourceUri, Uri.file('/music/a.mp3'));
      expect(t.providerId, 'local');
      expect(t.trackNumber, 3);
      expect(t.year, 1999);
    });

    test('missing optional fields stay null', () {
      final db = TrackDb()
        ..trackId = 't1'
        ..title = 'Song';
      final t = DomainMapper.trackToDomain(db);
      expect(t.duration, isNull);
      expect(t.artworkUri, isNull);
      expect(t.sourceUri, isNull);
      expect(t.artist, '');
    });
  });

  group('station', () {
    test('round-trips through StationDb', () {
      const station = RadioStation(
        uuid: 'u1',
        name: 'Radio One',
        url: 'https://r.example/live',
        homepage: 'https://r.example',
        favicon: 'https://r.example/f.png',
        country: 'Germany',
        countryCode: 'DE',
        language: 'german',
        tags: 'pop,rock',
        codec: 'mp3',
        bitrate: 128,
        geoLat: 52.5,
        geoLon: 13.4,
      );
      final db = StationDb();
      DomainMapper.applyStationToIsar(station, db);
      expect(DomainMapper.stationToDomain(db), station);
    });
  });

  test('fm preset maps to FmStation', () {
    final db = FmPresetDb()
      ..frequencyKhz = 101700
      ..name = 'Jazz'
      ..rdsPi = 'C123'
      ..rdsPs = 'JAZZFM'
      ..radioBrowserUuid = 'u'
      ..streamUrl = 'https://fm.example/s';
    final s = DomainMapper.fmPresetToDomain(db);
    expect(s.frequencyKhz, 101700);
    expect(s.name, 'Jazz');
    expect(s.rdsPs, 'JAZZFM');
    expect(s.streamUrl, 'https://fm.example/s');
  });

  test('playlist and history map their fields', () {
    final now = DateTime(2026, 1, 2);
    final p = DomainMapper.playlistToDomain(
      PlaylistDb()
        ..playlistId = 'p1'
        ..name = 'Mix'
        ..trackIds = ['a', 'b']
        ..createdAt = now
        ..updatedAt = now,
    );
    expect(p.id, 'p1');
    expect(p.trackIds, ['a', 'b']);

    final h = DomainMapper.historyToDomain(
      HistoryDb()
        ..sourceKind = 'local'
        ..sourceId = 't1'
        ..title = 'Song'
        ..playedAt = now,
    );
    expect(h.sourceKind, 'local');
    expect(h.sourceId, 't1');
    expect(h.playedAt, now);
  });
}
