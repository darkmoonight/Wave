import 'package:wave/domain/entities/history_entry.dart';
import 'package:wave/domain/entities/playable_source.dart';

abstract interface class HistoryRepository {
  Future<List<HistoryEntry>> recent({int limit = 300});
  Future<void> record(PlayableSource source);
  Future<void> clear();
}
