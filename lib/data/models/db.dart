import 'package:isar_community/isar.dart';

part 'db.g.dart';

/// App preferences persisted in Isar.
@collection
class Settings {
  Id id = Isar.autoIncrement;
  bool onboard = false;
  String? theme = 'system';
  bool materialColor = false;
  String colorPalette = 'indigo';
  bool amoledTheme = false;
  String appFont = 'ubuntu';
  String? language;

  bool playerArtworkColors = true;
  bool playerBlurBackground = true;
  int gridColumns = 2;
  String libraryViewMode = 'list';
  int defaultTab = 0;

  bool gapless = false;
  int crossfadeSeconds = 0;
  bool skipSilence = false;
  double playbackSpeed = 1.0;
  bool pauseOnHeadsetUnplug = true;
  bool resumeOnHeadsetConnect = false;
  bool duckOnFocusLoss = true;

  List<String> libraryFolders = [];
  List<String> excludedFolders = [];
  int minTrackSeconds = 30;
  String trackSort = 'title';
  String albumSort = 'title';

  String? radioCountryCode;
  bool hideBrokenStations = true;
  int minBitrate = 0;
  String codecFilter = '';
  bool meteredWarning = true;

  String fmRegion = 'europe';
  int fmStepKhz = 100;
  bool fmRds = true;

  bool equalizerEnabled = false;
  List<double> equalizerBands = [];
}

/// Isar collection for a library or provider track, unique by `trackId`.
@collection
class TrackDb {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String trackId;

  late String title;
  String artist = '';
  String album = '';
  String genre = '';
  String folderPath = '';
  int? durationMs;
  String? artworkPath;
  String? sourcePath;
  String? providerId;
  int? trackNumber;
  int? year;
  int playCount = 0;
  bool isFavorite = false;
  DateTime? indexedAt;
  DateTime? lastPlayedAt;
}

/// Isar collection for a saved internet radio station, unique by `uuid`.
@collection
class StationDb {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String uuid;

  late String name;
  late String url;
  String? homepage;
  String? favicon;
  String? country;
  String? countryCode;
  String? language;
  String? tags;
  String? codec;
  int? bitrate;
  double? geoLat;
  double? geoLon;
  bool isFavorite = false;
  bool isCustom = false;
  DateTime? savedAt;
  DateTime? lastPlayedAt;
}

/// Isar collection for an FM preset, unique by `frequencyKhz`.
@collection
class FmPresetDb {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late int frequencyKhz;

  String? name;
  String? rdsPi;
  String? rdsPs;
  String? radioBrowserUuid;
  String? streamUrl;
  DateTime? savedAt;
}

/// Isar collection for a user playlist storing ordered track ids.
@collection
class PlaylistDb {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String playlistId;

  late String name;
  List<String> trackIds = [];
  DateTime? createdAt;
  DateTime? updatedAt;
}

/// Isar collection for one playback history entry.
@collection
class HistoryDb {
  Id id = Isar.autoIncrement;

  late String sourceKind;
  late String sourceId;
  String? title;
  String? subtitle;
  String? artworkUri;
  String? payloadJson;
  int durationMs = 0;
  DateTime playedAt = DateTime.now();
}
