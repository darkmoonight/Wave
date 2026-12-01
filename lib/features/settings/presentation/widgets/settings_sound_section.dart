import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/di/core_providers.dart';
import 'package:wave/core/navigation/app_routes.dart';
import 'package:wave/features/settings/presentation/widgets/settings_save_actions.dart';
import 'package:wave/features/settings/presentation/widgets/settings_section.dart';
import 'package:wave/features/settings/presentation/widgets/settings_switch_tile.dart';
import 'package:wave/features/settings/presentation/widgets/settings_tile.dart';

/// Equalizer and headset / audio-focus behaviour.
class SettingsSoundSection extends ConsumerWidget {
  const SettingsSoundSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(
      settingsProvider.select(
        (s) => (
          pauseOnHeadsetUnplug: s.pauseOnHeadsetUnplug,
          resumeOnHeadsetConnect: s.resumeOnHeadsetConnect,
          duckOnFocusLoss: s.duckOnFocusLoss,
        ),
      ),
    );
    final actions = SettingsSaveActions(ref);

    return SettingsSection(
      title: 'soundDevices',
      icon: IconsaxPlusBold.headphone,
      children: [
        SettingsTile(
          leading: const Icon(IconsaxPlusLinear.setting_4),
          title: 'equalizer',
          onTap: () => context.push(AppRoutes.equalizer),
        ),
        SettingsSwitchTile(
          leading: const Icon(IconsaxPlusLinear.headphone),
          title: 'pauseOnHeadsetUnplug',
          value: s.pauseOnHeadsetUnplug,
          onChanged: (v) =>
              actions.saveGuarded((s) => s.copyWith(pauseOnHeadsetUnplug: v)),
        ),
        SettingsSwitchTile(
          leading: const Icon(IconsaxPlusLinear.headphones),
          title: 'resumeOnHeadsetConnect',
          value: s.resumeOnHeadsetConnect,
          onChanged: (v) =>
              actions.saveGuarded((s) => s.copyWith(resumeOnHeadsetConnect: v)),
        ),
        SettingsSwitchTile(
          leading: const Icon(IconsaxPlusLinear.volume_low),
          title: 'duckOnFocusLoss',
          value: s.duckOnFocusLoss,
          onChanged: (v) =>
              actions.saveGuarded((s) => s.copyWith(duckOnFocusLoss: v)),
        ),
      ],
    );
  }
}
