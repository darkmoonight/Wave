import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:line_awesome_flutter/line_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/platform/app_version.dart';
import 'package:wave/core/navigation/route_transitions.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/core/utils/url_launcher_utils.dart';
import 'package:wave/features/settings/presentation/view/app_license_page.dart';
import 'package:wave/features/settings/presentation/widgets/settings_section.dart';
import 'package:wave/features/settings/presentation/widgets/settings_tile.dart';

/// Settings section with licenses, the project link, and the app version.
class SettingsAboutSection extends ConsumerWidget {
  const SettingsAboutSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final version = ref.watch(appVersionProvider);
    const githubUrl = AppConstants.githubUrl;
    return SettingsSection(
      title: 'about',
      icon: IconsaxPlusBold.info_circle,
      children: [
        SettingsTile(
          leading: const Icon(IconsaxPlusLinear.document_text),
          title: 'licenses',
          onTap: () => context.pushRouteSide(const AppLicensePage()),
        ),
        SettingsTile(
          leading: const Icon(LineAwesomeIcons.github),
          title: 'projectGithub',
          // Shown without a chevron until the repo URL is published.
          onTap: githubUrl == null ? null : () => launchExternalUrl(githubUrl),
        ),
        SettingsTile(
          leading: const Icon(IconsaxPlusLinear.code_circle),
          title: 'version',
          value: version.when(
            data: (v) => v,
            loading: () => '…',
            error: (_, _) => '—',
          ),
        ),
      ],
    );
  }
}
