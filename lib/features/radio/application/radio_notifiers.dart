import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wave/core/audio/playback_controller.dart';
import 'package:wave/app/di/provider_refs.dart';
import 'package:wave/core/utils/riverpod_cache.dart';
import 'package:wave/domain/entities/playable_source.dart';
import 'package:wave/domain/entities/radio_country.dart';
import 'package:wave/domain/entities/radio_language.dart';
import 'package:wave/domain/entities/radio_station.dart';
import 'package:wave/domain/entities/radio_tag.dart';

/// Top clicked stations worldwide.
final radioTopProvider = FutureProvider<List<RadioStation>>(
  (ref) => ref.watch(radioRepositoryProvider).topStations(),
);

/// Stations near the user: settings country code or device locale.
final radioNearbyProvider = FutureProvider<List<RadioStation>>((ref) {
  final countryCode = ref.watch(
    settingsProvider.select((s) => s.radioCountryCode),
  );
  final code = countryCode ?? ui.PlatformDispatcher.instance.locale.countryCode;
  final repo = ref.watch(radioRepositoryProvider);
  if (code == null || code.isEmpty) return repo.topStations();
  return repo.byCountry(code);
});

final radioCountriesProvider = FutureProvider<List<RadioCountry>>((ref) async {
  final list = await ref.watch(radioRepositoryProvider).countries();
  return list.where((c) => c.name.isNotEmpty).toList()
    ..sort((a, b) => b.stationCount.compareTo(a.stationCount));
});

final radioLanguagesProvider = FutureProvider<List<RadioLanguage>>((ref) async {
  final list = await ref.watch(radioRepositoryProvider).languages();
  return list.where((l) => l.name.isNotEmpty).toList()
    ..sort((a, b) => b.stationCount.compareTo(a.stationCount));
});

final radioTagsProvider = FutureProvider<List<RadioTag>>((ref) async {
  final list = await ref.watch(radioRepositoryProvider).tags();
  return list.where((t) => t.name.isNotEmpty).toList()
    ..sort((a, b) => b.stationCount.compareTo(a.stationCount));
});

final radioFavoritesProvider = FutureProvider<List<RadioStation>>(
  (ref) => ref.watch(radioRepositoryProvider).favorites(),
);

final radioHistoryProvider = FutureProvider<List<RadioStation>>(
  (ref) => ref.watch(radioRepositoryProvider).history(),
);

/// Set of favorite station uuids, for quick membership checks in lists.
final radioFavoriteIdsProvider = Provider<Set<String>>((ref) {
  final favs = ref.watch(radioFavoritesProvider).asData?.value ?? const [];
  return {for (final s in favs) s.uuid};
});

final radioByCountryProvider = FutureProvider.autoDispose
    .family<List<RadioStation>, String>((ref, code) {
      ref.cacheFor(const Duration(seconds: 60));
      return ref.watch(radioRepositoryProvider).byCountry(code);
    });

final radioByLanguageProvider = FutureProvider.autoDispose
    .family<List<RadioStation>, String>((ref, language) {
      ref.cacheFor(const Duration(seconds: 60));
      return ref.watch(radioRepositoryProvider).byLanguage(language);
    });

final radioByTagProvider = FutureProvider.autoDispose
    .family<List<RadioStation>, String>((ref, tag) {
      ref.cacheFor(const Duration(seconds: 60));
      return ref.watch(radioRepositoryProvider).byTag(tag);
    });

final radioSearchProvider = FutureProvider.autoDispose
    .family<List<RadioStation>, String>((ref, query) {
      if (query.trim().isEmpty) return const <RadioStation>[];
      return ref.watch(radioRepositoryProvider).search(query.trim());
    });

/// Non-UI radio operations; widgets reach it via [radioActionsProvider].
class RadioActions {
  const RadioActions(this._ref);

  final Ref _ref;

  /// Plays [station] with [queue] as the surrounding list.
  Future<void> playStation(
    RadioStation station, {
    List<RadioStation> queue = const [],
  }) {
    final sources = <PlayableSource>[
      for (final s in queue.isEmpty ? [station] : queue) InternetRadioSource(s),
    ];
    return _ref
        .read(playbackControllerProvider.notifier)
        .play(InternetRadioSource(station), queue: sources);
  }

  /// Adds or removes [station] from favorites and refreshes dependents.
  Future<void> toggleFavorite(
    RadioStation station, {
    required bool isFavorite,
  }) async {
    final repo = _ref.read(radioRepositoryProvider);
    if (isFavorite) {
      await repo.removeFavorite(station.uuid);
    } else {
      await repo.addFavorite(station);
    }
    _ref.invalidate(radioFavoritesProvider);
  }

  /// Refreshes every radio list that may have changed after a mutation.
  void invalidateLocal() {
    _ref.invalidate(radioFavoritesProvider);
    _ref.invalidate(radioHistoryProvider);
  }
}

final radioActionsProvider = Provider<RadioActions>(RadioActions.new);
