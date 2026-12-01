import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/app/di/provider_refs.dart';
import 'package:wave/core/utils/async_utils.dart';
import 'package:wave/core/widgets/confirmation_dialog.dart';
import 'package:wave/core/widgets/list_empty.dart';
import 'package:wave/features/library/application/library_notifiers.dart';
import 'package:wave/features/library/presentation/widgets/scan_banner.dart';
import 'package:wave/features/settings/presentation/widgets/settings_secondary_app_bar.dart';
import 'package:wave/i18n/tr.dart';

/// Manage folders that are skipped when indexing the library.
class ExcludedFoldersPage extends ConsumerWidget {
  const ExcludedFoldersPage({super.key});

  Future<void> _add(WidgetRef ref) async {
    // ignore: deprecated_member_use
    final path = await FilePicker.getDirectoryPath();
    if (path == null) return;
    if (ref.read(settingsProvider).excludedFolders.contains(path)) return;
    await ref
        .read(settingsProvider.notifier)
        .update(
          (s) => s.copyWith(excludedFolders: [...s.excludedFolders, path]),
        );
    await ref.read(scanProgressProvider.notifier).scan();
  }

  Future<void> _remove(WidgetRef ref, String path) async {
    await ref
        .read(settingsProvider.notifier)
        .update(
          (s) => s.copyWith(
            excludedFolders: s.excludedFolders.where((f) => f != path).toList(),
          ),
        );
    await ref.read(scanProgressProvider.notifier).scan();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final folders = ref.watch(
      settingsProvider.select((s) => s.excludedFolders),
    );
    final scan = ref.watch(scanProgressProvider);

    return Scaffold(
      appBar: SettingsSecondaryAppBar(title: 'excludedFolders'.tr),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _add(ref),
        icon: const Icon(IconsaxPlusLinear.add),
        label: Text('addExcludedFolder'.tr),
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (scan.scanning) ScanBanner(progress: scan.progress),
            Expanded(
              child: folders.isEmpty
                  ? ListEmpty(
                      text: 'emptyFolders'.tr,
                      icon: IconsaxPlusLinear.folder_minus,
                      actionText: 'addExcludedFolder'.tr,
                      onAction: () => _add(ref),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(
                        bottom: AppConstants.spacingXXL * 3,
                      ),
                      itemCount: folders.length,
                      itemBuilder: (context, i) {
                        final path = folders[i];
                        return ListTile(
                          leading: const Icon(IconsaxPlusLinear.folder_minus),
                          title: Text(
                            path,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: IconButton(
                            tooltip: 'remove'.tr,
                            icon: const Icon(IconsaxPlusLinear.trash),
                            onPressed: () => unawaitedGuarded(() async {
                              final ok = await showConfirmationDialog(
                                context,
                                title: 'removeFolder'.tr,
                                message: path,
                              );
                              if (ok) await _remove(ref, path);
                            }, tag: 'ExcludedFolders'),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
