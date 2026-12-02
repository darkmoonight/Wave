import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/audio/playback_controller.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/core/utils/async_utils.dart';
import 'package:wave/core/utils/debug_log.dart';
import 'package:wave/core/utils/navigation_helper.dart';
import 'package:wave/core/utils/responsive_utils.dart';
import 'package:wave/core/utils/show_snack_bar.dart';
import 'package:wave/core/utils/url_launcher_utils.dart';
import 'package:wave/core/widgets/artwork_image.dart';
import 'package:wave/core/widgets/modal_sheet_drag_handle.dart';
import 'package:wave/core/widgets/station_tile.dart';
import 'package:wave/domain/entities/playable_source.dart';
import 'package:wave/domain/entities/radio_station.dart';
import 'package:wave/features/radio/application/radio_notifiers.dart';
import 'package:wave/i18n/tr.dart';

/// Opens the detail bottom sheet for [station].
Future<void> showStationDetailSheet(
  BuildContext context,
  RadioStation station, {
  List<RadioStation> queue = const [],
}) => NavigationHelper.showModalSheet<void>(
  context: context,
  child: StationDetailSheet(station: station, queue: queue),
);

/// Sheet with station details, favorite toggle, and play action.
class StationDetailSheet extends ConsumerWidget {
  const StationDetailSheet({
    super.key,
    required this.station,
    this.queue = const [],
  });

  final RadioStation station;
  final List<RadioStation> queue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFavorite = ref
        .watch(radioFavoriteIdsProvider)
        .contains(station.uuid);
    final currentKey = ref.watch(currentSourceKeyProvider);
    final isPlaying = currentKey == 'radio:${station.uuid}';
    final tags = station.tagList.take(8).toList();

    return SafeArea(
      child: SingleChildScrollView(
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
            ModalSheetDragHandle(isMobile: ResponsiveUtils.isMobile(context)),
            _StationHeader(station: station),
            const SizedBox(height: AppConstants.spacingL),
            _StationInfoChips(station: station),
            if (tags.isNotEmpty) ...[
              const SizedBox(height: AppConstants.spacingM),
              _StationTags(tags: tags),
            ],
            const SizedBox(height: AppConstants.spacingXL),
            _StationActions(
              station: station,
              queue: queue,
              isPlaying: isPlaying,
              isFavorite: isFavorite,
            ),
          ],
        ),
      ),
    );
  }
}

class _StationHeader extends StatelessWidget {
  const _StationHeader({required this.station});

  final RadioStation station;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        ArtworkImage(
          uri: httpUriOrNull(station.favicon),
          id: station.uuid,
          size: AppConstants.fmDialKnob,
          borderRadius: AppConstants.borderRadiusLarge,
          icon: IconsaxPlusLinear.radio,
        ),
        const SizedBox(width: AppConstants.spacingL),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                station.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: AppConstants.spacingXS),
              Text(
                '${countryFlagEmoji(station.countryCode)} '
                '${station.country ?? ''}',
                style: TextStyle(color: colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StationInfoChips extends StatelessWidget {
  const _StationInfoChips({required this.station});

  final RadioStation station;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppConstants.spacingS,
      runSpacing: AppConstants.spacingS,
      children: [
        if ((station.codec ?? '').isNotEmpty)
          _InfoChip(IconsaxPlusLinear.musicnote, station.codec!),
        if ((station.bitrate ?? 0) > 0)
          _InfoChip(
            IconsaxPlusLinear.chart,
            '${station.bitrate} ${'unitKbps'.tr}',
          ),
        if ((station.language ?? '').isNotEmpty)
          _InfoChip(IconsaxPlusLinear.language_square, station.language!),
        if ((station.votes ?? 0) > 0)
          _InfoChip(IconsaxPlusLinear.like_1, '${station.votes}'),
      ],
    );
  }
}

class _StationTags extends StatelessWidget {
  const _StationTags({required this.tags});

  final List<String> tags;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppConstants.spacingS,
      runSpacing: AppConstants.spacingXS,
      children: [
        for (final tag in tags)
          Chip(label: Text(tag), visualDensity: VisualDensity.compact),
      ],
    );
  }
}

class _StationActions extends ConsumerWidget {
  const _StationActions({
    required this.station,
    required this.queue,
    required this.isPlaying,
    required this.isFavorite,
  });

  final RadioStation station;
  final List<RadioStation> queue;
  final bool isPlaying;
  final bool isFavorite;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      children: [
        Expanded(
          child: FilledButton.icon(
            onPressed: () {
              NavigationHelper.back(context);
              unawaitedGuarded(() async {
                if (isPlaying) {
                  await ref
                      .read(playbackControllerProvider.notifier)
                      .playPause();
                } else {
                  await ref
                      .read(radioActionsProvider)
                      .playStation(station, queue: queue);
                }
              }, tag: 'StationDetail');
            },
            icon: Icon(
              isPlaying ? IconsaxPlusBold.pause : IconsaxPlusBold.play,
            ),
            label: Text(isPlaying ? 'pause'.tr : 'play'.tr),
          ),
        ),
        const SizedBox(width: AppConstants.spacingS),
        IconButton.filledTonal(
          tooltip: 'favorites'.tr,
          onPressed: () => unawaitedGuarded(
            () => ref
                .read(radioActionsProvider)
                .toggleFavorite(station, isFavorite: isFavorite),
            tag: 'StationDetail',
          ),
          icon: Icon(
            isFavorite ? IconsaxPlusBold.heart : IconsaxPlusLinear.heart,
          ),
        ),
        if ((station.homepage ?? '').isNotEmpty) ...[
          const SizedBox(width: AppConstants.spacingS),
          IconButton.filledTonal(
            tooltip: 'openHomepage'.tr,
            onPressed: () async {
              try {
                await launchExternalUrl(station.homepage!);
              } catch (e) {
                Log.w('StationDetail', 'open homepage failed', e);
                showSnackBar('openLinkFailed'.tr, isError: true);
              }
            },
            icon: const Icon(IconsaxPlusLinear.link_2),
          ),
        ],
      ],
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip(this.icon, this.label);

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.spacingM,
        vertical: AppConstants.spacingS,
      ),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: colorScheme.onSurfaceVariant),
          const SizedBox(width: AppConstants.spacingXS),
          Text(label, style: Theme.of(context).textTheme.labelMedium),
        ],
      ),
    );
  }
}
