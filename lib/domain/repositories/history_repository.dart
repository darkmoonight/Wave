import 'package:wave/domain/entities/history_entry.dart';
import 'package:wave/domain/entities/playable_source.dart';

/// Storage for playback history.
abstract interface class HistoryRepository {
  Future<List<HistoryEntry>> recent({int limit = 300});
  Future<void> record(PlayableSource source);
  Future<void> clear();

  /// Rebuilds a replayable source from [entry]'s stored payload.
  ///
  /// Only `remote` and `fm` entries carry a payload; returns null for other
  /// kinds or when the payload is missing/invalid.
  PlayableSource? sourceFor(HistoryEntry entry);
}
