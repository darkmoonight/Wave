import 'dart:async';

import 'package:wave/core/constants/app_constants.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/navigation/route_transitions.dart';
import 'package:wave/core/widgets/station_tile.dart';
import 'package:wave/features/radio/application/radio_notifiers.dart';
import 'package:wave/features/radio/presentation/view/station_list_screen.dart';
import 'package:wave/features/radio/presentation/widgets/radio_browse_list.dart';

/// List of countries; opens stations for the chosen country.
class RadioCountriesList extends ConsumerWidget {
  const RadioCountriesList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(radioCountriesProvider);
    return RadioBrowseList(
      fallbackIcon: IconsaxPlusLinear.global,
      onRetry: () => ref.invalidate(radioCountriesProvider),
      entries: async.whenData(
        (list) => [
          for (final c in list)
            BrowseEntry(
              name: c.name,
              count: c.stationCount,
              leading: Text(
                countryFlagEmoji(c.isoCode),
                style: const TextStyle(
                  fontSize: AppConstants.fontSizeEmojiFlag,
                ),
              ),
              onTap: () {
                final code = c.isoCode;
                if (code == null || code.isEmpty) return;
                unawaited(
                  context.pushRouteSide(
                    StationListScreen(
                      title: c.name,
                      provider: radioByCountryProvider(code),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
