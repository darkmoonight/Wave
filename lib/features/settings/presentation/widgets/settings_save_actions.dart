import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wave/app/di/provider_refs.dart';
import 'package:wave/domain/entities/app_settings.dart';
import 'package:wave/i18n/locale_utils.dart';

/// Shared save helpers for settings sections.
class SettingsSaveActions {
  SettingsSaveActions(this.ref);

  final WidgetRef ref;

  Future<void> save(AppSettings Function(AppSettings) mutate) =>
      ref.read(settingsProvider.notifier).update(mutate);

  Future<void> updateLanguage(String languageCode) async {
    final locale = appLocaleFromLanguageCode(languageCode);
    await applyAppLocale(locale);
    await save((s) => s.copyWith(language: languageCodeFromAppLocale(locale)));
  }
}
