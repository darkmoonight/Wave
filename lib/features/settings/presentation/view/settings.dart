import 'package:material_ui/material_ui.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/features/settings/presentation/widgets/settings_about_section.dart';
import 'package:wave/features/settings/presentation/widgets/settings_appearance_section.dart';
import 'package:wave/features/settings/presentation/widgets/settings_data_section.dart';
import 'package:wave/features/settings/presentation/widgets/settings_interface_section.dart';
import 'package:wave/features/settings/presentation/widgets/settings_library_section.dart';
import 'package:wave/features/settings/presentation/widgets/settings_online_section.dart';
import 'package:wave/features/settings/presentation/widgets/settings_playback_section.dart';
import 'package:wave/features/settings/presentation/widgets/settings_radio_fm_section.dart';
import 'package:wave/features/settings/presentation/widgets/settings_sound_section.dart';

/// Settings tab: one section widget per concern.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: AppConstants.spacingXL);
    return ListView(
      padding: const EdgeInsets.all(AppConstants.spacingL),
      children: const [
        SettingsAppearanceSection(),
        gap,
        SettingsInterfaceSection(),
        gap,
        SettingsPlaybackSection(),
        gap,
        SettingsSoundSection(),
        gap,
        SettingsLibrarySection(),
        gap,
        SettingsRadioFmSection(),
        gap,
        SettingsOnlineSection(),
        gap,
        SettingsDataSection(),
        gap,
        SettingsAboutSection(),
        gap,
      ],
    );
  }
}
