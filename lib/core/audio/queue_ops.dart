import 'dart:async';

import 'package:wave/core/audio/play_queue.dart';
import 'package:wave/domain/entities/playable_source.dart';

/// Queue mutations for [PlaybackController]: operate on the [PlayQueue] and
/// ask the controller to publish the result via [publish].
class QueueOps {
  QueueOps({
    required this.queue,
    required this.currentSource,
    required this.hasSource,
    required this.publish,
    required this.play,
    required this.start,
  });

  final PlayQueue queue;
  final PlayableSource? Function() currentSource;
  final bool Function() hasSource;

  /// Publishes the queue into UI state, optionally re-syncing gapless prefetch.
  final void Function({bool refreshGapless}) publish;

  /// Loads [source] with [queue] and starts it.
  final Future<void> Function(
    PlayableSource source, {
    List<PlayableSource>? queue,
  })
  play;

  /// Starts [source] at [index] without touching the queue.
  final Future<void> Function(PlayableSource source, int index, String label)
  start;

  /// Jump to [index] in the current queue without reshuffling.
  Future<void> jumpTo(int index) async {
    final source = queue.jumpTo(index);
    if (source == null) return;
    await start(source, index, 'jump');
  }

  /// Adds [source] via [mutate]; starts playback when nothing is loaded.
  Future<void> _addAndMaybePlay(
    PlayableSource source,
    void Function(PlayableSource) mutate,
  ) async {
    mutate(source);
    if (!hasSource()) {
      publish(refreshGapless: false);
      await play(source, queue: List.of(queue.items));
    } else {
      publish();
    }
  }

  Future<void> playNext(PlayableSource source) =>
      _addAndMaybePlay(source, queue.insertNext);

  Future<void> addToQueue(PlayableSource source) =>
      _addAndMaybePlay(source, queue.add);

  void reorder(int oldIndex, int newIndex) {
    queue.reorder(oldIndex, newIndex);
    publish();
  }

  void remove(int index) {
    queue.remove(index);
    publish();
  }

  void clear() {
    queue.clearKeepingCurrent(currentSource());
    publish();
  }

  void toggleShuffle() {
    final source = currentSource();
    if (queue.shuffle) {
      queue.disableShuffle(source);
    } else {
      queue.enableShuffle(source);
    }
    publish();
  }

  void cycleRepeat() {
    queue.cycleRepeat();
    publish();
  }
}
