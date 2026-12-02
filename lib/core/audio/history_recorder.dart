import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wave/core/di/core_providers.dart';
import 'package:wave/core/utils/debug_log.dart';
import 'package:wave/domain/entities/playable_source.dart';
import 'package:wave/domain/repositories/history_repository.dart';
import 'package:wave/domain/repositories/library_repository.dart';
import 'package:wave/domain/repositories/radio_repository.dart';

/// Writes a play into the history plus per-source "last played" stats.
class HistoryRecorder {
  HistoryRecorder({
    required this._history,
    required this._library,
    required this._radio,
  });

  final HistoryRepository _history;
  final LibraryRepository _library;
  final RadioRepository _radio;

  Future<void> record(PlayableSource source) async {
    try {
      await _history.record(source);
      switch (source) {
        case LocalTrackSource(:final track):
          await _library.markPlayed(track.id);
        case InternetRadioSource(:final station):
          await _radio.markPlayed(station);
        case RemoteTrackSource() || FmSource():
          break;
      }
    } catch (e) {
      Log.w('HistoryRecorder', 'record failed', e);
    }
  }
}

/// [HistoryRecorder] wired to the history, library, and radio repositories.
final historyRecorderProvider = Provider<HistoryRecorder>((ref) {
  return HistoryRecorder(
    history: ref.watch(historyRepositoryProvider),
    library: ref.watch(libraryRepositoryProvider),
    radio: ref.watch(radioRepositoryProvider),
  );
});
