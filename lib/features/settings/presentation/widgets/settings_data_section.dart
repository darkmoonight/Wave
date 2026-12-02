import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/utils/async_utils.dart';
import 'package:wave/features/library/application/library_actions.dart';
import 'package:wave/core/di/core_providers.dart';
import 'package:wave/core/utils/show_snack_bar.dart';
import 'package:wave/core/widgets/confirmation_dialog.dart';
import 'package:wave/features/history/application/history_notifiers.dart';
import 'package:wave/features/settings/presentation/widgets/settings_save_actions.dart';
import 'package:wave/features/settings/presentation/widgets/settings_section.dart';
import 'package:wave/features/settings/presentation/widgets/settings_tile.dart';
import 'package:wave/i18n/tr.dart';

/// Settings section for clearing history and the library index, and resetting onboarding.
class SettingsDataSection extends ConsumerWidget {
  const SettingsDataSection({super.key});

  Future<void> _clearHistory(BuildContext context, WidgetRef ref) async {
    final ok = await showConfirmationDialog(
      context,
      title: 'clearHistory'.tr,
      message: 'clearHistoryMessage'.tr,
    );
    if (!ok || !context.mounted) return;
    await ref.read(historyRepositoryProvider).clear();
    if (!context.mounted) return;
    ref.invalidate(historyProvider);
    showSnackBar('done'.tr);
  }

  Future<void> _clearLibrary(BuildContext context, WidgetRef ref) async {
    final ok = await showConfirmationDialog(
      context,
      title: 'clearLibraryIndex'.tr,
      message: 'clearLibraryIndexMessage'.tr,
    );
    if (!ok || !context.mounted) return;
    await ref.read(libraryRepositoryProvider).clearTracks();
    if (!context.mounted) return;
    ref.read(libraryActionsProvider).invalidate();
    showSnackBar('done'.tr);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actions = SettingsSaveActions(ref);
    return SettingsSection(
      title: 'data',
      icon: IconsaxPlusBold.d_square,
      children: [
        SettingsTile(
          leading: const Icon(IconsaxPlusLinear.clock),
          title: 'clearHistory',
          onTap: () => unawaitedGuarded(
            () => _clearHistory(context, ref),
            tag: 'SettingsData',
          ),
        ),
        SettingsTile(
          leading: const Icon(IconsaxPlusLinear.trash),
          title: 'clearLibraryIndex',
          titleColor: Theme.of(context).colorScheme.error,
          onTap: () => unawaitedGuarded(
            () => _clearLibrary(context, ref),
            tag: 'SettingsData',
          ),
        ),
        SettingsTile(
          leading: const Icon(IconsaxPlusLinear.refresh_circle),
          title: 'resetOnboarding',
          onTap: () => unawaitedGuarded(() async {
            await actions.save((s) => s.copyWith(onboard: false));
          }, tag: 'SettingsData'),
        ),
      ],
    );
  }
}
