import 'package:isar_community/isar.dart';
import 'package:wave/data/datasources/local_media_scanner.dart';
import 'package:wave/data/models/db.dart';
import 'package:wave/domain/entities/scan_progress.dart';

/// Scans folders with [LocalMediaScanner] and upserts the results into Isar.
class LibraryScanService {
  LibraryScanService(this._isar, this._scanner);

  final Isar _isar;
  final LocalMediaScanner _scanner;

  Stream<ScanProgress>? _activeScan;

  Stream<ScanProgress>? get activeScan => _activeScan;

  Future<void> scanFolders(List<String> folders) async {
    await scanFoldersWithProgress(
      folders,
      excluded: const [],
      minTrackSeconds: 30,
    ).drain();
  }

  Stream<ScanProgress> scanFoldersWithProgress(
    List<String> folders, {
    List<String> excluded = const [],
    int minTrackSeconds = 30,
  }) {
    final controller = _scanner.scanFolders(
      folders,
      excluded: excluded,
      minTrackSeconds: minTrackSeconds,
      onBatch: (batch) async {
        await _isar.writeTxn(() async {
          final existing = await _isar.trackDbs
              .filter()
              .anyOf(
                batch.map((t) => t.trackId),
                (q, id) => q.trackIdEqualTo(id),
              )
              .findAll();
          final byId = {for (final row in existing) row.trackId: row};
          final now = DateTime.now();
          final rows = <TrackDb>[];
          for (final t in batch) {
            final row = byId[t.trackId] ?? TrackDb();
            row.trackId = t.trackId;
            row.title = t.title;
            row.artist = t.artist;
            row.album = t.album;
            row.genre = t.genre;
            row.folderPath = t.folderPath;
            row.sourcePath = t.sourcePath;
            row.durationMs = t.durationMs;
            row.artworkPath = t.artworkPath;
            row.trackNumber = t.trackNumber;
            row.year = t.year;
            row.indexedAt ??= now;
            rows.add(row);
          }
          await _isar.trackDbs.putAll(rows);
        });
      },
    );
    _activeScan = controller;
    return controller;
  }
}
