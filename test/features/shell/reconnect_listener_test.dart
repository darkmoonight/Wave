import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wave/core/di/core_providers.dart';
import 'package:wave/core/network/connectivity_service.dart';
import 'package:wave/domain/repositories/music_catalog_repository.dart';
import 'package:wave/features/radio/application/radio_notifiers.dart';
import 'package:wave/features/shell/application/reconnect_listener.dart';
import 'package:wave/i18n/strings.g.dart';

import '../../helpers/fakes.dart';
import '../../helpers/provider_container.dart';

class MockCatalog extends Mock implements MusicCatalogRepository {}

void main() {
  setUp(() => LocaleSettings.setLocaleSync(AppLocale.enUs));

  MockCatalog catalog() {
    final c = MockCatalog();
    when(() => c.providers).thenReturn(const []);
    return c;
  }

  test('invalidateNetworkProviders refetches live radio providers', () async {
    final radio = FakeRadioRepository();
    final trigger = Provider<void Function()>(
      (ref) =>
          () => invalidateNetworkProviders(ref),
    );
    final container = createContainer(
      radio: radio,
      overrides: [musicCatalogRepositoryProvider.overrideWithValue(catalog())],
    );
    final sub = container.listen(radioTopProvider, (_, _) {});
    addTearDown(sub.close);
    await container.read(radioTopProvider.future);
    expect(radio.topCalls, 1);

    container.read(trigger)();
    await container.read(radioTopProvider.future);

    expect(radio.topCalls, 2);
  });

  group('reconnectListenerProvider', () {
    late StreamController<bool> online;
    late FakeRadioRepository radio;
    late ProviderContainer container;

    setUp(() async {
      online = StreamController<bool>();
      radio = FakeRadioRepository();
      container = createContainer(
        radio: radio,
        overrides: [
          isOnlineProvider.overrideWith((ref) => online.stream),
          musicCatalogRepositoryProvider.overrideWithValue(catalog()),
        ],
      );
      addTearDown(online.close);
      container.listen(radioTopProvider, (_, _) {});
      container.listen(reconnectListenerProvider, (_, _) {});
      await container.read(radioTopProvider.future);
    });

    Future<void> emit(bool v) async {
      online.add(v);
      await pumpEventQueue();
    }

    test('going back online invalidates network providers', () async {
      await emit(true); // first value: no previous, ignored
      expect(radio.topCalls, 1);
      await emit(false);
      expect(radio.topCalls, 1, reason: 'going offline does not refetch');
      await emit(true);
      expect(radio.topCalls, 2);
    });

    test('repeated identical states do not refetch', () async {
      await emit(true);
      await emit(true);
      expect(radio.topCalls, 1);
    });
  });
}
