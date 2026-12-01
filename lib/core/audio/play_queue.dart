import 'dart:math';

import 'package:wave/core/audio/playback_state.dart';
import 'package:wave/domain/entities/playable_source.dart';

/// Pure queue / shuffle / repeat bookkeeping (no Flutter, no Riverpod).
///
/// [items] is the active (possibly shuffled) order; [original] remembers the
/// order to restore when shuffle is switched off.
class PlayQueue {
  PlayQueue({
    List<PlayableSource>? items,
    List<PlayableSource>? original,
    this.index = 0,
    this.shuffle = false,
    this.repeat = PlaybackRepeatMode.off,
    Random? random,
  }) : items = items ?? <PlayableSource>[],
       original = original ?? <PlayableSource>[],
       _random = random ?? Random();

  List<PlayableSource> items;
  List<PlayableSource> original;
  int index;
  bool shuffle;
  PlaybackRepeatMode repeat;

  final Random _random;

  bool get isEmpty => items.isEmpty;
  int get length => items.length;

  PlayableSource? get current =>
      index >= 0 && index < items.length ? items[index] : null;

  /// Replaces the queue for playing [source].
  ///
  /// [list] defaults to just [source]. The original order is only captured
  /// when a brand-new [list] arrives (or none was captured yet), and the list
  /// is shuffled with [source] first when shuffle is on.
  void load(PlayableSource source, {List<PlayableSource>? list}) {
    final q = list ?? [source];
    if (list != null || original.isEmpty) original = List.of(q);
    var next = q;
    if (shuffle && q.length > 1) {
      next = List.of(q)..shuffle(_random);
      final idx = next.indexWhere((s) => s.key == source.key);
      if (idx > 0) {
        next
          ..removeAt(idx)
          ..insert(0, source);
      }
    }
    items = next;
    final i = next.indexWhere((s) => s.key == source.key);
    index = i < 0 ? 0 : i;
  }

  /// Moves the cursor to [i]; returns the source there or null if invalid.
  PlayableSource? jumpTo(int i) {
    if (i < 0 || i >= items.length) return null;
    index = i;
    return items[i];
  }

  /// Shuffles everything after [current] (which moves to the front).
  void enableShuffle(PlayableSource? current) {
    original = List.of(items);
    final rest = [
      for (final s in items)
        if (current == null || s.key != current.key) s,
    ]..shuffle(_random);
    items = current == null ? rest : [current, ...rest];
    index = 0;
    shuffle = true;
  }

  /// Restores the original order, keeping [current] as the cursor.
  void disableShuffle(PlayableSource? current) {
    final q = original.isEmpty ? items : List.of(original);
    items = q;
    index = current == null || q.isEmpty
        ? 0
        : q.indexWhere((s) => s.key == current.key).clamp(0, q.length - 1);
    shuffle = false;
  }

  /// Index of the following item, or null when the queue is empty or (with
  /// [wrap] false) the cursor is on the last item.
  int? nextIndex({bool wrap = true}) {
    if (items.isEmpty) return null;
    final next = index + 1;
    if (next < items.length) return next;
    return wrap ? 0 : null;
  }

  /// Index of the preceding item, wrapping around; null when empty.
  int? previousIndex() {
    if (items.isEmpty) return null;
    return (index - 1 + items.length) % items.length;
  }

  /// Next index for gapless prefetching: never wraps unless repeat-all.
  int? gaplessNextIndex() {
    if (items.length < 2) return null;
    return nextIndex(wrap: repeat == PlaybackRepeatMode.all);
  }

  PlaybackRepeatMode cycleRepeat() {
    repeat = switch (repeat) {
      PlaybackRepeatMode.off => PlaybackRepeatMode.all,
      PlaybackRepeatMode.all => PlaybackRepeatMode.one,
      PlaybackRepeatMode.one => PlaybackRepeatMode.off,
    };
    return repeat;
  }

  /// Drag-reorder with Flutter `ReorderableListView` index semantics.
  void reorder(int oldIndex, int newIndex) {
    if (oldIndex < 0 || oldIndex >= items.length) return;
    if (newIndex > oldIndex) newIndex -= 1;
    final q = List<PlayableSource>.of(items);
    final item = q.removeAt(oldIndex);
    q.insert(newIndex.clamp(0, q.length), item);
    if (oldIndex == index) {
      index = newIndex;
    } else if (oldIndex < index && newIndex >= index) {
      index -= 1;
    } else if (oldIndex > index && newIndex <= index) {
      index += 1;
    }
    items = q;
  }

  /// Removes the item at [i], shifting the cursor when needed.
  void remove(int i) {
    if (i < 0 || i >= items.length) return;
    final removed = items[i];
    items = List.of(items)..removeAt(i);
    if (i < index) index -= 1;
    index = index.clamp(0, items.isEmpty ? 0 : items.length - 1);
    if (shuffle) {
      original = [
        for (final s in original)
          if (s.key != removed.key) s,
      ];
    }
  }

  /// Inserts [source] at [at] (clamped); adjusts the cursor if it is shifted.
  void insert(int at, PlayableSource source) {
    final pos = at.clamp(0, items.length);
    items = List.of(items)..insert(pos, source);
    if (pos <= index && items.length > 1) index += 1;
    if (shuffle) original = [...original, source];
  }

  /// Inserts [source] right after the current item.
  void insertNext(PlayableSource source) =>
      insert(items.isEmpty ? 0 : (index + 1).clamp(0, items.length), source);

  /// Appends [source] to the end.
  void add(PlayableSource source) => insert(items.length, source);

  /// Drops everything except [current] (or empties the queue if null).
  void clearKeepingCurrent(PlayableSource? current) {
    items = current == null ? <PlayableSource>[] : [current];
    original = List.of(items);
    index = 0;
  }
}
