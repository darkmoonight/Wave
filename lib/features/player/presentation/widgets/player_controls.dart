import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/utils/async_utils.dart';
import 'package:wave/core/audio/playback_controller.dart';
import 'package:wave/core/audio/playback_engine.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/i18n/tr.dart';

/// Shuffle / previous / morphing play / next / repeat row.
class PlayerControls extends ConsumerWidget {
  const PlayerControls({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shuffle = ref.watch(
      playbackControllerProvider.select((s) => s.shuffle),
    );
    final repeat = ref.watch(
      playbackControllerProvider.select((s) => s.repeat),
    );
    final isLive = ref.watch(
      playbackControllerProvider.select((s) => s.isLive),
    );
    final controller = ref.read(playbackControllerProvider.notifier);
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        IconButton(
          tooltip: 'shuffle'.tr,
          onPressed: controller.toggleShuffle,
          color: shuffle ? colorScheme.primary : colorScheme.onSurfaceVariant,
          icon: Icon(
            shuffle ? IconsaxPlusBold.shuffle : IconsaxPlusLinear.shuffle,
          ),
        ),
        IconButton(
          tooltip: 'previous'.tr,
          iconSize: AppConstants.playerControlIcon,
          onPressed: () =>
              unawaitedGuarded(controller.skipPrevious, tag: 'PlayerControls'),
          icon: const Icon(IconsaxPlusBold.previous),
        ),
        const MorphingPlayButton(),
        IconButton(
          tooltip: 'next'.tr,
          iconSize: AppConstants.playerControlIcon,
          onPressed: () =>
              unawaitedGuarded(controller.skipNext, tag: 'PlayerControls'),
          icon: const Icon(IconsaxPlusBold.next),
        ),
        IconButton(
          tooltip: 'repeat'.tr,
          onPressed: isLive ? null : controller.cycleRepeat,
          color: repeat == PlaybackRepeatMode.off
              ? colorScheme.onSurfaceVariant
              : colorScheme.primary,
          icon: Icon(
            repeat == PlaybackRepeatMode.one
                ? IconsaxPlusLinear.repeate_one
                : IconsaxPlusLinear.repeate_music,
          ),
        ),
      ],
    );
  }
}

/// Play/pause button whose shape morphs between squircle and circle.
class MorphingPlayButton extends ConsumerWidget {
  const MorphingPlayButton({super.key, this.size = 80});

  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(
      playbackControllerProvider.select((s) => s.engine.status),
    );
    final colorScheme = Theme.of(context).colorScheme;
    final playing = status == EngineStatus.playing;
    final busy =
        status == EngineStatus.loading || status == EngineStatus.buffering;

    return AnimatedContainer(
      duration: AppConstants.animationDuration,
      curve: Curves.easeOutBack,
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: colorScheme.primary,
        borderRadius: BorderRadius.circular(playing ? size * 0.3 : size / 2),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (busy)
            SizedBox(
              width: size - 12,
              height: size - 12,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                color: colorScheme.onPrimary.withValues(alpha: 0.6),
              ),
            ),
          IconButton(
            tooltip: playing ? 'pause'.tr : 'play'.tr,
            iconSize: size * 0.45,
            color: colorScheme.onPrimary,
            onPressed: () => unawaitedGuarded(
              ref.read(playbackControllerProvider.notifier).playPause,
              tag: 'PlayerControls',
            ),
            icon: AnimatedSwitcher(
              duration: AppConstants.shortAnimation,
              child: Icon(
                playing ? IconsaxPlusBold.pause : IconsaxPlusBold.play,
                key: ValueKey(playing),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
