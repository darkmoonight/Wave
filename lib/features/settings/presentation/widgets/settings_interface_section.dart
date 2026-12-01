import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/di/core_providers.dart';
import 'package:wave/features/settings/presentation/widgets/selection_dialog.dart';
import 'package:wave/features/settings/presentation/widgets/settings_pick.dart';
import 'package:wave/features/settings/presentation/widgets/settings_save_actions.dart';
import 'package:wave/features/settings/presentation/widgets/settings_section.dart';
import 'package:wave/features/settings/presentation/widgets/settings_switch_tile.dart';
import 'package:wave/features/settings/presentation/widgets/settings_tile.dart';
import 'package:wave/i18n/locale_utils.dart';
import 'package:wave/i18n/tr.dart';

/// Language, startup tab and layout / player look-and-feel preferences.
class SettingsInterfaceSection extends ConsumerWidget {
  const SettingsInterfaceSection({super.key});

  static const _tabs = ['library', 'radio', 'online', 'settingsFull'];

  static String _localeLabel(AppLocale l) => switch (l) {
    AppLocale.enUs => 'English',
    AppLocale.ruRu => 'Русский',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(
      settingsProvider.select(
        (s) => (
          language: s.language,
          defaultTab: s.defaultTab,
          gridColumns: s.gridColumns,
          playerArtworkColors: s.playerArtworkColors,
          playerBlurBackground: s.playerBlurBackground,
        ),
      ),
    );
    final actions = SettingsSaveActions(ref);
    final locale = appLocaleFromLanguageCode(s.language);

    return SettingsSection(
      title: 'interface',
      icon: IconsaxPlusBold.mobile,
      children: [
        SettingsTile(
          leading: const Icon(IconsaxPlusLinear.language_square),
          title: 'language',
          value: _localeLabel(locale),
          onTap: () => showSelectionDialog<AppLocale>(
            context: context,
            title: 'language'.tr,
            icon: IconsaxPlusLinear.language_square,
            items: AppLocale.values,
            currentValue: locale,
            itemBuilder: _localeLabel,
            onSelected: (l) =>
                actions.updateLanguage(languageCodeFromAppLocale(l)),
          ),
        ),
        SettingsTile(
          leading: const Icon(IconsaxPlusLinear.monitor_mobbile),
          title: 'defaultTab',
          value: _tabs[s.defaultTab.clamp(0, _tabs.length - 1)].tr,
          onTap: () => pickSetting<int>(
            context,
            ref,
            title: 'defaultTab'.tr,
            icon: IconsaxPlusLinear.monitor_mobbile,
            items: const [0, 1, 2, 3],
            current: s.defaultTab,
            label: (v) => _tabs[v].tr,
            apply: (s, v) => s.copyWith(defaultTab: v),
          ),
        ),
        SettingsTile(
          leading: const Icon(IconsaxPlusLinear.element_3),
          title: 'gridColumns',
          value: '${s.gridColumns}',
          onTap: () => pickSetting<int>(
            context,
            ref,
            title: 'gridColumns'.tr,
            icon: IconsaxPlusLinear.element_3,
            items: const [2, 3, 4],
            current: s.gridColumns,
            label: (v) => '$v',
            apply: (s, v) => s.copyWith(gridColumns: v),
          ),
        ),
        SettingsSwitchTile(
          leading: const Icon(IconsaxPlusLinear.gallery),
          title: 'playerArtworkColors',
          value: s.playerArtworkColors,
          onChanged: (v) =>
              actions.saveGuarded((s) => s.copyWith(playerArtworkColors: v)),
        ),
        SettingsSwitchTile(
          leading: const Icon(IconsaxPlusLinear.blur),
          title: 'playerBlurBackground',
          value: s.playerBlurBackground,
          onChanged: (v) =>
              actions.saveGuarded((s) => s.copyWith(playerBlurBackground: v)),
        ),
      ],
    );
  }
}
