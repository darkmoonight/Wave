import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/utils/async_utils.dart';
import 'package:wave/core/audio/playback_controller.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/core/navigation/app_routes.dart';
import 'package:wave/core/widgets/artwork_image.dart';
import 'package:wave/core/widgets/wavy_progress_bar.dart';
import 'package:wave/domain/entities/playable_source.dart';
import 'package:wave/i18n/tr.dart';

/// Hero tag shared with the now-playing artwork.
const _artworkHeroTag = 'player-artwork';

/// Compact player bar above the navigation bar.
///
/// Swipe left/right to skip, swipe down to stop, tap to open the player.
class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key});

  static const _flingVelocity = 250.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final source = ref.watch(
      playbackControllerProvider.select((s) => s.source),
    );
    if (source == null) return const SizedBox.shrink();

    final colorScheme = Theme.of(context).colorScheme;
    final controller = ref.read(playbackControllerProvider.notifier);

    return Material(
      color: colorScheme.surfaceContainerHigh,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => unawaited(context.push<void>(AppRoutes.player)),
        onHorizontalDragEnd: (d) {
          final v = d.primaryVelocity ?? 0;
          if (v < -_flingVelocity) {
            unawaitedGuarded(controller.skipNext, tag: 'MiniPlayer');
          }
          if (v > _flingVelocity) {
            unawaitedGuarded(controller.skipPrevious, tag: 'MiniPlayer');
          }
        },
        onVerticalDragEnd: (d) {
          if ((d.primaryVelocity ?? 0) > _flingVelocity) {
            unawaitedGuarded(controller.stop, tag: 'MiniPlayer');
          }
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _MiniProgress(),
            SizedBox(
              height: AppConstants.miniPlayerHeight - 14,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.spacingM,
                ),
                child: Row(
                  children: [
                    ArtworkImage(
                      uri: source.artworkUri,
                      id: source.displayTitle,
                      size: AppConstants.artworkSizeXS,
                      heroTag: _artworkHeroTag,
                      icon: source is InternetRadioSource || source is FmSource
                          ? IconsaxPlusLinear.radio
                          : IconsaxPlusLinear.music,
                    ),
                    const SizedBox(width: AppConstants.spacingM),
                    Expanded(child: _MiniTitle(source: source)),
                    const _MiniPlayButton(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniTitle extends ConsumerWidget {
  const _MiniTitle({required this.source});

  final PlayableSource source;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final icy = ref.watch(
      playbackControllerProvider.select((s) => s.engine.icyTitle),
    );
    final isLive = ref.watch(
      playbackControllerProvider.select((s) => s.isLive),
    );
    final colorScheme = Theme.of(context).colorScheme;
    final subtitle = isLive && icy != null && icy.isNotEmpty
        ? icy
        : (source.displaySubtitle.isEmpty
              ? 'unknownArtist'.tr
              : source.displaySubtitle);

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          source.displayTitle.isEmpty ? 'unknownTitle'.tr : source.displayTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
        Text(
          subtitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _MiniPlayButton extends ConsumerWidget {
  const _MiniPlayButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playing = ref.watch(
      playbackControllerProvider.select((s) => s.isPlaying),
    );
    return IconButton(
      tooltip: playing ? 'pause'.tr : 'play'.tr,
      onPressed: () => unawaitedGuarded(
        ref.read(playbackControllerProvider.notifier).playPause,
        tag: 'MiniPlayer',
      ),
      icon: Icon(playing ? IconsaxPlusBold.pause : IconsaxPlusBold.play),
    );
  }
}

class _MiniProgress extends ConsumerWidget {
  const _MiniProgress();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLive = ref.watch(
      playbackControllerProvider.select((s) => s.isLive),
    );
    if (isLive) return const SizedBox(height: AppConstants.progressHeight);

    final playing = ref.watch(isPlayingProvider);
    final progress =
        ref.watch(playbackPositionProvider).value ?? PlaybackPosition.zero;
    if (progress.duration == null) {
      return const SizedBox(height: AppConstants.progressHeight);
    }

    return IgnorePointer(
      child: WavyProgressBar(
        value: progress.fraction,
        isPlaying: playing,
        height: AppConstants.progressHeight,
        onChanged: (_) {},
      ),
    );
  }
}
