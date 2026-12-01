import 'package:flutter_test/flutter_test.dart';
import 'package:wave/domain/entities/app_settings.dart';
import 'package:wave/domain/entities/library_folder.dart';
import 'package:wave/domain/entities/track.dart';
import 'package:wave/features/library/application/library_notifiers.dart';

import '../../helpers/fakes.dart';
import '../../helpers/provider_container.dart';

Future<Map<String, int>> totals(
  List<String> roots,
  List<LibraryFolder> scanned,
) async {
  final container = createContainer(
    settings: AppSettings(libraryFolders: roots),
    library: FakeLibraryRepository(folders: scanned),
  );
  final sub = container.listen(libraryFolderTotalsProvider, (_, _) {});
  addTearDown(sub.close);
  await container.read(libraryFoldersProvider.future);
  return container.read(libraryFolderTotalsProvider);
}

void main() {
  test('sums the root and its sub-folders', () async {
    final result = await totals(
      ['/music'],
      const [
        LibraryFolder(path: '/music', trackCount: 3),
        LibraryFolder(path: '/music/rock', trackCount: 2),
        LibraryFolder(path: '/music/rock/live', trackCount: 4),
      ],
    );
    expect(result, {'/music': 9});
  });

  test('/music does not match /music2 (and vice versa)', () async {
    final result = await totals(
      ['/music', '/music2'],
      const [
        LibraryFolder(path: '/music', trackCount: 3),
        LibraryFolder(path: '/music/rock', trackCount: 2),
        LibraryFolder(path: '/music2', trackCount: 10),
        LibraryFolder(path: '/music2/jazz', trackCount: 1),
        LibraryFolder(path: '/music-old', trackCount: 100),
      ],
    );
    expect(result, {'/music': 5, '/music2': 11});
  });

  test('folders outside every root are ignored', () async {
    final result = await totals(
      ['/music'],
      const [LibraryFolder(path: '/other', trackCount: 7)],
    );
    expect(result, {'/music': 0});
  });

  test('no configured roots gives an empty map', () async {
    final result = await totals([], const [
      LibraryFolder(path: '/music', trackCount: 3),
    ]);
    expect(result, isEmpty);
  });

  test('libraryOverviewProvider aggregates counts and shelves', () async {
    final repo = FakeLibraryRepository(
      tracks: [for (var i = 0; i < 4; i++) Track(id: '$i', title: 'T$i')],
      albumCount: 2,
      artistCount: 3,
    )..favoriteIds.add('1');
    final container = createContainer(library: repo);

    final overview = await container.read(libraryOverviewProvider.future);

    expect(overview.trackCount, 4);
    expect(overview.albumCount, 2);
    expect(overview.artistCount, 3);
    expect(overview.recent, hasLength(4));
    expect(overview.favorites.map((t) => t.id), ['1']);
  });
}
