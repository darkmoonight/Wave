import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:wave/core/audio/play_queue.dart';
import 'package:wave/core/audio/playback_state.dart';
import 'package:wave/domain/entities/playable_source.dart';
import 'package:wave/domain/entities/track.dart';

PlayableSource src(int i) =>
    LocalTrackSource(Track(id: '$i', title: 'Track $i'));

List<PlayableSource> sources(int n) => [for (var i = 0; i < n; i++) src(i)];

List<String> keys(List<PlayableSource> l) => [for (final s in l) s.key];

void main() {
  group('load', () {
    test('defaults to a single-item queue', () {
      final q = PlayQueue()..load(src(1));
      expect(q.length, 1);
      expect(q.current!.key, src(1).key);
      expect(q.original.length, 1);
    });

    test('positions the cursor on the requested source', () {
      final list = sources(5);
      final q = PlayQueue()..load(list[3], list: list);
      expect(q.index, 3);
      expect(q.current!.key, list[3].key);
    });

    test('shuffle on puts the selected source first and keeps all items', () {
      final list = sources(10);
      final q = PlayQueue(shuffle: true, random: Random(42))
        ..load(list[4], list: list);
      expect(q.index, 0);
      expect(q.current!.key, list[4].key);
      expect(keys(q.items)..sort(), keys(list)..sort());
      expect(keys(q.original), keys(list));
    });
  });

  group('shuffle toggling', () {
    test('enableShuffle keeps current first and preserves membership', () {
      final list = sources(8);
      final q = PlayQueue(random: Random(1))..load(list[2], list: list);
      q.enableShuffle(q.current);
      expect(q.shuffle, isTrue);
      expect(q.index, 0);
      expect(q.items.first.key, list[2].key);
      expect(keys(q.items)..sort(), keys(list)..sort());
    });

    test('disableShuffle restores original order and cursor', () {
      final list = sources(8);
      final q = PlayQueue(random: Random(7))..load(list[5], list: list);
      q.enableShuffle(q.current);
      final current = q.current;
      q.disableShuffle(current);
      expect(q.shuffle, isFalse);
      expect(keys(q.items), keys(list));
      expect(q.index, 5);
    });
  });

  group('skip', () {
    test('nextIndex advances and wraps by default', () {
      final q = PlayQueue(items: sources(3), index: 1);
      expect(q.nextIndex(), 2);
      q.index = 2;
      expect(q.nextIndex(), 0);
      expect(q.nextIndex(wrap: false), isNull);
    });

    test('previousIndex wraps around', () {
      final q = PlayQueue(items: sources(3));
      expect(q.previousIndex(), 2);
      q.index = 2;
      expect(q.previousIndex(), 1);
    });

    test('empty queue yields null indexes', () {
      final q = PlayQueue();
      expect(q.nextIndex(), isNull);
      expect(q.previousIndex(), isNull);
      expect(q.gaplessNextIndex(), isNull);
      expect(q.current, isNull);
    });

    test('jumpTo validates bounds', () {
      final list = sources(3);
      final q = PlayQueue(items: list);
      expect(q.jumpTo(2)!.key, list[2].key);
      expect(q.index, 2);
      expect(q.jumpTo(-1), isNull);
      expect(q.jumpTo(3), isNull);
      expect(q.index, 2);
    });
  });

  group('repeat', () {
    test('cycleRepeat goes off -> all -> one -> off', () {
      final q = PlayQueue();
      expect(q.cycleRepeat(), PlaybackRepeatMode.all);
      expect(q.cycleRepeat(), PlaybackRepeatMode.one);
      expect(q.cycleRepeat(), PlaybackRepeatMode.off);
    });

    test('gaplessNextIndex only wraps with repeat all', () {
      final q = PlayQueue(items: sources(3), index: 2);
      expect(q.gaplessNextIndex(), isNull);
      q.repeat = PlaybackRepeatMode.all;
      expect(q.gaplessNextIndex(), 0);
    });

    test('gaplessNextIndex is null for single-item queues', () {
      final q = PlayQueue(items: sources(1), repeat: PlaybackRepeatMode.all);
      expect(q.gaplessNextIndex(), isNull);
    });
  });

  group('editing', () {
    test('remove before cursor shifts the cursor', () {
      final list = sources(4);
      final q = PlayQueue(items: list, index: 2)..remove(0);
      expect(q.current!.key, list[2].key);
      expect(q.length, 3);
    });

    test('insertNext places item after current', () {
      final list = sources(3);
      final q = PlayQueue(items: list, index: 1)..insertNext(src(99));
      expect(q.items[2].key, src(99).key);
      expect(q.current!.key, list[1].key);
    });

    test('insert before cursor keeps the same current item', () {
      final list = sources(3);
      final q = PlayQueue(items: list, index: 1)..insert(0, src(99));
      expect(q.current!.key, list[1].key);
    });

    test('reorder keeps current item when moving it', () {
      final list = sources(4);
      final q = PlayQueue(items: list, index: 0)..reorder(0, 3);
      expect(q.current!.key, list[0].key);
      expect(q.index, 2);
    });

    test('reorder across cursor adjusts index', () {
      final list = sources(4);
      final q = PlayQueue(items: list, index: 1)..reorder(3, 0);
      expect(q.current!.key, list[1].key);
      expect(q.index, 2);
    });

    test('clearKeepingCurrent keeps only current', () {
      final list = sources(4);
      final q = PlayQueue(items: list, index: 2)..clearKeepingCurrent(list[2]);
      expect(keys(q.items), [list[2].key]);
      expect(q.index, 0);
      q.clearKeepingCurrent(null);
      expect(q.isEmpty, isTrue);
    });
  });
}
