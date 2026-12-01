import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wave/core/network/connectivity_service.dart';

class MockConnectivity extends Mock implements Connectivity {}

class Harness {
  Harness({required List<ConnectivityResult> initial, required this.probe}) {
    when(() => connectivity.checkConnectivity())
        .thenAnswer((_) async => initial);
    when(() => connectivity.onConnectivityChanged)
        .thenAnswer((_) => changes.stream);

    container = ProviderContainer(
      overrides: [
        connectivityProvider.overrideWithValue(connectivity),
        internetProbeProvider.overrideWithValue(probe),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await changes.close();
    });
    container.listen(isOnlineProvider, (_, next) {
      final v = next.asData?.value;
      if (v != null) values.add(v);
    });
  }

  final connectivity = MockConnectivity();
  final changes = StreamController<List<ConnectivityResult>>.broadcast();
  final InternetProbe probe;
  late final ProviderContainer container;
  final values = <bool>[];
}

void main() {
  test('none on every interface is offline and skips the probe', () async {
    var probes = 0;
    final h = Harness(
      initial: [ConnectivityResult.none],
      probe: () async {
        probes++;
        return true;
      },
    );
    await pumpEventQueue();
    expect(h.values, [false]);
    expect(probes, 0);
  });

  test('wifi with a successful probe is online', () async {
    final h = Harness(
      initial: [ConnectivityResult.wifi],
      probe: () async => true,
    );
    await pumpEventQueue();
    expect(h.values, [true]);
  });

  test('wifi with a failing probe is offline (captive / dead link)', () async {
    final h = Harness(
      initial: [ConnectivityResult.wifi],
      probe: () async => false,
    );
    await pumpEventQueue();
    expect(h.values, [false]);
  });

  test('losing the interface flips online to offline', () async {
    final h = Harness(
      initial: [ConnectivityResult.mobile],
      probe: () async => true,
    );
    await pumpEventQueue();
    h.changes.add([ConnectivityResult.none]);
    await pumpEventQueue();
    expect(h.values, [true, false]);
  });

  test('only distinct values are emitted', () async {
    final h = Harness(
      initial: [ConnectivityResult.wifi],
      probe: () async => true,
    );
    await pumpEventQueue();
    h.changes
      ..add([ConnectivityResult.mobile])
      ..add([ConnectivityResult.wifi]);
    await pumpEventQueue();
    expect(h.values, [true]);
  });

  test('a stale slow probe result is discarded', () async {
    final slow = Completer<bool>();
    final h = Harness(
      initial: [ConnectivityResult.wifi],
      probe: () => slow.future,
    );
    await pumpEventQueue();
    expect(h.values, isEmpty); // probe still pending

    // Newer event wins: interface disappears while the probe is in flight.
    h.changes.add([ConnectivityResult.none]);
    await pumpEventQueue();
    expect(h.values, [false]);

    slow.complete(true); // stale result must not flip us back online
    await pumpEventQueue();
    expect(h.values, [false]);
  });

  test('probe errors leave the last known value', () async {
    var fail = false;
    final h = Harness(
      initial: [ConnectivityResult.wifi],
      probe: () async {
        if (fail) throw StateError('boom');
        return true;
      },
    );
    await pumpEventQueue();
    fail = true;
    h.changes.add([ConnectivityResult.mobile]);
    await pumpEventQueue();
    expect(h.values, [true]);
  });
}
