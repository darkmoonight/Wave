import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/i18n/tr.dart';

/// Fields a list can be sorted by.
enum SortField { title, artist, album, dateAdded, duration, playCount }

/// Sort [field] plus direction; encoded into settings as a string.
class SortOption {
  const SortOption({required this.field, this.ascending = true});

  final SortField field;
  final bool ascending;

  SortOption copyWith({SortField? field, bool? ascending}) => SortOption(
    field: field ?? this.field,
    ascending: ascending ?? this.ascending,
  );

  String get labelKey => switch (field) {
    SortField.title => 'sortTitle',
    SortField.artist => 'sortArtist',
    SortField.album => 'sortAlbum',
    SortField.dateAdded => 'sortDateAdded',
    SortField.duration => 'sortDuration',
    SortField.playCount => 'sortPlayCount',
  };
}

/// Shows a sort picker for [fields]; resolves to the new option or null if dismissed.
Future<SortOption?> showSortMenu({
  required BuildContext context,
  required SortOption current,
  List<SortField> fields = const [
    SortField.title,
    SortField.artist,
    SortField.album,
    SortField.dateAdded,
  ],
}) {
  return showModalBottomSheet<SortOption>(
    context: context,
    builder: (context) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(
                'sort'.tr,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            for (final field in fields)
              ListTile(
                leading: Icon(
                  field == current.field
                      ? IconsaxPlusBold.tick_circle
                      : IconsaxPlusLinear.sort,
                  color: field == current.field
                      ? Theme.of(context).colorScheme.primary
                      : null,
                ),
                title: Text(SortOption(field: field).labelKey.tr),
                trailing: field == current.field
                    ? Icon(
                        current.ascending
                            ? IconsaxPlusLinear.arrow_up_1
                            : IconsaxPlusLinear.arrow_down_1,
                      )
                    : null,
                onTap: () {
                  if (field == current.field) {
                    Navigator.pop(
                      context,
                      current.copyWith(ascending: !current.ascending),
                    );
                  } else {
                    Navigator.pop(context, SortOption(field: field));
                  }
                },
              ),
          ],
        ),
      );
    },
  );
}
