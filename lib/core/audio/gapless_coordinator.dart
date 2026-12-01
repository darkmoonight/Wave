import 'package:wave/core/audio/play_queue.dart';
import 'package:wave/core/audio/playable_source_resolver.dart';
import 'package:wave/core/audio/playback_state.dart';
import 'package:wave/core/utils/debug_log.dart';
import 'package:wave/domain/entities/playable_source.dart';

/// Keeps the engine's prefetched "next track" in sync with the [PlayQueue].
class GaplessCoordinator {
  GaplessCoordinator({
    required this._queue,
    required this._resolver,
    required this._enabled,
    required this._setNext,
  });

  final PlayQueue _queue;
  final PlayableSourceResolver Function() _resolver;
  final bool Function() _enabled;
  final Future<void> Function(PlayableSource? next) _setNext;
  int _generation = 0;

  /// Drops any in-flight prefetch (e.g. the current track changed).
  void invalidate() => _generation++;

  /// Re-resolves the next track for [current] and hands it to the engine.
  /// A newer refresh or [invalidate] supersedes this one.
  Future<void> refresh(PlayableSource? current) async {
    final generation = ++_generation;
    try {
      final next = await _resolveNext(current);
      if (generation != _generation) return;
      await _setNext(next);
    } catch (e) {
      Log.w('GaplessCoordinator', 'refresh failed', e);
    }
  }

  /// Null for live sources, the last track, repeat-one, gapless off, or when
  /// a mobile-data confirmation would be needed.
  Future<PlayableSource?> _resolveNext(PlayableSource? current) async {
    if (!_enabled() || _queue.repeat == PlaybackRepeatMode.one) return null;
    if (current is! LocalTrackSource && current is! RemoteTrackSource) {
      return null;
    }
    final index = _queue.gaplessNextIndex();
    if (index == null) return null;
    final next = _queue.items[index];
    if (next is LocalTrackSource) return next;
    if (next is! RemoteTrackSource) return null;

    final resolver = _resolver();
    if (!await resolver.isAllowed(next, interactive: false)) return null;
    try {
      return await resolver.resolveRemote(next);
    } catch (e) {
      Log.w('GaplessCoordinator', 'resolve failed', e);
      return null;
    }
  }
}
