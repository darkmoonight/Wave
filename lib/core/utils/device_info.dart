import 'package:device_info_plus/device_info_plus.dart';
import 'package:wave/core/utils/debug_log.dart';

/// Cached Android device capabilities used for theme and layout decisions.
class DeviceFeature {
  DeviceFeature._internal();

  static final DeviceFeature _singleton = DeviceFeature._internal();
  factory DeviceFeature() => _singleton;

  final _deviceInfoPlugin = DeviceInfoPlugin();
  AndroidDeviceInfo? _androidDeviceInfo;
  bool? _isEdgeToEdgeAvailableCache;

  /// Loads Android device info and edge-to-edge support once at startup.
  Future<void> init() async {
    try {
      _androidDeviceInfo = await _deviceInfoPlugin.androidInfo;
      _isEdgeToEdgeAvailableCache =
          _androidDeviceInfo != null && _androidDeviceInfo!.version.sdkInt > 28;
    } catch (e) {
      Log.w('DeviceFeature', 'init failed', e);
      _isEdgeToEdgeAvailableCache = false;
    }
  }

  /// Whether transparent navigation bars are supported on this device.
  bool isEdgeToEdgeAvailable() => _isEdgeToEdgeAvailableCache ?? false;
}
