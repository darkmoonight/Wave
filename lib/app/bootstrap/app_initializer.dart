import 'dart:io';
import 'dart:ui';

import 'package:flutter_displaymode/flutter_displaymode.dart';
import 'package:isar_community/isar.dart';
import 'package:wave/app/bootstrap/app_bootstrap.dart';
import 'package:wave/data/local/isar_schemas.dart';
import 'package:wave/core/utils/debug_log.dart';
import 'package:wave/core/utils/device_info.dart';
import 'package:wave/data/models/db.dart';
import 'package:wave/i18n/locale_utils.dart';

/// One-time startup: DB, locale, and platform hooks.
class AppInitializer {
  static Future<AppBootstrap> initialize() async {
    final isarBootstrap = await _initializeIsar();
    if (Platform.isAndroid) {
      await _setOptimalDisplayMode();
    }
    final deviceFeature = DeviceFeature();
    await deviceFeature.init();
    return AppBootstrap(
      isar: isarBootstrap.isar,
      settings: isarBootstrap.settings,
      deviceFeature: deviceFeature,
    );
  }

  static Future<({Isar isar, Settings settings})> _initializeIsar() async {
    final isar = await openWaveIsar();

    var settings = await isar.settings.where().findFirst() ?? Settings();
    final seeded = seedDefaultSettings(
      settings,
      PlatformDispatcher.instance.locale,
    );
    if (seeded) {
      await isar.writeTxn(() => isar.settings.put(settings));
    }

    final appLocale = appLocaleFromLanguageCode(settings.language);
    await applyAppLocale(appLocale);

    return (isar: isar, settings: settings);
  }

  /// Seeds first-run defaults from the device locale. Returns true if mutated.
  static bool seedDefaultSettings(Settings settings, Locale locale) {
    var changed = false;
    if (settings.language == null || settings.language!.isEmpty) {
      final country = locale.countryCode;
      settings.language = country != null && country.isNotEmpty
          ? '${locale.languageCode}_$country'
          : locale.languageCode;
      changed = true;
    }
    return changed;
  }

  static Future<void> _setOptimalDisplayMode() async {
    try {
      final supported = await FlutterDisplayMode.supported;
      final active = await FlutterDisplayMode.active;
      final sameResolution =
          supported
              .where(
                (m) => m.width == active.width && m.height == active.height,
              )
              .toList()
            ..sort((a, b) => b.refreshRate.compareTo(a.refreshRate));
      final mostOptimalMode = sameResolution.isNotEmpty
          ? sameResolution.first
          : active;
      await FlutterDisplayMode.setPreferredMode(mostOptimalMode);
    } catch (e) {
      Log.w('DisplayMode', 'set preferred mode failed', e);
    }
  }
}
