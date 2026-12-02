import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/di/core_providers.dart';
import 'package:wave/core/navigation/app_routes.dart';
import 'package:wave/core/widgets/sort_menu.dart';
import 'package:wave/features/library/application/library_notifiers.dart';
import 'package:wave/features/settings/presentation/widgets/settings_pick.dart';
import 'package:wave/features/settings/presentation/widgets/settings_section.dart';
import 'package:wave/features/settings/presentation/widgets/settings_tile.dart';
import 'package:wave/i18n/tr.dart';

/// Settings section for library folders, exclusions, rescans, sorting, and minimum track length.
class SettingsLibrarySection extends ConsumerWidget {
  const SettingsLibrarySection({super.key});

  static const _minSeconds = [0, 15, 30, 60, 120];
  static const _sortFields = [
    SortField.title,
    SortField.artist,
    SortField.album,
    SortField.dateAdded,
  ];

  static String _sortLabel(SortField f) => SortOption(field: f).labelKey.tr;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(
      settingsProvider.select(
        (s) => (
          libraryFoldersCount: s.libraryFolders.length,
          excludedFoldersCount: s.excludedFolders.length,
          minTrackSeconds: s.minTrackSeconds,
          trackSort: s.trackSort,
          albumSort: s.albumSort,
        ),
      ),
    );
    final scanning = ref.watch(scanProgressProvider.select((s) => s.scanning));
    final trackSort = parseSortOption(s.trackSort).field;
    final albumSort = parseSortOption(s.albumSort).field;

    return SettingsSection(
      title: 'library',
      icon: IconsaxPlusBold.music_library_2,
      children: [
        SettingsTile(
          leading: const Icon(IconsaxPlusLinear.folder),
          title: 'libraryFolders',
          value: '${s.libraryFoldersCount}',
          onTap: () => context.push(AppRoutes.libraryFolders),
        ),
        SettingsTile(
          leading: const Icon(IconsaxPlusLinear.folder_minus),
          title: 'excludedFolders',
          value: '${s.excludedFoldersCount}',
          onTap: () => context.push(AppRoutes.excludedFolders),
        ),
        SettingsTile(
          leading: const Icon(IconsaxPlusLinear.refresh),
          title: 'rescanLibrary',
          subtitleText: scanning ? 'scanning'.tr : null,
          onTap: scanning
              ? null
              : () => ref.read(scanProgressProvider.notifier).scan(),
        ),
        SettingsTile(
          leading: const Icon(IconsaxPlusLinear.timer_1),
          title: 'minTrackLength',
          value: '${s.minTrackSeconds} ${'secondsShort'.tr}',
          onTap: () => pickSetting<int>(
            context,
            ref,
            title: 'minTrackLength'.tr,
            icon: IconsaxPlusLinear.timer_1,
            items: _minSeconds,
            current: _minSeconds.contains(s.minTrackSeconds)
                ? s.minTrackSeconds
                : 30,
            label: (v) => '$v ${'secondsShort'.tr}',
            apply: (s, v) => s.copyWith(minTrackSeconds: v),
          ),
        ),
        SettingsTile(
          leading: const Icon(IconsaxPlusLinear.sort),
          title: 'trackSort',
          value: _sortLabel(trackSort),
          onTap: () => pickSetting<SortField>(
            context,
            ref,
            title: 'trackSort'.tr,
            icon: IconsaxPlusLinear.sort,
            items: _sortFields,
            current: _sortFields.contains(trackSort)
                ? trackSort
                : SortField.title,
            label: _sortLabel,
            apply: (s, v) => s.copyWith(trackSort: v.name),
          ),
        ),
        SettingsTile(
          leading: const Icon(IconsaxPlusLinear.sort),
          title: 'albumSort',
          value: _sortLabel(albumSort),
          onTap: () => pickSetting<SortField>(
            context,
            ref,
            title: 'albumSort'.tr,
            icon: IconsaxPlusLinear.sort,
            items: _sortFields,
            current: _sortFields.contains(albumSort)
                ? albumSort
                : SortField.title,
            label: _sortLabel,
            apply: (s, v) => s.copyWith(albumSort: v.name),
          ),
        ),
      ],
    );
  }
}
