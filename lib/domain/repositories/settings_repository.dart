import 'package:wave/domain/entities/app_settings.dart';

/// Loads and saves [AppSettings].
abstract interface class SettingsRepository {
  Future<AppSettings> load();
  Future<void> save(AppSettings settings);
}
