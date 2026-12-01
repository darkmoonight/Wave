import 'package:flutter_test/flutter_test.dart';
import 'package:wave/core/settings/settings_notifier.dart';
import 'package:wave/domain/entities/app_settings.dart';

import '../../helpers/fakes.dart';
import '../../helpers/provider_container.dart';

void main() {
  test('starts from the initial settings override', () {
    final container = createContainer(
      settings: const AppSettings(theme: 'dark', gridColumns: 4),
    );
    final s = container.read(settingsNotifierProvider);
    expect(s.theme, 'dark');
    expect(s.gridColumns, 4);
  });

  test('update saves through the repository and updates state', () async {
    final repo = FakeSettingsRepository();
    final container = createContainer(settingsRepository: repo);

    await container
        .read(settingsNotifierProvider.notifier)
        .update((s) => s.copyWith(theme: 'light', crossfadeSeconds: 5));

    expect(repo.saves, hasLength(1));
    expect(repo.saves.single.theme, 'light');
    expect(repo.stored.crossfadeSeconds, 5);
    final state = container.read(settingsNotifierProvider);
    expect(state, repo.saves.single);
  });

  test('consecutive updates build on the latest state', () async {
    final repo = FakeSettingsRepository();
    final container = createContainer(settingsRepository: repo);
    final notifier = container.read(settingsNotifierProvider.notifier);

    await notifier.update((s) => s.copyWith(gapless: true));
    await notifier.update((s) => s.copyWith(minBitrate: 128));

    final state = container.read(settingsNotifierProvider);
    expect(state.gapless, isTrue);
    expect(state.minBitrate, 128);
    expect(repo.saves, hasLength(2));
  });

  test('state is not changed when saving fails', () async {
    final container = createContainer(settingsRepository: _FailingRepo());
    final notifier = container.read(settingsNotifierProvider.notifier);

    await expectLater(
      notifier.update((s) => s.copyWith(theme: 'dark')),
      throwsStateError,
    );
    expect(container.read(settingsNotifierProvider).theme, 'system');
  });
}

class _FailingRepo extends FakeSettingsRepository {
  @override
  Future<void> save(AppSettings settings) async => throw StateError('disk');
}
