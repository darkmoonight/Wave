import 'package:dio/dio.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:wave/app/bootstrap/app_bootstrap.dart';
import 'package:wave/app/di/bootstrap_providers.dart';
import 'package:wave/core/audio/wave_audio_handler.dart';
import 'package:wave/core/di/core_providers.dart';
import 'package:wave/core/network/network_providers.dart';
import 'package:wave/core/utils/device_info.dart';
import 'package:wave/data/datasources/local_media_scanner.dart';
import 'package:wave/data/datasources/radio_browser_api.dart';
import 'package:wave/data/mappers/domain_mapper.dart';
import 'package:wave/data/providers/audius_provider.dart';
import 'package:wave/data/providers/music_provider_registry.dart';
import 'package:wave/data/repositories/history_repository.dart';
import 'package:wave/data/repositories/library_repository.dart';
import 'package:wave/data/repositories/radio_repository.dart';
import 'package:wave/data/repositories/settings_repository.dart';
import 'package:wave/data/repositories/stream_fm_repository.dart';

/// Radio Browser API client built on the shared [dioProvider]; closed on dispose.
final radioBrowserApiProvider = Provider<RadioBrowserApi>((ref) {
  final api = RadioBrowserApi(dio: ref.watch(dioProvider));
  ref.onDispose(api.close);
  return api;
});

/// JSON-accepting client for Audius, derived from the shared [dioProvider]
/// options so base timeouts stay in one place without sharing mutable headers.
final audiusDioProvider = Provider<Dio>((ref) {
  final base = ref.watch(dioProvider).options;
  final dio = Dio(
    base.copyWith(headers: {...base.headers, 'Accept': 'application/json'}),
  );
  ref.onDispose(dio.close);
  return dio;
});

/// Registry of online music backends (currently Audius); backs `musicCatalogRepositoryProvider`.
final musicProviderRegistryProvider = Provider<MusicProviderRegistry>((ref) {
  final registry = MusicProviderRegistry(
    providers: [AudiusProvider(dio: ref.watch(audiusDioProvider))],
  );
  ref.onDispose(registry.close);
  return registry;
});

/// Scanner that indexes audio files from the configured library folders.
final localMediaScannerProvider = Provider<LocalMediaScanner>(
  (ref) => LocalMediaScanner(),
);

/// Wires the concrete data layer into the stubs declared in
/// `core/di/core_providers.dart`.
List<Override> appOverrides({
  required AppBootstrap bootstrap,
  required WaveAudioHandler audioHandler,
  required CacheManager artworkCache,
}) => [
  bootstrapProvider.overrideWithValue(bootstrap),
  initialSettingsProvider.overrideWithValue(
    DomainMapper.settingsToDomain(bootstrap.settings),
  ),
  audioHandlerProvider.overrideWithValue(audioHandler),
  artworkCacheProvider.overrideWithValue(artworkCache),
  deviceFeatureProvider.overrideWithValue(bootstrap.deviceFeature),
  settingsRepositoryProvider.overrideWith(
    (ref) => IsarSettingsRepository(ref.watch(isarProvider)),
  ),
  libraryRepositoryProvider.overrideWith(
    (ref) => IsarLibraryRepository(
      ref.watch(isarProvider),
      scanner: ref.watch(localMediaScannerProvider),
    ),
  ),
  historyRepositoryProvider.overrideWith(
    (ref) => IsarHistoryRepository(ref.watch(isarProvider)),
  ),
  musicCatalogRepositoryProvider.overrideWith(
    (ref) => ref.watch(musicProviderRegistryProvider),
  ),
  radioRepositoryProvider.overrideWith((ref) {
    final repo = RadioBrowserRepository(
      ref.watch(isarProvider),
      ref.watch(radioBrowserApiProvider),
      settings: ref.read(settingsProvider),
    );
    ref.listen(
      settingsProvider.select(
        (s) => (
          hideBrokenStations: s.hideBrokenStations,
          minBitrate: s.minBitrate,
          codecFilter: s.codecFilter,
        ),
      ),
      (_, _) => repo.updateSettings(ref.read(settingsProvider)),
    );
    return repo;
  }),
  fmRepositoryProvider.overrideWith(
    (ref) => StreamFmRepository(
      ref.watch(isarProvider),
      ref.watch(radioBrowserApiProvider),
      readSettings: () => ref.read(settingsProvider),
    ),
  ),
];
