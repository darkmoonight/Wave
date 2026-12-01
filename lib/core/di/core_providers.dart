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

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  throw UnimplementedError('override in app');
});

final libraryRepositoryProvider = Provider<LibraryRepository>((ref) {
  throw UnimplementedError('override in app');
});

final historyRepositoryProvider = Provider<HistoryRepository>((ref) {
  throw UnimplementedError('override in app');
});

final radioRepositoryProvider = Provider<RadioRepository>((ref) {
  throw UnimplementedError('override in app');
});

final musicCatalogRepositoryProvider = Provider<MusicCatalogRepository>((ref) {
  throw UnimplementedError('override in app');
});

final fmRepositoryProvider = Provider<FmRepository>((ref) {
  throw UnimplementedError('override in app');
});

final audioHandlerProvider = Provider<WaveAudioHandler>((ref) {
  throw UnimplementedError('override in app');
});
