import 'dart:math' as math;

import 'package:wave/core/audio/crossfade_calculator.dart';

/// Position-driven crossfade state for [StreamEngine].
///
/// The fade ramps volume down over the last [seconds] of a track and up over
/// the first [seconds] of the next one, so there are no timers to cancel on
/// seek/pause/stop. [onVolumeChanged] is invoked whenever [value] changed and
/// the engine should re-apply its volume.
class EngineFade {
  EngineFade({required this.onVolumeChanged});

  final void Function() onVolumeChanged;

  int _seconds = 0;
  double _value = 1.0;
  bool _fadeInArmed = false;

  /// Crossfade length in seconds (0 = disabled).
  int get seconds => _seconds;

  /// Current volume multiplier in `[0, 1]`.
  double get value => _value;

  /// A new source starts: full volume, fade-in armed when applicable.
  void startSource({required bool live}) {
    _value = 1.0;
    _fadeInArmed = _seconds > 0 && !live;
  }

  /// The player moved on to the prefetched item by itself.
  void advanced() {
    _fadeInArmed = _seconds > 0;
  }

  /// Back to full volume with no pending fade-in.
  void reset() {
    _fadeInArmed = false;
    _value = 1.0;
  }

  /// A manual seek cancels a pending fade-in.
  void cancelFadeIn() {
    _fadeInArmed = false;
  }

  /// Sets the crossfade length (0 disables it).
  void setSeconds(
    int seconds, {
    required Duration position,
    required Duration? duration,
    required bool live,
  }) {
    _seconds = math.max(0, seconds);
    if (_seconds == 0) {
      reset();
      onVolumeChanged();
    } else {
      update(position: position, duration: duration, live: live);
    }
  }

  /// Recomputes the fade for [position].
  void update({
    required Duration position,
    required Duration? duration,
    required bool live,
  }) {
    final step = computeCrossfade(
      position: position,
      duration: duration,
      crossfadeSeconds: _seconds,
      fadeInArmed: _fadeInArmed,
      isLive: live,
    );
    _fadeInArmed = step.fadeInArmed;
    if (!shouldApplyFade(_value, step.fade)) return;
    _value = step.fade;
    onVolumeChanged();
  }
}
