import 'dart:math' as math;

/// Result of [computeCrossfade]: the volume multiplier (0..1) and whether the
/// fade-in of a freshly started track is still pending.
typedef CrossfadeStep = ({double fade, bool fadeInArmed});

/// Length in milliseconds of the fade window for a track of [duration];
/// never longer than half the track.
int crossfadeWindowMs(Duration duration, int crossfadeSeconds) =>
    math.min(crossfadeSeconds * 1000, duration.inMilliseconds ~/ 2);

/// Position-driven crossfade: volume ramps down over the last
/// [crossfadeSeconds] of a track and (while [fadeInArmed]) up over the first
/// [crossfadeSeconds] of the next one.
///
/// Returns a fade of 1.0 for live streams, unknown/zero durations or when
/// crossfade is disabled. [CrossfadeStep.fadeInArmed] turns false once the
/// position is past the fade-in window.
CrossfadeStep computeCrossfade({
  required Duration position,
  required Duration? duration,
  required int crossfadeSeconds,
  required bool fadeInArmed,
  bool isLive = false,
}) {
  var fade = 1.0;
  var armed = fadeInArmed;
  if (crossfadeSeconds > 0 &&
      !isLive &&
      duration != null &&
      duration > Duration.zero) {
    final windowMs = crossfadeWindowMs(duration, crossfadeSeconds);
    if (windowMs > 0) {
      final remainingMs = (duration - position).inMilliseconds;
      if (remainingMs < windowMs) {
        fade = math.min(fade, remainingMs / windowMs);
      }
      if (armed) {
        if (position.inMilliseconds < windowMs) {
          fade = math.min(fade, position.inMilliseconds / windowMs);
        } else {
          armed = false;
        }
      }
    }
  }
  return (fade: fade.clamp(0.0, 1.0), fadeInArmed: armed);
}

/// Whether a change from [current] to [next] fade is worth applying
/// (avoids flooding the player with tiny volume updates, but always lets
/// the fade settle on exactly 0 or 1).
bool shouldApplyFade(double current, double next) {
  final settled = next == 0.0 || next == 1.0;
  return !((next - current).abs() < 0.02 && !(settled && next != current));
}
