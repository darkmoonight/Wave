import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wave/core/audio/wave_audio_handler.dart';
import 'package:wave/core/settings/settings_notifier.dart';
import 'package:wave/domain/entities/app_settings.dart';
import 'package:wave/domain/repositories/fm_repository.dart';
import 'package:wave/domain/repositories/history_repository.dart';
import 'package:wave/domain/repositories/library_repository.dart';
import 'package:wave/domain/repositories/music_catalog_repository.dart';
import 'package:wave/domain/repositories/radio_repository.dart';
import 'package:wave/domain/repositories/settings_repository.dart';

/// Alias for [settingsNotifierProvider] so existing call sites keep working.
final settingsProvider = settingsNotifierProvider;

/// Settings loaded at startup; overridden by the app in `ProviderScope`.
final initialSettingsProvider = Provider<AppSettings>((ref) {
  throw UnimplementedError('override in app');
});

/// Settings persistence; overridden in `appOverrides`.
final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  throw UnimplementedError('override in app');
});

/// Local library storage and scanning; overridden in `appOverrides`.
final libraryRepositoryProvider = Provider<LibraryRepository>((ref) {
  throw UnimplementedError('override in app');
});

/// Playback history storage; overridden in `appOverrides`.
final historyRepositoryProvider = Provider<HistoryRepository>((ref) {
  throw UnimplementedError('override in app');
});

/// Internet radio catalog and favorites; overridden in `appOverrides`.
final radioRepositoryProvider = Provider<RadioRepository>((ref) {
  throw UnimplementedError('override in app');
});

/// Online music catalog across providers; overridden in `appOverrides`.
final musicCatalogRepositoryProvider = Provider<MusicCatalogRepository>((ref) {
  throw UnimplementedError('override in app');
});

/// FM tuner / stream fallback access; overridden in `appOverrides`.
final fmRepositoryProvider = Provider<FmRepository>((ref) {
  throw UnimplementedError('override in app');
});

/// System audio handler created at startup; overridden in `appOverrides`.
final audioHandlerProvider = Provider<WaveAudioHandler>((ref) {
  throw UnimplementedError('override in app');
});
