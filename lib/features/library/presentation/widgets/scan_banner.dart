import 'package:material_ui/material_ui.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/domain/entities/scan_progress.dart';
import 'package:wave/i18n/tr.dart';

/// Thin progress strip shown while the library is being indexed.
class ScanBanner extends StatelessWidget {
  const ScanBanner({super.key, this.progress});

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
