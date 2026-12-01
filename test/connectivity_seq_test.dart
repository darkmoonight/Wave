import 'package:flutter_test/flutter_test.dart';

/// Pure sequencing helper mirroring [isOnlineProvider]'s probe race logic.
Future<T?> latestWins<T>({
  required int seq,
  required int Function() currentSeq,
  required Future<T> Function() compute,
}) async {
  final mySeq = seq;
  final value = await compute();
  if (mySeq != currentSeq()) return null;
  return value;
}

void main() {
  test('stale probe results are discarded', () async {
    var seq = 0;
    final slow = latestWins<bool>(
      seq: ++seq,
      currentSeq: () => seq,
      compute: () async {
        await Future<void>.delayed(const Duration(milliseconds: 30));
        return false;
      },
    );
    final fast = latestWins<bool>(
      seq: ++seq,
      currentSeq: () => seq,
      compute: () async => true,
    );
    final results = await Future.wait([slow, fast]);
    expect(results[0], isNull); // stale
    expect(results[1], isTrue);
  });
}
