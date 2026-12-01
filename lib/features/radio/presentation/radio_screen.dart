import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/core/widgets/offline_banner.dart';
import 'package:wave/features/fm/presentation/fm_screen.dart';
import 'package:wave/features/radio/application/radio_notifiers.dart';
import 'package:wave/features/radio/presentation/view/countries_screen.dart';
import 'package:wave/features/radio/presentation/view/languages_screen.dart';
import 'package:wave/features/radio/presentation/view/tags_screen.dart';
import 'package:wave/features/radio/presentation/widgets/add_custom_station_dialog.dart';
import 'package:wave/features/radio/presentation/widgets/station_list_view.dart';
import 'package:wave/i18n/tr.dart';

enum _InternetSection {
  top('top'),
  nearby('nearby'),
  countries('countries'),
  languages('languages'),
  tags('tags'),
  favorites('favorites'),
  history('history');

  const _InternetSection(this.labelKey);

  final String labelKey;
}

/// Radio tab: Internet radio browser and FM tuner.
class RadioScreen extends ConsumerStatefulWidget {
  const RadioScreen({super.key});

  @override
  ConsumerState<RadioScreen> createState() => _RadioScreenState();
}

class _RadioScreenState extends ConsumerState<RadioScreen>
    with AutomaticKeepAliveClientMixin {
  int _mode = 0; // 0 internet, 1 fm
  _InternetSection _section = _InternetSection.top;

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_mode == 0) const OfflineBanner(),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppConstants.spacingL,
            AppConstants.spacingS,
            AppConstants.spacingL,
            AppConstants.spacingS,
          ),
          child: SegmentedButton<int>(
            segments: [
              ButtonSegment(
                value: 0,
                icon: const Icon(IconsaxPlusLinear.global),
                label: Text('internet'.tr),
              ),
              ButtonSegment(
                value: 1,
                icon: const Icon(IconsaxPlusLinear.radio),
                label: Text('fm'.tr),
              ),
            ],
            selected: {_mode},
            onSelectionChanged: (s) => setState(() => _mode = s.first),
          ),
        ),
        if (_mode == 0) ...[
          _SectionChips(
            selected: _section,
            onSelected: (s) {
              if (s == _InternetSection.history) {
                ref.invalidate(radioHistoryProvider);
              }
              setState(() => _section = s);
            },
          ),
          Expanded(child: _buildSection()),
        ] else
          const Expanded(child: FmScreen()),
      ],
    );
  }

  Widget _buildSection() {
    switch (_section) {
      case _InternetSection.top:
        return StationListView(
          stations: ref.watch(radioTopProvider),
          onRetry: () => ref.invalidate(radioTopProvider),
        );
      case _InternetSection.nearby:
        return StationListView(
          stations: ref.watch(radioNearbyProvider),
          onRetry: () => ref.invalidate(radioNearbyProvider),
        );
      case _InternetSection.countries:
        return const RadioCountriesList();
      case _InternetSection.languages:
        return const RadioLanguagesList();
      case _InternetSection.tags:
        return const RadioTagsList();
      case _InternetSection.favorites:
        return Column(
          children: [
            ListTile(
              leading: const Icon(IconsaxPlusLinear.add_circle),
              title: Text('addCustomStation'.tr),
              onTap: () => showAddCustomStationDialog(context),
            ),
            const Divider(height: 1),
            Expanded(
              child: StationListView(
                stations: ref.watch(radioFavoritesProvider),
                onRetry: () => ref.invalidate(radioFavoritesProvider),
                emptyText: 'emptyFavoriteStations'.tr,
                emptyIcon: IconsaxPlusLinear.heart,
                emptyActionText: 'addCustomStation'.tr,
                onEmptyAction: () => showAddCustomStationDialog(context),
              ),
            ),
          ],
        );
      case _InternetSection.history:
        return StationListView(
          stations: ref.watch(radioHistoryProvider),
          onRetry: () => ref.invalidate(radioHistoryProvider),
          emptyText: 'emptyHistory'.tr,
          emptyIcon: IconsaxPlusLinear.clock,
        );
    }
  }
}

class _SectionChips extends StatelessWidget {
  const _SectionChips({required this.selected, required this.onSelected});

  final _InternetSection selected;
  final ValueChanged<_InternetSection> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingL),
      child: Row(
        children: [
          for (final s in _InternetSection.values) ...[
            if (s != _InternetSection.values.first)
              const SizedBox(width: AppConstants.spacingS),
            FilterChip(
              selected: selected == s,
              label: Text(s.labelKey.tr),
              onSelected: (_) => onSelected(s),
            ),
          ],
        ],
      ),
    );
  }
}
