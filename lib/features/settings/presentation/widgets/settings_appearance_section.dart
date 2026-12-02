import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/utils/async_utils.dart';
import 'package:wave/core/di/core_providers.dart';
import 'package:wave/core/theme/theme_mode_notifier.dart';
import 'package:wave/core/theme/app_font.dart';
import 'package:wave/core/theme/color_palette.dart';
import 'package:wave/features/settings/presentation/widgets/selection_dialog.dart';
import 'package:wave/features/settings/presentation/widgets/settings_pick.dart';
import 'package:wave/features/settings/presentation/widgets/settings_section.dart';
import 'package:wave/features/settings/presentation/widgets/settings_switch_tile.dart';
import 'package:wave/features/settings/presentation/widgets/settings_tile.dart';
import 'package:wave/i18n/tr.dart';

/// Settings section for theme, colors, and font.
class SettingsAppearanceSection extends ConsumerWidget {
  const SettingsAppearanceSection({super.key});

  static const _themes = ['system', 'light', 'dark'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(
      settingsProvider.select(
        (s) => (
          theme: s.theme,
          amoledTheme: s.amoledTheme,
          materialColor: s.materialColor,
          colorPalette: s.colorPalette,
          appFont: s.appFont,
        ),
      ),
    );

    return SettingsSection(
      title: 'appearance',
      icon: IconsaxPlusBold.brush_1,
      children: [
        SettingsTile(
          leading: const Icon(IconsaxPlusLinear.moon),
          title: 'theme',
          value: themePreferenceLabel(s.theme),
          onTap: () => showSelectionDialog<String>(
            context: context,
            title: 'theme'.tr,
            icon: IconsaxPlusLinear.moon,
            items: _themes,
            currentValue: s.theme,
            itemBuilder: (v) => v.tr,
            onSelected: ref.read(themeModeProvider.notifier).setTheme,
          ),
        ),
        SettingsSwitchTile(
          leading: const Icon(IconsaxPlusLinear.mobile),
          title: 'amoledTheme',
          value: s.amoledTheme,
          onChanged: (v) => unawaitedGuarded(
            () => ref.read(themeModeProvider.notifier).saveOledTheme(v),
            tag: 'Settings',
          ),
        ),
        SettingsSwitchTile(
          leading: const Icon(IconsaxPlusLinear.colorfilter),
          title: 'materialColor',
          value: s.materialColor,
          onChanged: (v) => unawaitedGuarded(
            () => ref.read(themeModeProvider.notifier).saveMaterialTheme(v),
            tag: 'Settings',
          ),
        ),
        if (!s.materialColor)
          SettingsTile(
            leading: AppColorPalette.previewLeading(s.colorPalette),
            title: 'colorPalette',
            value: AppColorPalette.label(s.colorPalette),
            onTap: () => pickSetting<String>(
              context,
              ref,
              title: 'colorPalette'.tr,
              icon: IconsaxPlusLinear.color_swatch,
              items: AppColorPalette.choices,
              current: AppColorPalette.resolve(s.colorPalette),
              label: AppColorPalette.label,
              leading: AppColorPalette.previewLeading,
              apply: (s, v) => s.copyWith(colorPalette: v),
            ),
          ),
        SettingsTile(
          leading: const Icon(IconsaxPlusLinear.text),
          title: 'appFont',
          value: AppFont.label(s.appFont),
          onTap: () => pickSetting<String>(
            context,
            ref,
            title: 'appFont'.tr,
            icon: IconsaxPlusLinear.text,
            items: AppFont.choices,
            current: AppFont.resolve(s.appFont),
            label: AppFont.label,
            apply: (s, v) => s.copyWith(appFont: v),
          ),
        ),
      ],
    );
  }
}
