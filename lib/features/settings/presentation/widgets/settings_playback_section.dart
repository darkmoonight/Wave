import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/di/core_providers.dart';
import 'package:wave/features/settings/presentation/widgets/settings_pick.dart';
import 'package:wave/features/settings/presentation/widgets/settings_save_actions.dart';
import 'package:wave/features/settings/presentation/widgets/settings_section.dart';
import 'package:wave/features/settings/presentation/widgets/settings_switch_tile.dart';
import 'package:wave/features/settings/presentation/widgets/settings_tile.dart';
import 'package:wave/i18n/tr.dart';

/// Settings section for gapless, crossfade, speed, and silence skipping.
class SettingsPlaybackSection extends ConsumerWidget {
  const SettingsPlaybackSection({super.key});

  static const _crossfade = [0, 2, 4, 6, 8, 10, 12];
  static const _speeds = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0];

  static String _seconds(int v) =>
      v == 0 ? 'off'.tr : '$v ${'secondsShort'.tr}';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(
      settingsProvider.select(
        (s) => (
          gapless: s.gapless,
          crossfadeSeconds: s.crossfadeSeconds,
          playbackSpeed: s.playbackSpeed,
          skipSilence: s.skipSilence,
        ),
      ),
    );
    final actions = SettingsSaveActions(ref);

    return SettingsSection(
      title: 'playback',
      icon: IconsaxPlusBold.play_circle,
      children: [
        SettingsSwitchTile(
          leading: const Icon(IconsaxPlusLinear.music_filter),
          title: 'gapless',
          value: s.gapless,
          onChanged: (v) => actions.saveGuarded((s) => s.copyWith(gapless: v)),
        ),
        SettingsTile(
          leading: const Icon(IconsaxPlusLinear.sound),
          title: 'crossfade',
          value: _seconds(s.crossfadeSeconds),
          onTap: () => pickSetting<int>(
            context,
            ref,
            title: 'crossfade'.tr,
            icon: IconsaxPlusLinear.sound,
            items: _crossfade,
            current: s.crossfadeSeconds,
            label: _seconds,
            apply: (s, v) => s.copyWith(crossfadeSeconds: v),
          ),
        ),
        SettingsTile(
          leading: const Icon(IconsaxPlusLinear.speedometer),
          title: 'playbackSpeed',
          value: '${s.playbackSpeed}x',
          onTap: () => pickSetting<double>(
            context,
            ref,
            title: 'playbackSpeed'.tr,
            icon: IconsaxPlusLinear.speedometer,
            items: _speeds,
            current: _speeds.contains(s.playbackSpeed) ? s.playbackSpeed : 1.0,
            label: (v) => '${v}x',
            apply: (s, v) => s.copyWith(playbackSpeed: v),
            // PlaybackController listens to settings and applies speed live.
          ),
        ),
        SettingsSwitchTile(
          leading: const Icon(IconsaxPlusLinear.volume_slash),
          title: 'skipSilence',
          value: s.skipSilence,
          // PlaybackController listens to settings and applies this live.
          onChanged: (v) =>
              actions.saveGuarded((s) => s.copyWith(skipSilence: v)),
        ),
      ],
    );
  }
}
