import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/utils/async_utils.dart';
import 'package:wave/core/audio/playback_controller.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/core/di/core_providers.dart';
import 'package:wave/core/network/network_error.dart';
import 'package:wave/core/widgets/async_state_views.dart';
import 'package:wave/core/widgets/skeletons.dart';
import 'package:wave/core/widgets/list_empty.dart';
import 'package:wave/core/widgets/section_header.dart';
import 'package:wave/core/widgets/track_tile.dart';
import 'package:wave/domain/entities/track.dart';
import 'package:wave/features/library/application/library_actions.dart';
import 'package:wave/features/library/application/library_notifiers.dart';
import 'package:wave/features/library/presentation/library_screen.dart';
import 'package:wave/i18n/tr.dart';

/// Overview chip: counts + recent / most played / favorites / new shelves.
class LibraryOverviewView extends ConsumerWidget {
  const LibraryOverviewView({super.key, required this.onOpenSegment});

  final ValueChanged<LibrarySegment> onOpenSegment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overview = ref.watch(libraryOverviewProvider);
    final folders = ref.watch(settingsProvider.select((s) => s.libraryFolders));

    return overview.when(
      loading: () => const SkeletonList(),
      error: (e, _) => ErrorRetryStateView(
        message: userErrorMessage(e),
        onRetry: () => ref.invalidate(libraryOverviewProvider),
      ),
      data: (o) {
        if (o.trackCount == 0) {
          return ListEmpty(
            text: 'emptyLibrary'.tr,
            icon: IconsaxPlusLinear.music_library_2,
            actionText: 'addFolder'.tr,
            onAction: () => ref.read(libraryActionsProvider).addFolder(),
            subtitle: folders.isEmpty ? null : 'scanHint'.tr,
          );
        }
        return ListView(
          padding: const EdgeInsets.only(bottom: AppConstants.spacingL),
          children: [
            _StatRow(overview: o, onOpen: onOpenSegment),
            _Shelf(
              title: 'recentlyPlayed'.tr,
              tracks: o.recent,
              onSeeAll: () => onOpenSegment(LibrarySegment.tracks),
            ),
            _Shelf(title: 'mostPlayed'.tr, tracks: o.mostPlayed),
            _Shelf(title: 'favorites'.tr, tracks: o.favorites),
            _Shelf(title: 'recentlyAdded'.tr, tracks: o.recentlyAdded),
          ],
        );
      },
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.overview, required this.onOpen});

  final LibraryOverview overview;
  final ValueChanged<LibrarySegment> onOpen;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppConstants.spacingL),
      child: Row(
        children: [
          _Stat(
            icon: IconsaxPlusLinear.music,
            value: overview.trackCount,
            label: 'tracks'.tr,
            onTap: () => onOpen(LibrarySegment.tracks),
          ),
          const SizedBox(width: AppConstants.spacingS),
          _Stat(
            icon: IconsaxPlusLinear.music_square,
            value: overview.albumCount,
            label: 'albums'.tr,
            onTap: () => onOpen(LibrarySegment.albums),
          ),
          const SizedBox(width: AppConstants.spacingS),
          _Stat(
            icon: IconsaxPlusLinear.user,
            value: overview.artistCount,
            label: 'artists'.tr,
            onTap: () => onOpen(LibrarySegment.artists),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.icon,
    required this.value,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final int value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Expanded(
      child: Material(
        color: colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.spacingM),
            child: Column(
              children: [
                Icon(icon, color: colorScheme.onSecondaryContainer),
                const SizedBox(height: AppConstants.spacingXS),
                Text(
                  '$value',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSecondaryContainer,
                  ),
                ),
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelMedium
                      ?.copyWith(color: colorScheme.onSecondaryContainer),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Shelf extends ConsumerWidget {
  const _Shelf({required this.title, required this.tracks, this.onSeeAll});

  final String title;
  final List<Track> tracks;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (tracks.isEmpty) return const SizedBox.shrink();
    final shown = tracks.take(5).toList();
    final currentKey = ref.watch(currentSourceKeyProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: title, onSeeAll: onSeeAll),
        for (var i = 0; i < shown.length; i++)
          TrackTile(
            track: shown[i],
            enableHero: false,
            isPlaying: currentKey == 'local:${shown[i].id}',
            onTap: () => unawaitedGuarded(
              () => ref.read(libraryActionsProvider).playTracks(tracks, i),
              tag: 'LibraryOverview',
            ),
            onLongPress: () => showTrackActions(context, ref, shown[i]),
            onMore: () => showTrackActions(context, ref, shown[i]),
          ),
      ],
    );
  }
}
