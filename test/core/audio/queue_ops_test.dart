import 'package:flutter_test/flutter_test.dart';
import 'package:wave/core/audio/play_queue.dart';
import 'package:wave/core/audio/queue_ops.dart';
import 'package:wave/domain/entities/playable_source.dart';
import 'package:wave/domain/entities/track.dart';

PlayableSource src(int i) =>
    LocalTrackSource(Track(id: '$i', title: 'Track $i'));

class Harness {
  Harness({this.loaded = false}) {
    ops = QueueOps(
      queue: queue,
      currentSource: () => current,
      hasSource: () => loaded,
      publish: ({bool refreshGapless = true}) => publishes.add(refreshGapless),
      play: (source, {queue}) async {
        played.add(source);
        loaded = true;
        current = source;
      },
      start: (source, index, label) async {
        started.add((source.key, index, label));
        current = source;
      },
    );
  }

  final queue = PlayQueue();
  late final QueueOps ops;
  bool loaded;
  PlayableSource? current;
  final publishes = <bool>[];
  final played = <PlayableSource>[];
  final started = <(String, int, String)>[];
}

void main() {
  test('addToQueue starts playback when nothing is loaded', () async {
    final h = Harness();
    await h.ops.addToQueue(src(1));
    expect(h.played.map((s) => s.key), ['local:1']);
    expect(h.publishes, [false]);
  });

  test('addToQueue only publishes when something is playing', () async {
    final h = Harness(loaded: true)..queue.load(src(0));
    await h.ops.addToQueue(src(1));
    expect(h.played, isEmpty);
    expect(h.queue.items.map((s) => s.key), ['local:0', 'local:1']);
    expect(h.publishes, [true]);
  });

  test('playNext inserts after the current item', () async {
    final h = Harness(loaded: true)..queue.load(src(0), list: [src(0), src(1)]);
    await h.ops.playNext(src(9));
    expect(h.queue.items.map((s) => s.key), ['local:0', 'local:9', 'local:1']);
  });

  test('jumpTo starts the item at the index', () async {
    final h = Harness(loaded: true)
      ..queue.load(src(0), list: [src(0), src(1), src(2)]);
    await h.ops.jumpTo(2);
    expect(h.started, [('local:2', 2, 'jump')]);
  });

  test('jumpTo out of range is a no-op', () async {
    final h = Harness(loaded: true)..queue.load(src(0));
    await h.ops.jumpTo(5);
    expect(h.started, isEmpty);
  });

  test('remove / reorder / cycleRepeat publish', () {
    final h = Harness(loaded: true)
      ..queue.load(src(0), list: [src(0), src(1), src(2)]);
    h.ops
      ..remove(2)
      ..reorder(0, 1)
      ..cycleRepeat();
    expect(h.publishes.length, 3);
    expect(h.queue.length, 2);
  });
}
