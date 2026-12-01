import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/utils/async_utils.dart';
import 'package:wave/core/audio/playback_controller.dart';
import 'package:wave/core/navigation/app_routes.dart';
import 'package:wave/core/widgets/item_actions_sheet.dart';
import 'package:wave/domain/entities/playable_source.dart';
import 'package:wave/features/library/application/library_actions.dart';
import 'package:wave/features/player/application/player_notifiers.dart';
import 'package:wave/features/player/presentation/widgets/playback_speed_sheet.dart';
import 'package:wave/features/player/presentation/widgets/queue_sheet.dart';
import 'package:wave/features/player/presentation/widgets/sleep_timer_sheet.dart';
import 'package:wave/features/radio/presentation/widgets/station_detail_sheet.dart';
import 'package:wave/i18n/tr.dart';

/// Favorite / sleep / speed / queue / more buttons under the transport.
class PlayerActionRow extends ConsumerWidget {
  const PlayerActionRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final source = ref.watch(
      playbackControllerProvider.select((s) => s.source),
    );
    final isLive = ref.watch(
      playbackControllerProvider.select((s) => s.isLive),
    );
    final speed = ref.watch(playbackControllerProvider.select((s) => s.speed));
    final sleeping = ref.watch(
      playbackControllerProvider.select((s) => s.sleepEndsAt != null),
    );
    final isFav = ref.watch(nowPlayingFavoriteProvider).asData?.value ?? false;
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        IconButton(
          tooltip: 'favorites'.tr,
          onPressed: supportsFavorite(source)
              ? () => ref.read(toggleNowPlayingFavoriteProvider)()
              : null,
          color: isFav ? colorScheme.primary : null,
          icon: Icon(isFav ? IconsaxPlusBold.heart : IconsaxPlusLinear.heart),
        ),
        IconButton(
          tooltip: 'sleepTimer'.tr,
          onPressed: () => showSleepTimerSheet(context),
          color: sleeping ? colorScheme.primary : null,
          icon: Icon(
            sleeping ? IconsaxPlusBold.timer_1 : IconsaxPlusLinear.timer_1,
          ),
        ),
        TextButton(
          onPressed: isLive ? null : () => showPlaybackSpeedSheet(context),
          child: Text(
            formatSpeed(speed),
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: speed == 1.0 || isLive ? null : colorScheme.primary,
            ),
          ),
        ),
        IconButton(
          tooltip: 'queue'.tr,
          onPressed: () => showQueueSheet(context),
          icon: const Icon(IconsaxPlusLinear.row_vertical),
        ),
        IconButton(
          tooltip: 'more'.tr,
          onPressed: source == null ? null : () => _more(context, ref, source),
          icon: const Icon(IconsaxPlusLinear.more),
        ),
      ],
    );
  }

  void _more(BuildContext context, WidgetRef ref, PlayableSource source) {
    unawaited(
      showItemActionsSheet(
        context: context,
        title: source.displayTitle,
        subtitle: source.displaySubtitle,
        artworkUri: source.artworkUri,
        artworkId: source.displayTitle,
        actions: [
          ActionTile(
            icon: IconsaxPlusLinear.sound,
            label: 'equalizer'.tr,
            onTap: () => unawaited(context.push<void>(AppRoutes.equalizer)),
          ),
          if (source is LocalTrackSource) ...[
            ActionTile(
              icon: IconsaxPlusLinear.music_playlist,
              label: 'addToPlaylist'.tr,
              onTap: () => unawaitedGuarded(
                () => showAddToPlaylistSheet(context, ref, [source.track.id]),
                tag: 'PlayerActions',
              ),
            ),
            if (source.track.album.isNotEmpty)
              ActionTile(
                icon: IconsaxPlusLinear.music_square,
                label: 'goToAlbum'.tr,
                onTap: () {
                  final router = GoRouter.of(context);
                  router.pop();
                  unawaited(
                    router.push<void>(
                      AppRoutes.albumPath(
                        '${source.track.album}|${source.track.artist}'
                            .toLowerCase(),
                      ),
                    ),
                  );
                },
              ),
            if (source.track.artist.isNotEmpty)
              ActionTile(
                icon: IconsaxPlusLinear.user,
                label: 'goToArtist'.tr,
                onTap: () {
                  final router = GoRouter.of(context);
                  router.pop();
                  unawaited(
                    router.push<void>(
                      AppRoutes.artistPath(source.track.artist.toLowerCase()),
                    ),
                  );
                },
              ),
          ],
          if (source is InternetRadioSource)
            ActionTile(
              icon: IconsaxPlusLinear.radio,
              label: 'stationDetails'.tr,
              onTap: () =>
                  unawaited(showStationDetailSheet(context, source.station)),
            ),
          ActionTile(
            icon: IconsaxPlusLinear.stop_circle,
            label: 'stop'.tr,
            isDestructive: true,
            onTap: () {
              unawaitedGuarded(
                ref.read(playbackControllerProvider.notifier).stop,
                tag: 'PlayerActions',
              );
              if (context.canPop()) context.pop();
            },
          ),
        ],
      ),
    );
  }
}
