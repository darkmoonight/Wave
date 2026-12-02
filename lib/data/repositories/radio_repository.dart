import 'package:isar_community/isar.dart';
import 'package:wave/data/datasources/radio_browser_api.dart';
import 'package:wave/data/mappers/domain_mapper.dart';
import 'package:wave/data/models/db.dart';
import 'package:wave/data/models/radio_browser_api.dart';
import 'package:wave/domain/entities/app_settings.dart';
import 'package:wave/domain/entities/radio_country.dart';
import 'package:wave/domain/entities/radio_language.dart';
import 'package:wave/domain/entities/radio_station.dart';
import 'package:wave/domain/entities/radio_tag.dart';
import 'package:wave/domain/repositories/radio_repository.dart';

/// [RadioRepository] backed by Radio Browser, with favorites and history in Isar.
class RadioBrowserRepository implements RadioRepository {
  RadioBrowserRepository(this._isar, this._api, {this._settings});

  final Isar _isar;
  final RadioBrowserApi _api;
  AppSettings? _settings;

  void updateSettings(AppSettings settings) => _settings = settings;

  List<RadioStation> _filter(List<RadioStationDto> dtos) {
    final settings = _settings;
    var list = dtos;
    if (settings?.hideBrokenStations ?? true) {
      list = list.where((s) => s.isOk).toList();
    }
    final minBitrate = settings?.minBitrate ?? 0;
    if (minBitrate > 0) {
      list = list.where((s) => (s.bitrate ?? 0) >= minBitrate).toList();
    }
    final codec = settings?.codecFilter ?? '';
    if (codec.isNotEmpty) {
      list = list
          .where((s) => (s.codec ?? '').toLowerCase() == codec.toLowerCase())
          .toList();
    }
    return list.map((e) => e.toDomain()).toList();
  }

  @override
  Future<List<RadioStation>> topStations({int limit = 50}) async {
    final dtos = await _api.topClick(limit: limit);
    return _filter(dtos);
  }

  @override
  Future<List<RadioStation>> search(String query, {int limit = 50}) async {
    final dtos = await _api.search(name: query, limit: limit);
    return _filter(dtos);
  }

  @override
  Future<List<RadioStation>> byCountry(
    String countryCode, {
    int limit = 50,
  }) async {
    final dtos = await _api.byCountry(countryCode, limit: limit);
    return _filter(dtos);
  }

  @override
  Future<List<RadioStation>> byTag(String tag, {int limit = 50}) async {
    final dtos = await _api.byTag(tag, limit: limit);
    return _filter(dtos);
  }

  @override
  Future<List<RadioStation>> byLanguage(
    String language, {
    int limit = 50,
  }) async {
    final dtos = await _api.byLanguage(language, limit: limit);
    return _filter(dtos);
  }

  @override
  Future<List<RadioCountry>> countries() async {
    final dtos = await _api.countries();
    return [
      for (final d in dtos)
        RadioCountry(
          name: d.name ?? '',
          stationCount: d.stationcount ?? 0,
          isoCode: d.iso_3166_1,
        ),
    ];
  }

  @override
  Future<List<RadioLanguage>> languages() async {
    final dtos = await _api.languages();
    return [
      for (final d in dtos)
        RadioLanguage(
          name: d.name ?? '',
          stationCount: d.stationcount ?? 0,
          isoCode: d.iso_639,
        ),
    ];
  }

  @override
  Future<List<RadioTag>> tags() async {
    final dtos = await _api.tags();
    return [
      for (final d in dtos)
        RadioTag(name: d.name ?? '', stationCount: d.stationcount ?? 0),
    ];
  }

  @override
  Future<List<RadioStation>> favorites() async {
    final rows = await _isar.stationDbs
        .filter()
        .isFavoriteEqualTo(true)
        .findAll();
    return rows.map(DomainMapper.stationToDomain).toList();
  }

  @override
  Future<List<RadioStation>> history({int limit = 50}) async {
    final rows = await _isar.stationDbs
        .filter()
        .lastPlayedAtIsNotNull()
        .sortByLastPlayedAtDesc()
        .limit(limit)
        .findAll();
    return rows.map(DomainMapper.stationToDomain).toList();
  }

  @override
  Future<void> addFavorite(RadioStation station) async {
    final row =
        await _isar.stationDbs.filter().uuidEqualTo(station.uuid).findFirst() ??
        StationDb();
    DomainMapper.applyStationToIsar(station, row);
    row.isFavorite = true;
    row.savedAt = DateTime.now();
    await _isar.writeTxn(() => _isar.stationDbs.put(row));
  }

  @override
  Future<void> removeFavorite(String uuid) async {
    final row = await _isar.stationDbs.filter().uuidEqualTo(uuid).findFirst();
    if (row == null) return;
    await _isar.writeTxn(() async {
      row.isFavorite = false;
      await _isar.stationDbs.put(row);
    });
  }

  @override
  Future<void> markPlayed(RadioStation station) async {
    final row =
        await _isar.stationDbs.filter().uuidEqualTo(station.uuid).findFirst() ??
        StationDb();
    DomainMapper.applyStationToIsar(station, row);
    row.lastPlayedAt = DateTime.now();
    await _isar.writeTxn(() => _isar.stationDbs.put(row));
  }

  @override
  Future<void> addCustomStation({
    required String name,
    required String url,
  }) async {
    final uuid = 'custom-${DateTime.now().millisecondsSinceEpoch}';
    final row = StationDb()
      ..uuid = uuid
      ..name = name
      ..url = url
      ..isCustom = true
      ..isFavorite = true
      ..savedAt = DateTime.now();
    await _isar.writeTxn(() => _isar.stationDbs.put(row));
  }

  @override
  Future<RadioStation?> stationByUuid(String uuid) async {
    final row = await _isar.stationDbs.filter().uuidEqualTo(uuid).findFirst();
    return row == null ? null : DomainMapper.stationToDomain(row);
  }

  @override
  Future<Uri> resolvePlayUrl(String stationUuid) =>
      _api.resolvePlayUrl(stationUuid);
}
