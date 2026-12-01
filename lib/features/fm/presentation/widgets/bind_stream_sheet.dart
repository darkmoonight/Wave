import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/app/di/provider_refs.dart';
import 'package:wave/core/network/network_error.dart';
import 'package:wave/core/utils/navigation_helper.dart';
import 'package:wave/core/widgets/list_empty.dart';
import 'package:wave/core/widgets/search_field.dart';
import 'package:wave/core/widgets/station_tile.dart';
import 'package:wave/domain/entities/fm_station.dart';
import 'package:wave/domain/entities/radio_station.dart';
import 'package:wave/features/fm/application/fm_notifiers.dart';
import 'package:wave/i18n/tr.dart';

/// Lets the user search Radio Browser and bind a stream to an FM [frequencyKhz].
///
/// The binding is saved on the preset for that frequency (created when
/// missing) and the updated [FmStation] is returned; null when dismissed.
Future<FmStation?> showBindStreamSheet(
  BuildContext context, {
  required int frequencyKhz,
  String? initialQuery,
}) => NavigationHelper.showModalSheet<FmStation>(
  context: context,
  child: BindStreamSheet(
    frequencyKhz: frequencyKhz,
    initialQuery: initialQuery,
  ),
);

class BindStreamSheet extends ConsumerStatefulWidget {
  const BindStreamSheet({
    super.key,
    required this.frequencyKhz,
    this.initialQuery,
  });

  final int frequencyKhz;
  final String? initialQuery;

  @override
  ConsumerState<BindStreamSheet> createState() => _BindStreamSheetState();
}

class _BindStreamSheetState extends ConsumerState<BindStreamSheet> {
  late final TextEditingController _controller;
  Timer? _debounce;
  Future<List<RadioStation>>? _results;

  @override
  void initState() {
    super.initState();
    final initial =
        widget.initialQuery ?? '${formatFmMhz(widget.frequencyKhz)} FM';
    _controller = TextEditingController(text: initial);
    _search(initial);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _search(String query) {
    final q = query.trim();
    setState(() {
      _results = q.isEmpty
          ? null
          : ref.read(radioRepositoryProvider).search(q, limit: 50);
    });
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(AppConstants.debounceDelay * 3, () {
      if (mounted) _search(value);
    });
  }

  Future<void> _bind(RadioStation station) async {
    final bound = FmStation(
      frequencyKhz: widget.frequencyKhz,
      name: station.name,
      radioBrowserUuid: station.uuid,
      streamUrl: station.url,
    );
    await ref.read(fmRepositoryProvider).savePreset(bound);
    ref.invalidate(fmPresetsProvider);
    if (mounted) NavigationHelper.back(context, result: bound);
  }

  @override
  Widget build(BuildContext context) {
    final viewInsets = MediaQuery.viewInsetsOf(context).bottom;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: viewInsets),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.75,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppConstants.spacingL,
                  AppConstants.spacingL,
                  AppConstants.spacingL,
                  AppConstants.spacingS,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${'bindStream'.tr} · ${formatFmMhz(widget.frequencyKhz)} ${'unitMhz'.tr}',
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: AppConstants.spacingXS),
                    Text(
                      'bindStreamHint'.tr,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.spacingL,
                  vertical: AppConstants.spacingS,
                ),
                child: SearchField(
                  controller: _controller,
                  onChanged: _onChanged,
                  onSubmitted: _search,
                  autofocus: true,
                ),
              ),
              Flexible(
                child: FutureBuilder<List<RadioStation>>(
                  future: _results,
                  builder: (context, snap) {
                    if (_results == null) return const SizedBox(height: 120);
                    if (snap.connectionState != ConnectionState.done) {
                      return const SizedBox(
                        height: 160,
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    if (snap.hasError) {
                      return SizedBox(
                        height: AppConstants.sheetMinHeight,
                        child: ListEmpty(
                          text: networkErrorMessage(snap.error),
                          icon: IconsaxPlusLinear.warning_2,
                        ),
                      );
                    }
                    final stations = snap.data ?? const <RadioStation>[];
                    if (stations.isEmpty) {
                      return SizedBox(
                        height: AppConstants.sheetMinHeight,
                        child: ListEmpty(
                          text: 'noResults'.tr,
                          icon: IconsaxPlusLinear.search_normal_1,
                        ),
                      );
                    }
                    return ListView.builder(
                      shrinkWrap: true,
                      itemCount: stations.length,
                      itemBuilder: (context, i) => StationTile(
                        station: stations[i],
                        enableHero: false,
                        onTap: () => _bind(stations[i]),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
