import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/core/theme/theme_text.dart';
import 'package:wave/i18n/tr.dart';

/// Error state with message and a retry action.
class ErrorRetryStateView extends StatelessWidget {
  const ErrorRetryStateView({
    super.key,
    required this.message,
    required this.onRetry,
    this.icon = IconsaxPlusLinear.warning_2,
  });

  final String message;
  final VoidCallback onRetry;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          icon,
          size: AppConstants.iconSizeXXL,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        const SizedBox(height: AppConstants.spacingL),
        SizedBox(
          width: MediaQuery.sizeOf(context).width * 0.8,
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: ThemeText.stateTitle(Theme.of(context)),
          ),
        ),
        const SizedBox(height: AppConstants.spacingL),
        FilledButton.icon(
          onPressed: onRetry,
          icon: const Icon(IconsaxPlusLinear.refresh),
          label: Text('retry'.tr),
        ),
      ],
    ),
  );
}
