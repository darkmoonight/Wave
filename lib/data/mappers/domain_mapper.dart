import 'package:wave/data/models/db.dart';
import 'package:wave/domain/entities/app_settings.dart';
import 'package:wave/domain/entities/fm_station.dart';
import 'package:wave/domain/entities/history_entry.dart';
import 'package:wave/domain/entities/playlist.dart';
import 'package:wave/domain/entities/radio_station.dart';
import 'package:wave/domain/entities/track.dart';

/// Converts between Isar models in `db.dart` and domain entities.
abstract final class DomainMapper {
  static AppSettings settingsToDomain(Settings s) => AppSettings(
    onboard: s.onboard,
    theme: s.theme ?? 'system',
    materialColor: s.materialColor,
    colorPalette: s.colorPalette,
    amoledTheme: s.amoledTheme,
    appFont: s.appFont,
    language: s.language,
    playerArtworkColors: s.playerArtworkColors,
    playerBlurBackground: s.playerBlurBackground,
    gridColumns: s.gridColumns,
    libraryViewMode: s.libraryViewMode,
    defaultTab: s.defaultTab,
    gapless: s.gapless,
    crossfadeSeconds: s.crossfadeSeconds,
    skipSilence: s.skipSilence,
    playbackSpeed: s.playbackSpeed,
    pauseOnHeadsetUnplug: s.pauseOnHeadsetUnplug,
    resumeOnHeadsetConnect: s.resumeOnHeadsetConnect,
    duckOnFocusLoss: s.duckOnFocusLoss,
    libraryFolders: List<String>.from(s.libraryFolders),
    excludedFolders: List<String>.from(s.excludedFolders),
    minTrackSeconds: s.minTrackSeconds,
    trackSort: s.trackSort,
    albumSort: s.albumSort,
    radioCountryCode: s.radioCountryCode,
    hideBrokenStations: s.hideBrokenStations,
    minBitrate: s.minBitrate,
    codecFilter: s.codecFilter,
    meteredWarning: s.meteredWarning,
    fmRegion: s.fmRegion,
    fmStepKhz: s.fmStepKhz,
    fmRds: s.fmRds,
    equalizerEnabled: s.equalizerEnabled,
    equalizerBands: List<double>.from(s.equalizerBands),
  );

  static void applySettingsToIsar(AppSettings source, Settings target) {
    target.onboard = source.onboard;
    target.theme = source.theme;
    target.materialColor = source.materialColor;
    target.colorPalette = source.colorPalette;
    target.amoledTheme = source.amoledTheme;
    target.appFont = source.appFont;
    target.language = source.language;
    target.playerArtworkColors = source.playerArtworkColors;
    target.playerBlurBackground = source.playerBlurBackground;
    target.gridColumns = source.gridColumns;
    target.libraryViewMode = source.libraryViewMode;
    target.defaultTab = source.defaultTab;
    target.gapless = source.gapless;
    target.crossfadeSeconds = source.crossfadeSeconds;
    target.skipSilence = source.skipSilence;
    target.playbackSpeed = source.playbackSpeed;
    target.pauseOnHeadsetUnplug = source.pauseOnHeadsetUnplug;
    target.resumeOnHeadsetConnect = source.resumeOnHeadsetConnect;
    target.duckOnFocusLoss = source.duckOnFocusLoss;
    target.libraryFolders = List<String>.from(source.libraryFolders);
    target.excludedFolders = List<String>.from(source.excludedFolders);
    target.minTrackSeconds = source.minTrackSeconds;
    target.trackSort = source.trackSort;
    target.albumSort = source.albumSort;
    target.radioCountryCode = source.radioCountryCode;
    target.hideBrokenStations = source.hideBrokenStations;
    target.minBitrate = source.minBitrate;
    target.codecFilter = source.codecFilter;
    target.meteredWarning = source.meteredWarning;
    target.fmRegion = source.fmRegion;
    target.fmStepKhz = source.fmStepKhz;
    target.fmRds = source.fmRds;
    target.equalizerEnabled = source.equalizerEnabled;
    target.equalizerBands = List<double>.from(source.equalizerBands);
  }

  static Track trackToDomain(TrackDb t) => Track(
    id: t.trackId,
    title: t.title,
    artist: t.artist,
    album: t.album,
    duration: t.durationMs != null
        ? Duration(milliseconds: t.durationMs!)
        : null,
    artworkUri: t.artworkPath != null ? Uri.file(t.artworkPath!) : null,
    sourceUri: t.sourcePath != null ? Uri.file(t.sourcePath!) : null,
    providerId: t.providerId,
    trackNumber: t.trackNumber,
    year: t.year,
  );

  static RadioStation stationToDomain(StationDb s) => RadioStation(
    uuid: s.uuid,
    name: s.name,
    url: s.url,
    homepage: s.homepage,
    favicon: s.favicon,
    country: s.country,
    countryCode: s.countryCode,
    language: s.language,
    tags: s.tags,
    codec: s.codec,
    bitrate: s.bitrate,
    geoLat: s.geoLat,
    geoLon: s.geoLon,
  );

  static void applyStationToIsar(RadioStation source, StationDb target) {
    target.uuid = source.uuid;
    target.name = source.name;
    target.url = source.url;
    target.homepage = source.homepage;
    target.favicon = source.favicon;
    target.country = source.country;
    target.countryCode = source.countryCode;
    target.language = source.language;
    target.tags = source.tags;
    target.codec = source.codec;
    target.bitrate = source.bitrate;
    target.geoLat = source.geoLat;
    target.geoLon = source.geoLon;
  }

  static FmStation fmPresetToDomain(FmPresetDb p) => FmStation(
    frequencyKhz: p.frequencyKhz,
    name: p.name,
    rdsPi: p.rdsPi,
    rdsPs: p.rdsPs,
    radioBrowserUuid: p.radioBrowserUuid,
    streamUrl: p.streamUrl,
  );

  static Playlist playlistToDomain(PlaylistDb p) => Playlist(
    id: p.playlistId,
    name: p.name,
    trackIds: List<String>.from(p.trackIds),
    createdAt: p.createdAt,
    updatedAt: p.updatedAt,
  );

  static HistoryEntry historyToDomain(HistoryDb h) => HistoryEntry(
    id: h.id,
    sourceKind: h.sourceKind,
    sourceId: h.sourceId,
    title: h.title,
    subtitle: h.subtitle,
    artworkUri: h.artworkUri,
    playedAt: h.playedAt,
    payloadJson: h.payloadJson,
  );
}
