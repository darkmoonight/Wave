import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/core/di/core_providers.dart';
import 'package:wave/core/utils/async_utils.dart';
import 'package:wave/core/utils/navigation_helper.dart';
import 'package:wave/core/widgets/list_empty.dart';
import 'package:wave/domain/entities/fm_station.dart';
import 'package:wave/features/fm/application/fm_notifiers.dart';
import 'package:wave/i18n/tr.dart';

/// Scans the band and lets the user tune to / save a found station.
Future<void> showFmScanSheet(
  BuildContext context, {
  required ValueChanged<FmStation> onTune,
}) => NavigationHelper.showModalSheet<void>(
  context: context,
  child: _FmScanSheet(onTune: onTune),
);

class _FmScanSheet extends ConsumerStatefulWidget {
  const _FmScanSheet({required this.onTune});

  final ValueChanged<FmStation> onTune;

  @override
  ConsumerState<_FmScanSheet> createState() => _FmScanSheetState();
}

class _FmScanSheetState extends ConsumerState<_FmScanSheet> {
  late Future<List<FmStation>> _scan;

  @override
  void initState() {
    super.initState();
    _scan = ref.read(fmRepositoryProvider).scan();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.6,
        ),
        child: FutureBuilder<List<FmStation>>(
          future: _scan,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return SizedBox(
                height: AppConstants.sheetMinHeight,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: AppConstants.spacingL),
                      Text('fmScanning'.tr),
                    ],
                  ),
                ),
              );
            }
            final stations = snap.data ?? const <FmStation>[];
            if (stations.isEmpty) {
              return SizedBox(
                height: 260,
                child: ListEmpty(
                  text: 'fmNoStations'.tr,
                  icon: IconsaxPlusLinear.radio,
                ),
              );
            }
            return ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: stations.length * AppConstants.listTileExtent,
              ),
              child: ListView.builder(
                itemExtent: AppConstants.listTileExtent,
                itemCount: stations.length,
                itemBuilder: (context, i) {
                  final s = stations[i];
                  return ListTile(
                    leading: const Icon(IconsaxPlusLinear.radio),
                    title: Text(
                      '${formatFmMhz(s.frequencyKhz)} ${'unitMhz'.tr}',
                    ),
                    subtitle: s.name == null ? null : Text(s.name!),
                    trailing: IconButton(
                      tooltip: 'savePreset'.tr,
                      icon: const Icon(IconsaxPlusLinear.save_2),
                      onPressed: () => unawaitedGuarded(() async {
                        await ref.read(fmRepositoryProvider).savePreset(s);
                        ref.invalidate(fmPresetsProvider);
                      }, tag: 'FmScan'),
                    ),
                    onTap: () {
                      NavigationHelper.back(context);
                      widget.onTune(s);
                    },
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
