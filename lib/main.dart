import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/app.dart';
import 'package:wave/app/bootstrap/app_initializer.dart';
import 'package:wave/app/bootstrap/audio_bootstrap.dart';
import 'package:wave/app/di/app_overrides.dart';
import 'package:wave/core/network/resilient_http.dart';
import 'package:wave/core/network/validating_image_cache.dart';
import 'package:wave/core/utils/debug_log.dart';
import 'package:wave/data/mappers/domain_mapper.dart';

/// Entry point: installs global error hooks, bootstraps dependencies, and runs [WaveApp].
void main() {
  unawaited(
    runZonedGuarded(
      () async {
        WidgetsFlutterBinding.ensureInitialized();
        // Every Dart HttpClient (artUri, fonts, just_audio proxy) gets DoH.
        HttpOverrides.global = ResilientHttpOverrides();

        FlutterError.onError = (details) {
          FlutterError.presentError(details);
          _reportError('FlutterError', details.exception, details.stack);
        };
        PlatformDispatcher.instance.onError = (error, stack) {
          _reportError('PlatformDispatcher', error, stack);
          return true;
        };

        final bootstrap = await AppInitializer.initialize();
        final artworkCache = createWaveArtworkCache();
        final audioHandler = await initializeAudio(
          artworkCache: artworkCache,
          settings: DomainMapper.settingsToDomain(bootstrap.settings),
        );

        runApp(
          ProviderScope(
            // Surface network errors immediately instead of retrying with backoff.
            retry: (_, _) => null,
            overrides: appOverrides(
              bootstrap: bootstrap,
              audioHandler: audioHandler,
              artworkCache: artworkCache,
            ),
            child: WaveApp(bootstrap: bootstrap),
          ),
        );
      },
      (error, stack) {
        _reportError('Zone', error, stack);
      },
    ),
  );
}

void _reportError(String source, Object error, [StackTrace? stack]) {
  // Log.e persists on its own in release/profile; here we only want the
  // console output in debug, while always appending to the local error log.
  if (kDebugMode) Log.e(source, '$error', error, stack);
  unawaited(appendLocalErrorLog(source, error, stack));
}
