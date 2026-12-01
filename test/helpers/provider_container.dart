import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:wave/core/di/core_providers.dart';
import 'package:wave/domain/entities/app_settings.dart';
import 'package:wave/domain/repositories/history_repository.dart';
import 'package:wave/domain/repositories/library_repository.dart';
import 'package:wave/domain/repositories/radio_repository.dart';
import 'package:wave/domain/repositories/settings_repository.dart';

import 'fakes.dart';

/// Creates a [ProviderContainer] with the common repository / settings
/// overrides and registers its disposal with the current test.
///
/// Any argument left null falls back to a fresh in-memory fake.
ProviderContainer createContainer({
  AppSettings settings = const AppSettings(),
  SettingsRepository? settingsRepository,
  LibraryRepository? library,
  RadioRepository? radio,
  HistoryRepository? history,
  List<Override> overrides = const [],
}) {
  final container = ProviderContainer(
    overrides: [
      initialSettingsProvider.overrideWithValue(settings),
      settingsRepositoryProvider.overrideWithValue(
        settingsRepository ?? FakeSettingsRepository(settings),
      ),
      libraryRepositoryProvider.overrideWithValue(
        library ?? FakeLibraryRepository(),
      ),
      radioRepositoryProvider.overrideWithValue(radio ?? FakeRadioRepository()),
      historyRepositoryProvider.overrideWithValue(
        history ?? FakeHistoryRepository(),
      ),
      ...overrides,
    ],
  );
  addTearDown(container.dispose);
  return container;
}
