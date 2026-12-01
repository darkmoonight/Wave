import 'dart:async';
import 'dart:ui' as ui;

import 'package:isar_community/isar.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/core/utils/debug_log.dart';
import 'package:wave/data/datasources/radio_browser_api.dart';
import 'package:wave/data/mappers/domain_mapper.dart';
import 'package:wave/data/models/db.dart';
import 'package:wave/data/models/radio_browser_api.dart';
import 'package:wave/domain/entities/app_settings.dart';
import 'package:wave/domain/entities/fm_station.dart';
import 'package:wave/domain/repositories/fm_repository.dart';

/// FM "tuner" backed by internet streams from Radio Browser.
///
/// Station names containing a frequency (e.g. `Radio X 101.2 FM`) are mapped
/// to that frequency. Presets are persisted in Isar ([FmPresetDb]).
class StreamFmRepository implements FmRepository {
  StreamFmRepository(this._isar, this._api, {required this.readSettings});

  final Isar _isar;
  final RadioBrowserApi _api;
  final AppSettings Function() readSettings;

  /// Matches `101.2` / `98,5`; ignores digits embedded in longer numbers.
  static final _freqPattern = RegExp(r'(?<![\d.,])(\d{2,3}[.,]\d)');

  List<FmStation> _scanCache = const [];
  int _currentKhz = AppConstants.fmBandMinKhz;

  /// Parses a frequency in kHz from [name], or null when absent/out of band.
  static int? parseFrequencyKhz(String name) {
    for (final m in _freqPattern.allMatches(name)) {
      final mhz = double.tryParse(m.group(1)!.replaceAll(',', '.'));
      if (mhz == null) continue;
      final khz = (mhz * 1000).round();
      if (khz >= AppConstants.fmBandMinKhz &&
          khz <= AppConstants.fmBandMaxKhz) {
        return khz;
      }
    }
    return null;
  }

  @override
  Future<FmCapability> capability() async => FmCapability.streamFallback;

  @override
  Future<bool> isHeadsetConnected() async => true;

  @override
  Future<void> powerOn() async {}

  @override
  Future<void> powerOff() async {}

  @override
  Future<void> tune(int frequencyKhz) async {
    _currentKhz = frequencyKhz;
  }

  String? get _countryCode {
    final settings = readSettings();
    final code =
        settings.radioCountryCode ??
        ui.PlatformDispatcher.instance.locale.countryCode;
    return code == null || code.isEmpty ? null : code.toUpperCase();
  }

  @override
  Future<List<FmStation>> scan() async {
    final code = _countryCode;
    final dtos = await _api.search(
      countryCode: code,
      name: code == null ? 'fm' : null,
      limit: 1000,
    );
    final byFrequency = <int, FmStation>{};
    for (final dto in dtos) {
      if (!dto.isOk) continue;
      final station = _toFmStation(dto);
      // Results are ordered by click count, so the first hit per frequency wins.
      if (station != null) {
        byFrequency.putIfAbsent(station.frequencyKhz, () => station);
      }
    }
    _scanCache = byFrequency.values.toList()
      ..sort((a, b) => a.frequencyKhz.compareTo(b.frequencyKhz));
    return _scanCache;
  }

  FmStation? _toFmStation(RadioStationDto dto) {
    final name = dto.name;
    final khz = name == null ? null : parseFrequencyKhz(name);
    final domain = dto.toDomain();
    if (khz == null || domain.url.isEmpty) return null;
    return FmStation(
      frequencyKhz: khz,
      name: domain.name,
      radioBrowserUuid: domain.uuid,
      streamUrl: domain.url,
    );
  }

  @override
  Future<FmStation?> seek({required bool up}) async {
    if (_scanCache.isEmpty) {
      try {
        await scan();
      } catch (e) {
        Log.w('StreamFm', 'seek scan failed', e);
      }
    }
    final known = <int, FmStation>{
      for (final s in _scanCache) s.frequencyKhz: s,
      for (final s in await presets()) s.frequencyKhz: s,
    };
    if (known.isEmpty) return null;
    final sorted = known.keys.toList()..sort();
    final next = up
        ? sorted.where((k) => k > _currentKhz).firstOrNull ?? sorted.first
        : sorted.reversed.where((k) => k < _currentKhz).firstOrNull ??
              sorted.last;
    _currentKhz = next;
    return known[next];
  }

  @override
  Future<FmStation?> lookup(int frequencyKhz) async {
    final preset = await _isar.fmPresetDbs
        .filter()
        .frequencyKhzEqualTo(frequencyKhz)
        .findFirst();
    if (preset != null && (preset.streamUrl ?? '').isNotEmpty) {
      return DomainMapper.fmPresetToDomain(preset);
    }
    final cached = _scanCache
        .where((s) => s.frequencyKhz == frequencyKhz)
        .firstOrNull;
    if (cached != null) return cached;
    return preset == null ? null : DomainMapper.fmPresetToDomain(preset);
  }

  @override
  Future<List<FmStation>> presets() async {
    final rows = await _isar.fmPresetDbs.where().sortByFrequencyKhz().findAll();
    return rows.map(DomainMapper.fmPresetToDomain).toList();
  }

  @override
  Future<void> savePreset(FmStation station) async {
    final row =
        await _isar.fmPresetDbs
            .filter()
            .frequencyKhzEqualTo(station.frequencyKhz)
            .findFirst() ??
        FmPresetDb();
    row.frequencyKhz = station.frequencyKhz;
    row.name = station.name ?? row.name;
    row.rdsPi = station.rdsPi ?? row.rdsPi;
    row.rdsPs = station.rdsPs ?? row.rdsPs;
    row.radioBrowserUuid = station.radioBrowserUuid ?? row.radioBrowserUuid;
    row.streamUrl = station.streamUrl ?? row.streamUrl;
    row.savedAt = DateTime.now();
    await _isar.writeTxn(() => _isar.fmPresetDbs.put(row));
  }

  @override
  Future<void> removePreset(int frequencyKhz) async {
    await _isar.writeTxn(() async {
      await _isar.fmPresetDbs
          .filter()
          .frequencyKhzEqualTo(frequencyKhz)
          .deleteAll();
    });
  }

  @override
  Stream<FmStation> rdsUpdates() => const Stream.empty();
}
