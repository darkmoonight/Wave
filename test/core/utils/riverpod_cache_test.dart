import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wave/core/utils/riverpod_cache.dart';

void main() {
  test('cacheFor keeps an auto-dispose provider alive briefly', () async {
    var builds = 0;
    var disposes = 0;
    final provider = Provider.autoDispose<int>((ref) {
      ref.cacheFor(const Duration(milliseconds: 120));
      ref.onDispose(() => disposes++);
      return ++builds;
    });
    final container = ProviderContainer();
    addTearDown(container.dispose);

    // Listen then immediately drop the only listener.
    container.listen(provider, (_, _) {}).close();
    await pumpEventQueue();
    expect(disposes, 0, reason: 'kept alive by cacheFor');
    expect(container.read(provider), 1, reason: 'cached value reused');
    expect(builds, 1);

    await Future<void>.delayed(const Duration(milliseconds: 250));
    await pumpEventQueue();
    expect(disposes, 1, reason: 'released after the duration');

    expect(container.read(provider), 2);
    expect(builds, 2);
  });

  test('disposing the container cancels the timer', () async {
    final provider = Provider.autoDispose<int>((ref) {
      ref.cacheFor(const Duration(seconds: 30));
      return 1;
    });
    final container = ProviderContainer();
    container.read(provider);
    container.dispose(); // would leave a pending timer if not cancelled
  });
}
