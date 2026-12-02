import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/utils/async_utils.dart';
import 'package:wave/core/audio/playback_controller.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/core/utils/navigation_helper.dart';
import 'package:wave/core/utils/responsive_utils.dart';
import 'package:wave/core/widgets/modal_sheet_drag_handle.dart';
import 'package:wave/i18n/tr.dart';

/// Shows the playback speed picker.
Future<void> showPlaybackSpeedSheet(BuildContext context) =>
    NavigationHelper.showModalSheet<void>(
      context: context,
      child: const PlaybackSpeedSheet(),
    );

/// Formats [speed] as a label such as `1.5x`.
String formatSpeed(double speed) =>
    '${speed.toStringAsFixed(speed * 100 % 10 == 0 ? 1 : 2)}x';

/// Sheet for choosing the playback speed.
class PlaybackSpeedSheet extends ConsumerWidget {
  const PlaybackSpeedSheet({super.key});

  static const _presets = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final speed = ref.watch(playbackControllerProvider.select((s) => s.speed));
    final controller = ref.read(playbackControllerProvider.notifier);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppConstants.spacingL,
          0,
          AppConstants.spacingL,
          AppConstants.spacingL,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: ModalSheetDragHandle(
                isMobile: ResponsiveUtils.isMobile(context),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'playbackSpeed'.tr,
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                Text(
                  formatSpeed(speed),
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(color: Theme.of(context).colorScheme.primary),
                ),
              ],
            ),
            Slider(
              min: 0.5,
              max: 2.0,
              divisions: 30,
              value: speed.clamp(0.5, 2.0),
              label: formatSpeed(speed),
              onChanged: (v) => unawaitedGuarded(
                () =>
                    controller.setSpeed((v * 20).round() / 20, persist: false),
                tag: 'PlaybackSpeed',
              ),
              onChangeEnd: (v) => unawaitedGuarded(
                () => controller.setSpeed((v * 20).round() / 20),
                tag: 'PlaybackSpeed',
              ),
            ),
            Wrap(
              spacing: AppConstants.spacingS,
              children: [
                for (final p in _presets)
                  ChoiceChip(
                    label: Text(formatSpeed(p)),
                    selected: (speed - p).abs() < 0.01,
                    onSelected: (_) => unawaitedGuarded(
                      () => controller.setSpeed(p),
                      tag: 'PlaybackSpeed',
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
