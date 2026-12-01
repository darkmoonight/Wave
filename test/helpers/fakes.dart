import 'package:wave/domain/entities/app_settings.dart';
import 'package:wave/domain/entities/history_entry.dart';
import 'package:wave/domain/entities/library_folder.dart';
import 'package:wave/domain/entities/playable_source.dart';
import 'package:wave/domain/entities/radio_country.dart';
import 'package:wave/domain/entities/radio_language.dart';
import 'package:wave/domain/entities/radio_station.dart';
import 'package:wave/domain/entities/radio_tag.dart';
import 'package:wave/domain/entities/track.dart';
import 'package:wave/domain/repositories/history_repository.dart';
import 'package:wave/domain/repositories/library_repository.dart';
import 'package:wave/domain/repositories/radio_repository.dart';
import 'package:wave/domain/repositories/settings_repository.dart';

/// In-memory [LibraryRepository]; unused methods throw [UnimplementedError].
class FakeLibraryRepository implements LibraryRepository {
  FakeLibraryRepository({
    List<Track>? tracks,
    List<LibraryFolder>? folders,
    this.albumCount = 0,
    this.artistCount = 0,
  }) : tracks = tracks ?? [],
       folders = folders ?? [];

  final List<Track> tracks;
  final List<LibraryFolder> folders;
  int albumCount;
  int artistCount;
  final Set<String> favoriteIds = {};

  @override
  Future<List<Track>> getTracks() async => List.of(tracks);

  @override
  Future<List<LibraryFolder>> getFolders() async => List.of(folders);

  @override
  Future<int> countTracks() async => tracks.length;

  @override
  Future<int> countAlbums() async => albumCount;

  @override
  Future<int> countArtists() async => artistCount;

  @override
  Future<List<Track>> recent({int limit = 20}) async =>
      tracks.take(limit).toList();

  @override
  Future<List<Track>> mostPlayed({int limit = 20}) async =>
      tracks.reversed.take(limit).toList();

  @override
  Future<List<Track>> favorites() async => [
    for (final t in tracks)
      if (favoriteIds.contains(t.id)) t,
  ];

  @override
  Future<List<Track>> recentlyAdded({int limit = 20}) async =>
      tracks.take(limit).toList();

  @override
  Future<void> setFavorite(String trackId, bool favorite) async {
    favorite ? favoriteIds.add(trackId) : favoriteIds.remove(trackId);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError(
    'FakeLibraryRepository.${invocation.memberName}',
  );
}

/// In-memory [RadioRepository]; counts calls so tests can detect refetches.
class FakeRadioRepository implements RadioRepository {
  FakeRadioRepository({
    List<RadioStation>? stations,
    List<RadioCountry>? countries,
  }) : stations = stations ?? [],
       countryList = countries ?? [];

  final List<RadioStation> stations;
  final List<RadioCountry> countryList;
  final List<RadioStation> favoriteStations = [];

  int topCalls = 0;
  int countriesCalls = 0;
  int byCountryCalls = 0;

  @override
  Future<List<RadioStation>> topStations({int limit = 50}) async {
    topCalls++;
    return stations.take(limit).toList();
  }

  @override
  Future<List<RadioStation>> byCountry(
    String countryCode, {
    int limit = 50,
  }) async {
    byCountryCalls++;
    return [
      for (final s in stations)
        if (s.countryCode == countryCode) s,
    ];
  }

  @override
  Future<List<RadioCountry>> countries() async {
    countriesCalls++;
    return List.of(countryList);
  }

  @override
  Future<List<RadioLanguage>> languages() async => const [];

  @override
  Future<List<RadioTag>> tags() async => const [];

  @override
  Future<List<RadioStation>> favorites() async => List.of(favoriteStations);

  @override
  Future<void> addFavorite(RadioStation station) async =>
      favoriteStations.add(station);

  @override
  Future<void> removeFavorite(String uuid) async =>
      favoriteStations.removeWhere((s) => s.uuid == uuid);

  @override
  Future<RadioStation?> stationByUuid(String uuid) async =>
      stations.where((s) => s.uuid == uuid).firstOrNull;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('FakeRadioRepository.${invocation.memberName}');
}

/// In-memory [HistoryRepository].
class FakeHistoryRepository implements HistoryRepository {
  FakeHistoryRepository({List<HistoryEntry>? entries})
    : entries = entries ?? [];

  final List<HistoryEntry> entries;
  final List<PlayableSource> recorded = [];

  @override
  Future<List<HistoryEntry>> recent({int limit = 300}) async =>
      entries.take(limit).toList();

  @override
  Future<void> record(PlayableSource source) async => recorded.add(source);

  @override
  Future<void> clear() async => entries.clear();

  @override
  PlayableSource? sourceFor(HistoryEntry entry) => null;
}

/// In-memory [SettingsRepository] that remembers every saved value.
class FakeSettingsRepository implements SettingsRepository {
  FakeSettingsRepository([this.stored = const AppSettings()]);

  AppSettings stored;
  final List<AppSettings> saves = [];

  @override
  Future<AppSettings> load() async => stored;

  @override
  Future<void> save(AppSettings settings) async {
    stored = settings;
    saves.add(settings);
  }
}
