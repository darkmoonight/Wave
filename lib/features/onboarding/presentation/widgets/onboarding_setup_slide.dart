import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/core/utils/responsive_utils.dart';
import 'package:wave/features/onboarding/presentation/widgets/onboarding_data.dart';
import 'package:wave/i18n/tr.dart';

/// Last slide: permission status rows and the library folder list.
class OnboardingSetupSlide extends StatelessWidget {
  const OnboardingSetupSlide({
    super.key,
    required this.data,
    required this.folders,
    required this.audioGranted,
    required this.notificationGranted,
    required this.onAddFolder,
    required this.onRemoveFolder,
    required this.onGrantPermissions,
  });

  final OnboardingData data;
  final List<String> folders;
  final bool audioGranted;
  final bool notificationGranted;
  final VoidCallback onAddFolder;
  final ValueChanged<String> onRemoveFolder;
  final VoidCallback onGrantPermissions;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final isMobile = ResponsiveUtils.isMobile(context);
    final padding = ResponsiveUtils.getResponsivePadding(context);

    return SingleChildScrollView(
      child: Column(
        children: [
          Image.asset(
            data.image,
            height: isMobile ? 140 : 180,
            cacheWidth:
                ((isMobile ? 140 : 180) *
                        MediaQuery.devicePixelRatioOf(context))
                    .ceil(),
            fit: BoxFit.contain,
          ),
          SizedBox(height: padding * 2),
          Text(
            data.title,
            style: textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: padding),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: isMobile ? 320 : 400),
            child: Text(
              data.description,
              style: textTheme.bodyLarge?.copyWith(
                color: colorScheme.onSurfaceVariant,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(height: padding * 2),
          _PermissionRow(
            icon: IconsaxPlusLinear.music,
            label: 'permissionAudio'.tr,
            granted: audioGranted,
          ),
          _PermissionRow(
            icon: IconsaxPlusLinear.notification,
            label: 'permissionNotifications'.tr,
            granted: notificationGranted,
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: onGrantPermissions,
              icon: const Icon(IconsaxPlusLinear.shield_tick),
              label: Text('grantPermissions'.tr),
            ),
          ),
          const Divider(height: AppConstants.spacingXXL),
          for (final f in folders)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: const Icon(IconsaxPlusLinear.folder_2),
              title: Text(f, maxLines: 1, overflow: TextOverflow.ellipsis),
              trailing: IconButton(
                icon: const Icon(IconsaxPlusLinear.close_circle),
                onPressed: () => onRemoveFolder(f),
              ),
            ),
          FilledButton.tonalIcon(
            onPressed: onAddFolder,
            icon: const Icon(IconsaxPlusLinear.add),
            label: Text('addFolder'.tr),
          ),
          SizedBox(height: padding),
        ],
      ),
    );
  }
}

class _PermissionRow extends StatelessWidget {
  const _PermissionRow({
    required this.icon,
    required this.label,
    required this.granted,
  });

  final IconData icon;
  final String label;
  final bool granted;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(label),
      trailing: Icon(
        granted ? IconsaxPlusBold.tick_circle : IconsaxPlusLinear.minus_cirlce,
        color: granted ? colorScheme.primary : colorScheme.outline,
      ),
    );
  }
}
