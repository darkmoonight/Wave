import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:audio_metadata_reader/audio_metadata_reader.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:wave/core/utils/debug_log.dart';
import 'package:wave/domain/entities/scan_progress.dart';

/// Tags and file info extracted from one audio file during a scan.
class ScannedTrack {
  const ScannedTrack({
    required this.trackId,
    required this.title,
    required this.artist,
    required this.album,
    required this.genre,
    required this.folderPath,
    required this.sourcePath,
    this.durationMs,
    this.artworkPath,
    this.trackNumber,
    this.year,
  });

  final String trackId;
  final String title;
  final String artist;
  final String album;
  final String genre;
  final String folderPath;
  final String sourcePath;
  final int? durationMs;
  final String? artworkPath;
  final int? trackNumber;
  final int? year;
}

const _audioExtensions = {
  '.mp3',
  '.flac',
  '.m4a',
  '.aac',
  '.ogg',
  '.opus',
  '.wav',
  '.wma',
  '.aiff',
  '.alac',
};

const _isolateBatchSize = 20;

/// Longest edge of cached cover art; the UI never draws covers larger.
const artworkMaxEdge = 512;

/// Re-encodes [bytes] as a JPEG no larger than [maxEdge] on its longest side.
/// Returns the original bytes when they are already small or undecodable.
/// Pure Dart, so it runs inside the scan isolate (no `dart:ui`).
Uint8List downscaleArtwork(Uint8List bytes, {int maxEdge = artworkMaxEdge}) {
  final img.Image? decoded;
  try {
    decoded = img.decodeImage(bytes);
  } catch (e) {
    Log.w('LocalMediaScanner', 'artwork decode failed', e);
    return bytes;
  }
  if (decoded == null) return bytes;
  if (decoded.width <= maxEdge && decoded.height <= maxEdge) return bytes;
  final resized = decoded.width >= decoded.height
      ? img.copyResize(
          decoded,
          width: maxEdge,
          interpolation: img.Interpolation.average,
        )
      : img.copyResize(
          decoded,
          height: maxEdge,
          interpolation: img.Interpolation.average,
        );
  return img.encodeJpg(resized, quality: 85);
}

/// Parses metadata, hashes identity/artwork, and writes cover art synchronously.
/// Safe to call from a background isolate via [Isolate.run].
ScannedTrack? scanFileSync(
  String path,
  String artworkDirPath,
  int minTrackSeconds,
) {
  final file = File(path);
  final meta = readMetadata(file, getImage: true);
  final duration = meta.duration;
  if (duration != null && duration.inSeconds < minTrackSeconds) {
    return null;
  }

  String? artworkPath;
  final pictures = meta.pictures;
  if (pictures.isNotEmpty) {
    final bytes = pictures.first.bytes;
    if (bytes.isNotEmpty) {
      final hash = sha1.convert(bytes).toString();
      final out = File(p.join(artworkDirPath, '$hash.jpg'));
      if (!out.existsSync()) {
        out.writeAsBytesSync(
          downscaleArtwork(Uint8List.fromList(bytes)),
          flush: false,
        );
      }
      artworkPath = out.path;
    }
  }

  final title = (meta.title?.trim().isNotEmpty == true)
      ? meta.title!.trim()
      : p.basenameWithoutExtension(path);
  final artist = meta.artist?.trim() ?? '';
  final album = meta.album?.trim() ?? '';
  final genre = meta.genres.isNotEmpty ? meta.genres.first : '';

  return ScannedTrack(
    trackId: sha1.convert(path.codeUnits).toString(),
    title: title,
    artist: artist,
    album: album,
    genre: genre,
    folderPath: p.dirname(path),
    sourcePath: path,
    durationMs: duration?.inMilliseconds,
    artworkPath: artworkPath,
    trackNumber: meta.trackNumber,
    year: meta.year?.year,
  );
}

/// Walks library folders and extracts track metadata and artwork.
class LocalMediaScanner {
  Stream<ScanProgress> scanFolders(
    List<String> folders, {
    List<String> excluded = const [],
    int minTrackSeconds = 30,
    Future<void> Function(List<ScannedTrack> batch)? onBatch,
  }) async* {
    final files = <File>[];
    for (final folder in folders) {
      final dir = Directory(folder);
      if (!await dir.exists()) continue;
      await for (final entity in dir.list(
        recursive: true,
        followLinks: false,
      )) {
        if (entity is! File) continue;
        final path = entity.path;
        if (isExcluded(path, excluded)) continue;
        if (!_audioExtensions.contains(p.extension(path).toLowerCase())) {
          continue;
        }
        files.add(entity);
      }
    }

    final artworkDir = Directory(
      p.join((await getApplicationSupportDirectory()).path, 'artwork'),
    );
    if (!await artworkDir.exists()) {
      await artworkDir.create(recursive: true);
    }

    final batch = <ScannedTrack>[];
    Object? lastError;
    for (var i = 0; i < files.length; i += _isolateBatchSize) {
      final end = (i + _isolateBatchSize < files.length)
          ? i + _isolateBatchSize
          : files.length;
      final chunkPaths = [for (var j = i; j < end; j++) files[j].path];
      yield ScanProgress(
        processed: i,
        total: files.length,
        currentPath: chunkPaths.first,
      );
      try {
        final artworkDirPath = artworkDir.path;
        final results = await Isolate.run(
          () => [
            for (final path in chunkPaths)
              scanFileSync(path, artworkDirPath, minTrackSeconds),
          ],
        );
        for (final scanned in results) {
          if (scanned != null) batch.add(scanned);
        }
        if (batch.length >= 40) {
          final chunk = List<ScannedTrack>.of(batch);
          batch.clear();
          if (onBatch != null) await onBatch(chunk);
        }
      } catch (e) {
        lastError = e;
        Log.w(
          'LocalMediaScanner',
          'skipped batch starting ${chunkPaths.first}',
          e,
        );
      }
    }
    if (batch.isNotEmpty && onBatch != null) {
      await onBatch(batch);
    }
    yield ScanProgress(
      processed: files.length,
      total: files.length,
      error: lastError,
    );
  }

  /// True when [path] is an excluded folder or lives inside one.
  @visibleForTesting
  static bool isExcluded(String path, List<String> excluded) {
    for (final e in excluded) {
      if (e.isEmpty) continue;
      if (p.equals(e, path) || p.isWithin(e, path)) return true;
    }
    return false;
  }
}
