import 'package:isar_community/isar.dart';
import 'package:wave/data/mappers/history_payload.dart';
import 'package:wave/data/mappers/domain_mapper.dart';
import 'package:wave/data/models/db.dart';
import 'package:wave/domain/entities/history_entry.dart';
import 'package:wave/domain/entities/playable_source.dart';
import 'package:wave/domain/repositories/history_repository.dart';

/// Isar-backed [HistoryRepository].
class IsarHistoryRepository implements HistoryRepository {
  IsarHistoryRepository(this._isar);

  final Isar _isar;

  @override
  Future<List<HistoryEntry>> recent({int limit = 300}) async {
    final rows = await _isar.historyDbs
        .where()
        .sortByPlayedAtDesc()
        .limit(limit)
        .findAll();
    return rows.map(DomainMapper.historyToDomain).toList();
  }

  @override
  Future<void> record(PlayableSource source) async {
    final row = HistoryDb()
      ..sourceKind = switch (source) {
        LocalTrackSource() => 'local',
        RemoteTrackSource() => 'remote',
        InternetRadioSource() => 'radio',
        FmSource() => 'fm',
      }
      ..sourceId = switch (source) {
        LocalTrackSource(:final track) => track.id,
        RemoteTrackSource(:final track) => track.id,
        InternetRadioSource(:final station) => station.uuid,
        FmSource(:final station) => 'fm:${station.frequencyKhz}',
      }
      ..title = source.displayTitle
      ..subtitle = source.displaySubtitle
      ..artworkUri = source.artworkUri?.toString()
      ..payloadJson = HistoryPayload.encode(source)
      ..playedAt = DateTime.now();
    await _isar.writeTxn(() => _isar.historyDbs.put(row));
  }

  @override
  Future<void> clear() async {
    await _isar.writeTxn(() => _isar.historyDbs.clear());
  }

  @override
  PlayableSource? sourceFor(HistoryEntry entry) {
    switch (entry.sourceKind) {
      case 'remote':
        return HistoryPayload.decodeRemote(entry.payloadJson);
      case 'fm':
        final khz = int.tryParse(entry.sourceId.replaceFirst('fm:', ''));
        if (khz == null) return null;
        final station = HistoryPayload.decodeFm(
          entry.payloadJson,
          frequencyKhz: khz,
        );
        return station == null ? null : FmSource(station);
      default:
        return null;
    }
  }
}
