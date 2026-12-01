import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/audio/playback_controller.dart';
import 'package:wave/core/network/connectivity_service.dart';
import 'package:wave/core/network/network_error.dart';
import 'package:wave/core/widgets/async_state_views.dart';
import 'package:wave/core/widgets/list_empty.dart';
import 'package:wave/core/widgets/skeletons.dart';
import 'package:wave/core/widgets/station_tile.dart';
import 'package:wave/domain/entities/radio_station.dart';
import 'package:wave/features/radio/application/radio_notifiers.dart';
import 'package:wave/features/radio/presentation/widgets/station_detail_sheet.dart';
import 'package:wave/i18n/tr.dart';

/// Renders an [AsyncValue] of stations as tappable [StationTile]s.
class StationListView extends ConsumerWidget {
  const StationListView({
    super.key,
    required this.stations,
    required this.onRetry,
    this.emptyText,
    this.emptyIcon = IconsaxPlusLinear.radio,
    this.emptyActionText,
    this.onEmptyAction,
  });

  final AsyncValue<List<RadioStation>> stations;
  final VoidCallback onRetry;
  final String? emptyText;
  final IconData emptyIcon;
  final String? emptyActionText;
  final VoidCallback? onEmptyAction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final online = watchIsOnline(ref);
    final currentKey = ref.watch(currentSourceKeyProvider);
    final favorites = ref.watch(radioFavoriteIdsProvider);
    return stations.when(
      loading: () => const SkeletonList(),
      error: (error, _) => ErrorRetryStateView(
        message: networkErrorMessage(error, hasNetwork: online),
        icon: online
            ? IconsaxPlusLinear.warning_2
            : IconsaxPlusLinear.wifi_square,
        onRetry: onRetry,
      ),
      data: (list) {
        if (list.isEmpty) {
          return ListEmpty(
            text: emptyText ?? 'emptyRadio'.tr,
            icon: emptyIcon,
            actionText: emptyActionText,
            onAction: onEmptyAction,
          );
        }
        return ListView.builder(
          itemCount: list.length,
          itemBuilder: (context, i) {
            final station = list[i];
            final playing = currentKey == 'radio:${station.uuid}';
            return StationTile(
              station: station,
              isPlaying: playing,
              isFavorite: favorites.contains(station.uuid),
              onTap: () => ref
                  .read(radioActionsProvider)
                  .playStation(station, queue: list),
              onLongPress: () =>
                  showStationDetailSheet(context, station, queue: list),
              onMore: () =>
                  showStationDetailSheet(context, station, queue: list),
            );
          },
        );
      },
    );
  }
}
