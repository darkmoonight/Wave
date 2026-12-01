import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

export 'package:wave/core/di/core_providers.dart';
export 'package:wave/core/settings/settings_notifier.dart'
    show SettingsNotifier, settingsNotifierProvider;

final appVersionProvider = FutureProvider<String>((ref) async {
  final packageInfo = await PackageInfo.fromPlatform();
  return packageInfo.version;
});
