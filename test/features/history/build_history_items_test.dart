import 'package:flutter_test/flutter_test.dart';
import 'package:wave/domain/entities/history_entry.dart';
import 'package:wave/features/history/application/history_notifiers.dart';
import 'package:wave/i18n/strings.g.dart';

int _id = 0;

HistoryEntry entry(String kind, String id, {DateTime? at, String? title}) =>
    HistoryEntry(
      id: ++_id,
      sourceKind: kind,
      sourceId: id,
      title: title ?? id,
      playedAt: at ?? DateTime.now(),
    );

String describe(HistoryItem i) => switch (i) {
  HistoryHeaderItem(:final titleKey) => '#$titleKey',
  HistoryRowItem(:final row, :final trailing) =>
    '${row.sourceKind}:${row.sourceId}${trailing != null ? ' $trailing' : ''}',
};

void main() {
  setUp(() {
    LocaleSettings.setLocaleSync(AppLocale.enUs);
  });

  group('historyBucket', () {
    final now = DateTime(2026, 6, 15, 12);

    test('same calendar day is today, even late at night', () {
      expect(historyBucket(DateTime(2026, 6, 15, 0, 1), now), 'today');
      expect(historyBucket(DateTime(2026, 6, 15, 23, 59), now), 'today');
    });

    test('previous calendar day is yesterday', () {
      expect(historyBucket(DateTime(2026, 6, 14, 23, 59), now), 'yesterday');
    });

    test('2..6 days ago is this week', () {
      expect(historyBucket(DateTime(2026, 6, 13), now), 'thisWeek');
      expect(historyBucket(DateTime(2026, 6, 9), now), 'thisWeek');
    });

    test('7+ days ago is earlier', () {
      expect(historyBucket(DateTime(2026, 6, 8), now), 'earlier');
      expect(historyBucket(DateTime(2025, 1, 1), now), 'earlier');
    });

    test('future timestamps count as today', () {
      expect(historyBucket(DateTime(2026, 6, 20), now), 'today');
    });
  });

  group('topEntries', () {
    test('counts per kind+id, sorts by count, keeps first row', () {
      final rows = [
        entry('local', 'a'),
        entry('local', 'b'),
        entry('local', 'b'),
        entry('local', 'b'),
        entry('local', 'a'),
        entry('local', 'c'),
        entry('radio', 'r'),
      ];
      final top = topEntries(rows, {'local'});
      expect(top.map((e) => e.row.sourceId), ['b', 'a', 'c']);
      expect(top.map((e) => e.count), [3, 2, 1]);
      expect(top.first.row, same(rows[1]));
    });

    test('respects the limit and kind filter', () {
      final rows = [for (var i = 0; i < 10; i++) entry('local', '$i')];
      expect(topEntries(rows, {'local'}, limit: 3), hasLength(3));
      expect(topEntries(rows, {'radio'}), isEmpty);
    });

    test('same id under different kinds is counted separately', () {
      final rows = [entry('local', 'x'), entry('remote', 'x')];
      expect(topEntries(rows, {'local', 'remote'}), hasLength(2));
    });
  });

  group('buildHistoryItems', () {
    test('empty history yields no items', () {
      expect(buildHistoryItems(const []), isEmpty);
    });

    test('builds top sections then recency buckets', () {
      final now = DateTime.now();
      final rows = [
        entry('local', 'a', at: now),
        entry('local', 'a', at: now.subtract(const Duration(days: 1))),
        entry('radio', 'r', at: now.subtract(const Duration(days: 3))),
        entry('fm', '101700', at: now.subtract(const Duration(days: 30))),
      ];
      final out = buildHistoryItems(rows).map(describe).toList();
      expect(out, [
        '#topTracks',
        'local:a ×2',
        '#topStations',
        'radio:r ×1',
        'fm:101700 ×1',
        '#today',
        'local:a',
        '#yesterday',
        'local:a',
        '#thisWeek',
        'radio:r',
        '#earlier',
        'fm:101700',
      ]);
    });

    test('omits top sections that have no matching kinds', () {
      final rows = [entry('radio', 'r')];
      final out = buildHistoryItems(rows).map(describe).toList();
      expect(out.first, '#topStations');
      expect(out, isNot(contains('#topTracks')));
    });

    test('times-played trailing uses the localized count format', () {
      final rows = [for (var i = 0; i < 5; i++) entry('local', 'a')];
      final item = buildHistoryItems(rows)[1] as HistoryRowItem;
      expect(item.trailing, '×5');
    });
  });
}
