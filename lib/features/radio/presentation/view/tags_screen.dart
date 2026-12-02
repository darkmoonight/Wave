import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/navigation/route_transitions.dart';
import 'package:wave/features/radio/application/radio_notifiers.dart';
import 'package:wave/features/radio/presentation/view/station_list_screen.dart';
import 'package:wave/features/radio/presentation/widgets/radio_browse_list.dart';

/// List of tags; opens stations for the chosen tag.
class RadioTagsList extends ConsumerWidget {
  const RadioTagsList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(radioTagsProvider);
    return RadioBrowseList(
      fallbackIcon: IconsaxPlusLinear.tag,
      onRetry: () => ref.invalidate(radioTagsProvider),
      entries: async.whenData(
        (list) => [
          for (final t in list)
            BrowseEntry(
              name: t.name,
              count: t.stationCount,
              onTap: () => context.pushRouteSide(
                StationListScreen(
                  title: t.name,
                  provider: radioByTagProvider(t.name),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
