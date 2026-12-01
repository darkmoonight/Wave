import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/features/settings/presentation/widgets/settings_section.dart';
import 'package:wave/features/settings/presentation/widgets/settings_tile.dart';
import 'package:wave/i18n/tr.dart';

/// Read-only info about the online music source (Audius).
class SettingsOnlineSection extends ConsumerWidget {
  const SettingsOnlineSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SettingsSection(
      title: 'online',
      icon: IconsaxPlusBold.global,
      children: [
        SettingsTile(
          leading: const Icon(IconsaxPlusLinear.music),
          title: 'providerAudius',
          subtitleText: 'onlineSourceInfo'.tr,
        ),
      ],
    );
  }
}
