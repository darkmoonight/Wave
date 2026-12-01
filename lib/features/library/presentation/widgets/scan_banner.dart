import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/domain/entities/scan_progress.dart';
import 'package:wave/features/library/application/library_notifiers.dart';
import 'package:wave/i18n/tr.dart';

/// Thin progress strip shown while the library is being indexed.
///
/// Self-contained: watches the scan state so parent screens don't rebuild on
/// every progress tick.
class ScanBanner extends ConsumerWidget {
  const ScanBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scan = ref.watch(scanProgressProvider);
    if (!scan.scanning) return const SizedBox.shrink();
    return _ScanBannerBody(progress: scan.progress);
  }
}

class _ScanBannerBody extends StatelessWidget {
  const _ScanBannerBody({this.progress});

  final ScanProgress? progress;

  @override
  Widget build(BuildContext context) {
    final p = progress;
    final determinate = p != null && p.total > 0;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.spacingL,
        vertical: AppConstants.spacingS,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            determinate
                ? '${'scanning'.tr} ${p.processed}/${p.total}'
                : 'scanning'.tr,
            style: Theme.of(context).textTheme.labelMedium,
          ),
          const SizedBox(height: AppConstants.spacingXS),
          LinearProgressIndicator(value: determinate ? p.fraction : null),
        ],
      ),
    );
  }
}
