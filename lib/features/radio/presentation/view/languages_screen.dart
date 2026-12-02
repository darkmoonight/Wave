import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/navigation/route_transitions.dart';
import 'package:wave/features/radio/application/radio_notifiers.dart';
import 'package:wave/features/radio/presentation/view/station_list_screen.dart';
import 'package:wave/features/radio/presentation/widgets/radio_browse_list.dart';

/// List of languages; opens stations for the chosen language.
class RadioLanguagesList extends ConsumerWidget {
  const RadioLanguagesList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(radioLanguagesProvider);
    return RadioBrowseList(
      fallbackIcon: IconsaxPlusLinear.language_square,
      onRetry: () => ref.invalidate(radioLanguagesProvider),
      entries: async.whenData(
        (list) => [
          for (final l in list)
            BrowseEntry(
              name: l.name,
              count: l.stationCount,
              onTap: () => context.pushRouteSide(
                StationListScreen(
                  title: l.name,
                  provider: radioByLanguageProvider(l.name),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
