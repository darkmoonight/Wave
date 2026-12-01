import 'package:isar_community/isar.dart';
import 'package:wave/core/utils/device_info.dart';
import 'package:wave/data/models/db.dart';

/// Immutable startup context created during app initialization.
class AppBootstrap {
  const AppBootstrap({
    required this.isar,
    required this.settings,
    required this.deviceFeature,
  });

  /// Local database opened before the first frame.
  final Isar isar;

  /// Persisted user settings loaded at startup.
  final Settings settings;

  /// Device capabilities probed once at startup.
  final DeviceFeature deviceFeature;
}
