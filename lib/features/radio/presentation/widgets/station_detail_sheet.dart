import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/audio/playback_controller.dart';
import 'package:wave/core/constants/app_constants.dart';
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
    final colorScheme = Theme.of(context).colorScheme;
    final isFavorite = ref
        .watch(radioFavoriteIdsProvider)
        .contains(station.uuid);
    final currentKey = ref.watch(currentSourceKeyProvider);
    final isPlaying = currentKey == 'radio:${station.uuid}';
    final tags = (station.tags ?? '')
        .split(',')
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .take(8)
        .toList();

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
            Row(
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
            ),
            const SizedBox(height: AppConstants.spacingL),
            Wrap(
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
                  _InfoChip(
                    IconsaxPlusLinear.language_square,
                    station.language!,
                  ),
                if ((station.votes ?? 0) > 0)
                  _InfoChip(IconsaxPlusLinear.like_1, '${station.votes}'),
              ],
            ),
            if (tags.isNotEmpty) ...[
              const SizedBox(height: AppConstants.spacingM),
              Wrap(
                spacing: AppConstants.spacingS,
                runSpacing: AppConstants.spacingXS,
                children: [
                  for (final tag in tags)
                    Chip(
                      label: Text(tag),
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
            ],
            const SizedBox(height: AppConstants.spacingXL),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () {
                      NavigationHelper.back(context);
                      if (isPlaying) {
                        ref
                            .read(playbackControllerProvider.notifier)
                            .playPause();
                      } else {
                        ref
                            .read(radioActionsProvider)
                            .playStation(station, queue: queue);
                      }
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
                  onPressed: () => ref
                      .read(radioActionsProvider)
                      .toggleFavorite(station, isFavorite: isFavorite),
                  icon: Icon(
                    isFavorite
                        ? IconsaxPlusBold.heart
                        : IconsaxPlusLinear.heart,
                  ),
                ),
                if ((station.homepage ?? '').isNotEmpty) ...[
                  const SizedBox(width: AppConstants.spacingS),
                  IconButton.filledTonal(
                    tooltip: 'openHomepage'.tr,
                    onPressed: () async {
                      try {
                        await launchExternalUrl(station.homepage!);
                      } catch (_) {
                        showSnackBar('openLinkFailed'.tr, isError: true);
                      }
                    },
                    icon: const Icon(IconsaxPlusLinear.link_2),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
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
