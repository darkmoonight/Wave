import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wave/core/di/core_providers.dart';
import 'package:wave/domain/entities/app_settings.dart';

/// Persists and exposes [AppSettings]; saves through [SettingsRepository].
class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.watch(initialSettingsProvider);

  Future<void> update(AppSettings Function(AppSettings) mutate) async {
    final next = mutate(state);
    await ref.read(settingsRepositoryProvider).save(next);
    state = next;
  }
}

/// Provider for [SettingsNotifier]; usually read via `settingsProvider`.
final settingsNotifierProvider =
    NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);
