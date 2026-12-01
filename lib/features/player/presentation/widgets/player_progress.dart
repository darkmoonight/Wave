import 'package:wave/core/utils/async_utils.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/audio/playback_controller.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/core/widgets/wavy_progress_bar.dart';
import 'package:wave/domain/entities/playable_source.dart';
import 'package:wave/features/player/application/player_notifiers.dart';
import 'package:wave/i18n/tr.dart';

/// Wavy seek bar with time labels, or a Radio/FM/LIVE badge for live sources.
class PlayerProgress extends ConsumerStatefulWidget {
  const PlayerProgress({super.key});

  @override
  ConsumerState<PlayerProgress> createState() => _PlayerProgressState();
}

class _PlayerProgressState extends ConsumerState<PlayerProgress> {
  double? _drag;

  @override
  Widget build(BuildContext context) {
    final isLive = ref.watch(
      playbackControllerProvider.select((s) => s.isLive),
    );
    if (isLive) {
      final source = ref.watch(
        playbackControllerProvider.select((s) => s.source),
      );
      return _LiveBadge(source: source);
    }

    final playing = ref.watch(isPlayingProvider);
    final progress =
        ref.watch(playbackPositionProvider).value ?? PlaybackPosition.zero;
    final colorScheme = Theme.of(context).colorScheme;
    final duration = progress.duration ?? Duration.zero;
    final total = duration.inMilliseconds;
    final shown = _drag ?? progress.fraction;
    final shownPosition = Duration(milliseconds: (shown * total).round());
    final labelStyle = Theme.of(context).textTheme.labelMedium
        ?.copyWith(color: colorScheme.onSurfaceVariant);

    return Column(
      children: [
        WavyProgressBar(
          value: shown,
          isPlaying: playing,
          onChanged: (v) => setState(() => _drag = v),
          onChangeEnd: (v) {
            setState(() => _drag = null);
            unawaitedGuarded(
              () => ref
                  .read(playbackControllerProvider.notifier)
                  .seek(Duration(milliseconds: (v * total).round())),
              tag: 'PlayerProgress',
            );
          },
        ),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.spacingS,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(formatDuration(shownPosition), style: labelStyle),
              Text(formatDuration(duration), style: labelStyle),
            ],
          ),
        ),
      ],
    );
  }
}

class _LiveBadge extends StatelessWidget {
  const _LiveBadge({this.source});

  final PlayableSource? source;

  String get _label => switch (source) {
    InternetRadioSource() => 'radio'.tr,
    FmSource() => 'fm'.tr,
    _ => 'live'.tr,
  };

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: AppConstants.liveBadgeHeight,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.spacingL,
            vertical: AppConstants.spacingS,
          ),
          decoration: BoxDecoration(
            color: colorScheme.errorContainer,
            borderRadius: BorderRadius.circular(
              AppConstants.borderRadiusXLarge,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                IconsaxPlusBold.record,
                size: AppConstants.iconSizeXS,
                color: colorScheme.error,
              ),
              const SizedBox(width: AppConstants.spacingS),
              Text(
                _label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: colorScheme.onErrorContainer,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
