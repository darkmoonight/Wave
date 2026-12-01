import 'dart:io';

import 'package:audio_service/audio_service.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:just_audio_media_kit/just_audio_media_kit.dart';
import 'package:wave/core/audio/wave_audio_handler.dart';
import 'package:wave/domain/entities/app_settings.dart';
import 'package:wave/i18n/tr.dart';

/// Initializes media_kit on desktop and starts [audio_service].
///
/// [settings] seeds the equalizer, speed and skip-silence state.
Future<WaveAudioHandler> initializeAudio({
  required CacheManager artworkCache,
  AppSettings? settings,
}) async {
  if (Platform.isLinux || Platform.isWindows) {
    JustAudioMediaKit.ensureInitialized();
  }

  final handler = await createWaveAudioHandler(
    artworkCache: artworkCache,
    settings: settings,
  );

  return AudioService.init(
    builder: () => handler,
    config: AudioServiceConfig(
      androidNotificationChannelId: 'com.yoshi.wave.audio',
      androidNotificationChannelName: 'wavePlaybackChannel'.tr,
      androidNotificationOngoing: true,
      androidStopForegroundOnPause: true,
    ),
  );
}
