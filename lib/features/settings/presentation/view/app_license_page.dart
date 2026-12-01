import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/di/core_providers.dart';
import 'package:wave/core/platform/app_version.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/core/utils/navigation_helper.dart';
import 'package:wave/core/utils/responsive_utils.dart';
import 'package:wave/core/widgets/defer_until_route_transition.dart';
import 'package:wave/features/settings/application/package_licenses.dart';
import 'package:wave/features/settings/presentation/widgets/app_license_page_shimmer.dart';
import 'package:wave/features/settings/presentation/widgets/settings_card_shape.dart';
import 'package:wave/features/settings/presentation/widgets/settings_list_dialog_shell.dart';
import 'package:wave/features/settings/presentation/widgets/settings_secondary_app_bar.dart';
import 'package:wave/features/settings/presentation/widgets/settings_tile.dart';
import 'package:wave/i18n/tr.dart';

/// Open-source licenses in the same visual language as Settings.
class AppLicensePage extends ConsumerWidget {
  const AppLicensePage({super.key});

  void _showLicenseDetail(BuildContext context, PackageLicenseInfo license) {
    unawaited(
      NavigationHelper.showAppDialog<void>(
        context: context,
        child: _LicenseDetailDialog(license: license),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final licensesAsync = ref.watch(packageLicensesProvider);
    final appVersion = ref
        .watch(appVersionProvider)
        .maybeWhen(data: (version) => version, orElse: () => null);

    return Scaffold(
      appBar: SettingsSecondaryAppBar(title: 'licenses'.tr),
      body: licensesAsync.when(
        loading: () => const AppLicensePageShimmer(),
        error: (_, _) => const AppLicensePageShimmer(),
        data: (licenses) => DeferUntilRouteTransition(
          placeholder: const AppLicensePageShimmer(),
          child: _LicensePackageList(
            licenses: licenses,
            appVersion: appVersion,
            onLicenseTap: (license) => _showLicenseDetail(context, license),
          ),
        ),
      ),
    );
  }
}

/// Scrollable page: app summary header plus a lazily built dependency list.
class _LicensePackageList extends StatelessWidget {
  const _LicensePackageList({
    required this.licenses,
    required this.appVersion,
    required this.onLicenseTap,
  });

  final List<PackageLicenseInfo> licenses;
  final String? appVersion;
  final ValueChanged<PackageLicenseInfo> onLicenseTap;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppConstants.spacingL,
            AppConstants.spacingM,
            AppConstants.spacingL,
            0,
          ),
          sliver: SliverToBoxAdapter(
            child: _LicenseAppHeader(
              appVersion: appVersion,
              packageCount: licenses.length,
            ),
          ),
        ),
        const SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: AppConstants.spacingL),
          sliver: SliverToBoxAdapter(child: _DependenciesTitle()),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppConstants.spacingL,
            0,
            AppConstants.spacingL,
            AppConstants.spacingM,
          ),
          sliver: _DependencySliver(
            licenses: licenses,
            onLicenseTap: onLicenseTap,
          ),
        ),
      ],
    );
  }
}

/// Section title matching [SettingsSection]'s header.
class _DependenciesTitle extends StatelessWidget {
  const _DependenciesTitle();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(
        left: AppConstants.spacingL,
        bottom: AppConstants.spacingM,
      ),
      child: Row(
        children: [
          Icon(
            IconsaxPlusBold.document_text,
            size: 20,
            color: colorScheme.primary,
          ),
          const SizedBox(width: AppConstants.spacingS),
          Text(
            'licenseDependencies'.tr,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: colorScheme.primary,
              fontWeight: FontWeight.w600,
              fontSize: ResponsiveUtils.getResponsiveFontSize(context, 14),
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

/// Lazily built package tiles that visually form one rounded settings card.
class _DependencySliver extends ConsumerWidget {
  const _DependencySliver({required this.licenses, required this.onLicenseTap});

  final List<PackageLicenseInfo> licenses;
  final ValueChanged<PackageLicenseInfo> onLicenseTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final amoled = ref.watch(settingsProvider.select((s) => s.amoledTheme));
    final colorScheme = Theme.of(context).colorScheme;
    final dividerColor = SettingsCardShape.settingsDividerColor(colorScheme);
    const radius = Radius.circular(AppConstants.borderRadiusXLarge);
    final last = licenses.length - 1;

    return SliverList.builder(
      itemCount: licenses.length,
      itemBuilder: (context, i) {
        final license = licenses[i];
        final shape = RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: i == 0 ? radius : Radius.zero,
            bottom: i == last ? radius : Radius.zero,
          ),
          side: amoled
              ? BorderSide(
                  color: dividerColor,
                  width: AppConstants.borderWidthThin,
                )
              : BorderSide.none,
        );
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (i > 0 && !amoled) Divider(height: 1, color: dividerColor),
            Card(
              margin: EdgeInsets.zero,
              shape: shape,
              clipBehavior: Clip.antiAlias,
              child: SettingsTile(
                leading: const Icon(IconsaxPlusLinear.document),
                titleText: license.packageName,
                value: '${license.paragraphCount}',
                onTap: () => onLicenseTap(license),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Dialog that loads one package's license text on demand.
class _LicenseDetailDialog extends StatefulWidget {
  const _LicenseDetailDialog({required this.license});

  final PackageLicenseInfo license;

  @override
  State<_LicenseDetailDialog> createState() => _LicenseDetailDialogState();
}

class _LicenseDetailDialogState extends State<_LicenseDetailDialog> {
  late final Future<String> _future = loadPackageLicenseText(
    widget.license.packageName,
  );

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SettingsListDialogShell(
      maxHeightFraction: 0.85,
      header: SettingsListDialogHeader(
        title: widget.license.packageName,
        icon: IconsaxPlusLinear.document_text,
      ),
      body: FutureBuilder<String>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Padding(
              padding: EdgeInsets.all(AppConstants.spacingXXL),
              child: Center(child: CircularProgressIndicator()),
            );
          }

          final text = snapshot.data;
          if (text == null || text.isEmpty) {
            return Padding(
              padding: const EdgeInsets.all(AppConstants.spacingXXL),
              child: Text(
                'error'.tr,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: colorScheme.onSurfaceVariant),
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppConstants.spacingXXL,
              0,
              AppConstants.spacingXXL,
              AppConstants.spacingL,
            ),
            child: SelectableText(
              text,
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                color: colorScheme.onSurfaceVariant,
                fontSize: ResponsiveUtils.getResponsiveFontSize(context, 14),
                height: 1.5,
              ),
            ),
          );
        },
      ),
      footer: const SettingsListDialogDismissAction(),
    );
  }
}

/// App icon, version, and package count above the dependency list.
class _LicenseAppHeader extends ConsumerWidget {
  const _LicenseAppHeader({
    required this.appVersion,
    required this.packageCount,
  });

  final String? appVersion;
  final int packageCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final amoled = ref.watch(settingsProvider.select((s) => s.amoledTheme));

    return Padding(
      padding: const EdgeInsets.only(bottom: AppConstants.spacingL),
      child: Card(
        margin: EdgeInsets.zero,
        shape: SettingsCardShape.cardShape(
          amoledTheme: amoled,
          colorScheme: colorScheme,
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.spacingXL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(
                      AppConstants.borderRadiusLarge,
                    ),
                    child: Image.asset(
                      'assets/icons/icon.png',
                      width: 64,
                      height: 64,
                      cacheWidth: (64 * MediaQuery.devicePixelRatioOf(context))
                          .ceil(),
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: AppConstants.spacingL),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'appName'.tr,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: colorScheme.onSurface,
                                fontSize: ResponsiveUtils.getResponsiveFontSize(
                                  context,
                                  20,
                                ),
                                height: 1.2,
                              ),
                        ),
                        if (appVersion != null) ...[
                          const SizedBox(height: AppConstants.spacingS),
                          _AppVersionChip(version: appVersion!),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.spacingL),
              Text(
                'licenseAppSummary'.tr,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontSize: ResponsiveUtils.getResponsiveFontSize(context, 14),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: AppConstants.spacingS),
              Row(
                children: [
                  Icon(
                    IconsaxPlusLinear.box,
                    size: AppConstants.iconSizeSmall,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(width: AppConstants.spacingXS),
                  Text(
                    '$packageCount ${'licensePackages'.tr}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: ResponsiveUtils.getResponsiveFontSize(
                        context,
                        13,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Compact version label shown under the app name.
class _AppVersionChip extends StatelessWidget {
  const _AppVersionChip({required this.version});

  final String version;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.spacingM,
        vertical: AppConstants.spacingXS,
      ),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusSmall),
      ),
      child: Text(
        t.version_short(version: version),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w600,
          fontSize: ResponsiveUtils.getResponsiveFontSize(context, 12),
          height: 1.0,
        ),
        textHeightBehavior: const TextHeightBehavior(
          applyHeightToFirstAscent: false,
          applyHeightToLastDescent: false,
        ),
      ),
    );
  }
}
