import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wave/core/settings/settings_notifier.dart';
import 'package:wave/domain/entities/app_settings.dart';

/// Loads current settings, applies [mutate], and persists via [SettingsNotifier].
Future<void> persistSettings(
  Ref ref,
  AppSettings Function(AppSettings) mutate,
) => ref.read(settingsNotifierProvider.notifier).update(mutate);
