import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/di/core_providers.dart';
import 'package:wave/core/settings/settings_persistence.dart';
import 'package:wave/i18n/tr.dart';

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

String themePreferenceLabel(String? themeKey) => (themeKey ?? 'system').tr;

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() =>
      _fromThemeKey(ref.watch(settingsProvider.select((s) => s.theme)));

  ThemeMode _fromThemeKey(String? themeKey) {
    switch (themeKey) {
      case 'system':
        return ThemeMode.system;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.light;
    }
  }

  Future<void> setTheme(String themeMode) async {
    await persistSettings(
      ref,
      (settings) => settings.copyWith(theme: themeMode),
    );
    state = _fromThemeKey(ref.read(settingsProvider).theme);
  }

  Future<void> saveOledTheme(bool isOled) async {
    await persistSettings(
      ref,
      (settings) => settings.copyWith(amoledTheme: isOled),
    );
  }

  Future<void> saveMaterialTheme(bool isMaterial) async {
    await persistSettings(
      ref,
      (settings) => settings.copyWith(materialColor: isMaterial),
    );
  }
}
