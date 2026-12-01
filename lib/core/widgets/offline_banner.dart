import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/core/network/connectivity_service.dart';
import 'package:wave/i18n/tr.dart';

/// Compact banner shown on network-heavy tabs when the device is offline.
class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final online = watchIsOnline(ref);
    if (online) return const SizedBox.shrink();

    final colorScheme = Theme.of(context).colorScheme;
    return Material(
      color: colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.spacingL,
          vertical: AppConstants.spacingS,
        ),
        child: Row(
          children: [
            Icon(
              IconsaxPlusLinear.wifi_square,
              size: AppConstants.iconSizeMedium,
              color: colorScheme.onErrorContainer,
            ),
            const SizedBox(width: AppConstants.spacingS),
            Expanded(
              child: Text(
                'noInternet'.tr,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onErrorContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
