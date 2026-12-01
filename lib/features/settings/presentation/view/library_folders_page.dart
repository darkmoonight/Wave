import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/app/di/provider_refs.dart';
import 'package:wave/core/utils/async_utils.dart';
import 'package:wave/core/widgets/confirmation_dialog.dart';
import 'package:wave/core/widgets/list_empty.dart';
import 'package:wave/features/library/application/library_actions.dart';
import 'package:wave/features/library/application/library_notifiers.dart';
import 'package:wave/features/library/presentation/widgets/scan_banner.dart';
import 'package:wave/features/settings/presentation/widgets/settings_secondary_app_bar.dart';
import 'package:wave/i18n/tr.dart';
import 'package:wave/i18n/display_names.dart';

/// Manage the folders that are indexed into the library.
class LibraryFoldersPage extends ConsumerWidget {
  const LibraryFoldersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final folders = ref.watch(settingsProvider.select((s) => s.libraryFolders));
    final scan = ref.watch(scanProgressProvider);
    final counts = {
      for (final f
          in ref.watch(libraryFoldersProvider).asData?.value ?? const [])
        f.path: f.trackCount,
    };

    return Scaffold(
      appBar: SettingsSecondaryAppBar(title: 'libraryFolders'.tr),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => ref.read(libraryActionsProvider).addFolder(),
        icon: const Icon(IconsaxPlusLinear.add),
        label: Text('addFolder'.tr),
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (scan.scanning) ScanBanner(progress: scan.progress),
            Expanded(
              child: folders.isEmpty
                  ? ListEmpty(
                      text: 'emptyFolders'.tr,
                      icon: IconsaxPlusLinear.folder_2,
                      actionText: 'addFolder'.tr,
                      onAction: () =>
                          ref.read(libraryActionsProvider).addFolder(),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(
                        bottom: AppConstants.spacingXXL * 3,
                      ),
                      itemCount: folders.length,
                      itemBuilder: (context, i) {
                        final path = folders[i];
                        final n = counts.entries
                            .where((e) => e.key.startsWith(path))
                            .fold<int>(0, (a, e) => a + (e.value as int));
                        return ListTile(
                          leading: const Icon(IconsaxPlusLinear.folder_2),
                          title: Text(
                            path,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(tracksCountLabel(n)),
                          trailing: IconButton(
                            tooltip: 'remove'.tr,
                            icon: const Icon(IconsaxPlusLinear.trash),
                            onPressed: () => unawaitedGuarded(() async {
                              final ok = await showConfirmationDialog(
                                context,
                                title: 'removeFolder'.tr,
                                message: path,
                              );
                              if (ok) {
                                await ref
                                    .read(libraryActionsProvider)
                                    .removeFolder(path);
                              }
                            }, tag: 'LibraryFolders'),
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
