import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wave/core/di/core_providers.dart';
import 'package:wave/core/utils/async_utils.dart';
import 'package:wave/domain/entities/app_settings.dart';
import 'package:wave/i18n/locale_utils.dart';

/// Shared save helpers for settings sections.
class SettingsSaveActions {
  SettingsSaveActions(this.ref);

  final WidgetRef ref;

  Future<void> save(AppSettings Function(AppSettings) mutate) =>
      ref.read(settingsProvider.notifier).update(mutate);

  /// Fire-and-forget [save] for sync UI callbacks; errors are surfaced.
  void saveGuarded(AppSettings Function(AppSettings) mutate) =>
      unawaitedGuarded(() => save(mutate), tag: 'Settings');

  Future<void> updateLanguage(String languageCode) async {
    final locale = appLocaleFromLanguageCode(languageCode);
    await applyAppLocale(locale);
    await save((s) => s.copyWith(language: languageCodeFromAppLocale(locale)));
  }
}
