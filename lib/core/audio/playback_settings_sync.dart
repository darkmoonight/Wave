import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:wave/core/audio/wave_audio_handler.dart';
import 'package:wave/core/utils/debug_log.dart';
import 'package:wave/domain/entities/app_settings.dart';

/// Playback-relevant slice of [AppSettings]; the listener ignores the rest.
typedef PlaybackSettings = ({
  double speed,
  bool skipSilence,
  int crossfadeSeconds,
  bool equalizerEnabled,
  List<double> equalizerBands,
  bool gapless,
});

/// Projects [AppSettings] onto the [PlaybackSettings] fields the engine cares about.
PlaybackSettings selectPlaybackSettings(AppSettings s) => (
  speed: s.playbackSpeed,
  skipSilence: s.skipSilence,
  crossfadeSeconds: s.crossfadeSeconds,
  equalizerEnabled: s.equalizerEnabled,
  equalizerBands: s.equalizerBands,
  gapless: s.gapless,
);

/// Pushes live settings changes into the engine on behalf of
/// [PlaybackController].
class PlaybackSettingsSync {
  PlaybackSettingsSync({
    required this.handler,
    required this.currentSpeed,
    required this.setSpeed,
    required this.refreshGapless,
  });

  final WaveAudioHandler Function() handler;
  final double Function() currentSpeed;
  final Future<void> Function(double speed, {bool persist}) setSpeed;
  final Future<void> Function() refreshGapless;

  void onChanged(PlaybackSettings? prev, PlaybackSettings next) {
    final engine = handler().streamEngine;
    if (prev == null || next.speed != prev.speed) {
      if (next.speed != currentSpeed()) {
        unawaited(setSpeed(next.speed, persist: false));
      }
    }
    if (prev == null || next.skipSilence != prev.skipSilence) {
      unawaited(
        engine.setSkipSilenceEnabled(next.skipSilence).catchError((Object e) {
          Log.w('PlaybackController', 'skip silence failed', e);
        }),
      );
    }
    if (prev == null || next.crossfadeSeconds != prev.crossfadeSeconds) {
      engine.setCrossfade(next.crossfadeSeconds);
    }
    if (prev == null ||
        next.equalizerEnabled != prev.equalizerEnabled ||
        !listEquals(next.equalizerBands, prev.equalizerBands)) {
      unawaited(
        engine.applyEqualizer(
          enabled: next.equalizerEnabled,
          gains: next.equalizerBands,
        ),
      );
    }
    if (prev != null && next.gapless != prev.gapless) {
      unawaited(refreshGapless());
    }
  }
}
