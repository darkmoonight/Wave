import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wave/core/audio/playback_controller.dart';
import 'package:wave/core/di/core_providers.dart';
import 'package:wave/domain/entities/fm_station.dart';
import 'package:wave/domain/entities/history_entry.dart';
import 'package:wave/domain/entities/playable_source.dart';
import 'package:wave/features/library/application/library_notifiers.dart';
import 'package:wave/i18n/tr.dart';

/// Latest play history rows, newest first.
final historyProvider = FutureProvider<List<HistoryEntry>>(
  (ref) => ref.watch(historyRepositoryProvider).recent(),
);

/// An aggregated "top played" entry.
class TopEntry {
  const TopEntry({required this.row, required this.count});

  final HistoryEntry row;
  final int count;
}

/// Most-played entries of [kinds] derived from [rows].
List<TopEntry> topEntries(
  List<HistoryEntry> rows,
  Set<String> kinds, {
  int limit = 5,
}) {
  final counts = <String, int>{};
  final first = <String, HistoryEntry>{};
  for (final r in rows.where((r) => kinds.contains(r.sourceKind))) {
    final key = '${r.sourceKind}:${r.sourceId}';
    counts[key] = (counts[key] ?? 0) + 1;
    first.putIfAbsent(key, () => r);
  }
  final keys = counts.keys.toList()
    ..sort((a, b) => counts[b]!.compareTo(counts[a]!));
  return [
    for (final k in keys.take(limit))
      TopEntry(row: first[k]!, count: counts[k]!),
  ];
}

/// Recency bucket key for [playedAt] ('today', 'yesterday', ...).
String historyBucket(DateTime playedAt, [DateTime? now]) {
  final n = now ?? DateTime.now();
  final today = DateTime(n.year, n.month, n.day);
  final day = DateTime(playedAt.year, playedAt.month, playedAt.day);
  final diff = today.difference(day).inDays;
  if (diff <= 0) return 'today';
  if (diff == 1) return 'yesterday';
  if (diff < 7) return 'thisWeek';
  return 'earlier';
}

/// One flattened row of the history list (header or entry).
sealed class HistoryItem {
  const HistoryItem();
}

/// Section header row in the flattened history list.
class HistoryHeaderItem extends HistoryItem {
  const HistoryHeaderItem(this.titleKey);
  final String titleKey;
}

/// History entry row with an optional trailing label.
class HistoryRowItem extends HistoryItem {
  const HistoryRowItem(this.row, {this.trailing});
  final HistoryEntry row;
  final String? trailing;
}

/// Flattens [rows] into headers, top entries and recency buckets.
List<HistoryItem> buildHistoryItems(List<HistoryEntry> rows) {
  final topTracks = topEntries(rows, {'local', 'remote'});
  final topStations = topEntries(rows, {'radio', 'fm'});
  final now = DateTime.now();

  final groups = <String, List<HistoryEntry>>{};
  for (final r in rows) {
    groups.putIfAbsent(historyBucket(r.playedAt, now), () => []).add(r);
  }

  final items = <HistoryItem>[];
  if (topTracks.isNotEmpty) {
    items.add(const HistoryHeaderItem('topTracks'));
    for (final e in topTracks) {
      items.add(
        HistoryRowItem(e.row, trailing: t.times_played(count: e.count)),
      );
    }
  }
  if (topStations.isNotEmpty) {
    items.add(const HistoryHeaderItem('topStations'));
    for (final e in topStations) {
      items.add(
        HistoryRowItem(e.row, trailing: t.times_played(count: e.count)),
      );
    }
  }
  for (final key in const ['today', 'yesterday', 'thisWeek', 'earlier']) {
    final group = groups[key];
    if (group == null) continue;
    items.add(HistoryHeaderItem(key));
    for (final r in group) {
      items.add(HistoryRowItem(r));
    }
  }
  return items;
}

/// Flattened history list items, recomputed only when [historyProvider] changes.
final historyItemsProvider = Provider<AsyncValue<List<HistoryItem>>>(
  (ref) => ref.watch(historyProvider).whenData(buildHistoryItems),
);

/// Replays a history [row]; returns false when it cannot be resolved.
Future<bool> playHistoryRow(Ref ref, HistoryEntry row) async {
  final controller = ref.read(playbackControllerProvider.notifier);
  switch (row.sourceKind) {
    case 'local':
      final tracks = await ref.read(libraryTracksProvider.future);
      final match = tracks.where((t) => t.id == row.sourceId).firstOrNull;
      if (match == null) return false;
      await controller.play(LocalTrackSource(match));
      return true;
    case 'radio':
      final station = await ref
          .read(radioRepositoryProvider)
          .stationByUuid(row.sourceId);
      if (station == null) return false;
      await controller.play(InternetRadioSource(station));
      return true;
    case 'remote':
      final source = ref.read(historyRepositoryProvider).sourceFor(row);
      if (source == null) return false;
      await controller.play(source);
      return true;
    case 'fm':
      final khz = int.tryParse(row.sourceId.replaceFirst('fm:', ''));
      if (khz == null) return false;
      final source =
          ref.read(historyRepositoryProvider).sourceFor(row) ??
          FmSource(FmStation(frequencyKhz: khz, name: row.title));
      await controller.play(source);
      return true;
    default:
      return false;
  }
}

/// Provider handle so widgets can replay history rows without a [Ref].
final historyPlayerProvider = Provider<Future<bool> Function(HistoryEntry)>(
  (ref) =>
      (row) => playHistoryRow(ref, row),
);
