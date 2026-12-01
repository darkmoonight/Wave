import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/audio/playback_controller.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/core/utils/navigation_helper.dart';
import 'package:wave/core/utils/responsive_utils.dart';
import 'package:wave/core/widgets/artwork_image.dart';
import 'package:wave/core/widgets/list_empty.dart';
import 'package:wave/core/widgets/modal_sheet_drag_handle.dart';
import 'package:wave/core/widgets/now_playing_indicator.dart';
import 'package:wave/i18n/tr.dart';

Future<void> showQueueSheet(BuildContext context) =>
    NavigationHelper.showModalSheet<void>(
      context: context,
      child: const QueueSheet(),
    );

/// Reorderable playback queue.
class QueueSheet extends ConsumerWidget {
  const QueueSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final queue = ref.watch(playbackControllerProvider.select((s) => s.queue));
    final queueIndex = ref.watch(
      playbackControllerProvider.select((s) => s.queueIndex),
    );
    final isPlaying = ref.watch(isPlayingProvider);
    final controller = ref.read(playbackControllerProvider.notifier);
    final colorScheme = Theme.of(context).colorScheme;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.7,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ModalSheetDragHandle(isMobile: ResponsiveUtils.isMobile(context)),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.spacingL,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${'queue'.tr} (${queue.length})',
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: queue.length > 1 ? controller.clearQueue : null,
                    icon: const Icon(IconsaxPlusLinear.trash, size: 18),
                    label: Text('clearQueue'.tr),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            if (queue.isEmpty)
              SizedBox(
                height: AppConstants.sheetMinHeight * 1.2,
                child: ListEmpty(
                  text: 'emptyQueue'.tr,
                  icon: IconsaxPlusLinear.row_vertical,
                ),
              )
            else
              Flexible(
                child: ReorderableListView.builder(
                  itemCount: queue.length,
                  // onReorderItem passes an already-adjusted index; reorderQueue expects
                  // the legacy (unadjusted) one.
                  onReorderItem: (o, n) =>
                      controller.reorderQueue(o, n > o ? n + 1 : n),
                  itemBuilder: (context, i) {
                    final item = queue[i];
                    final current = i == queueIndex;
                    return ListTile(
                      key: ValueKey(item.key),
                      selected: current,
                      leading: Stack(
                        alignment: Alignment.center,
                        children: [
                          ArtworkImage(
                            uri: item.artworkUri,
                            id: item.displayTitle,
                            size: AppConstants.artworkSizeXS,
                          ),
                          if (current && isPlaying)
                            Container(
                              width: AppConstants.artworkSizeXS,
                              height: AppConstants.artworkSizeXS,
                              decoration: BoxDecoration(
                                color: colorScheme.scrim.withValues(
                                  alpha: 0.45,
                                ),
                                borderRadius: BorderRadius.circular(
                                  AppConstants.artworkRadius,
                                ),
                              ),
                              child: Center(
                                child: NowPlayingIndicator(
                                  color: colorScheme.onPrimary,
                                  size: 16,
                                ),
                              ),
                            ),
                        ],
                      ),
                      title: Text(
                        item.displayTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: current ? colorScheme.primary : null,
                        ),
                      ),
                      subtitle: Text(
                        item.displaySubtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onTap: () => controller.play(item, queue: queue),
                      trailing: current
                          ? null
                          : IconButton(
                              tooltip: 'remove'.tr,
                              icon: const Icon(IconsaxPlusLinear.close_circle),
                              onPressed: () => controller.removeFromQueue(i),
                            ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
