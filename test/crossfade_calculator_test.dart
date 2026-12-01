import 'package:flutter_test/flutter_test.dart';
import 'package:wave/core/audio/crossfade_calculator.dart';

CrossfadeStep step({
  required int positionMs,
  int? durationMs = 200000,
  int seconds = 4,
  bool armed = false,
  bool live = false,
}) => computeCrossfade(
  position: Duration(milliseconds: positionMs),
  duration: durationMs == null ? null : Duration(milliseconds: durationMs),
  crossfadeSeconds: seconds,
  fadeInArmed: armed,
  isLive: live,
);

void main() {
  group('crossfadeWindowMs', () {
    test('uses configured seconds for long tracks', () {
      expect(crossfadeWindowMs(const Duration(minutes: 3), 5), 5000);
    });

    test('is capped at half the track', () {
      expect(crossfadeWindowMs(const Duration(seconds: 6), 5), 3000);
    });
  });

  group('computeCrossfade', () {
    test('full volume in the middle of a track', () {
      expect(step(positionMs: 100000).fade, 1.0);
    });

    test('fades out over the last window', () {
      expect(step(positionMs: 198000).fade, closeTo(0.5, 1e-9));
      expect(step(positionMs: 200000).fade, 0.0);
    });

    test('fades in while armed', () {
      final r = step(positionMs: 1000, armed: true);
      expect(r.fade, closeTo(0.25, 1e-9));
      expect(r.fadeInArmed, isTrue);
    });

    test('disarms once past the fade-in window', () {
      final r = step(positionMs: 5000, armed: true);
      expect(r.fade, 1.0);
      expect(r.fadeInArmed, isFalse);
    });

    test('does not fade in when not armed', () {
      expect(step(positionMs: 1000).fade, 1.0);
    });

    test('no fade when crossfade is disabled', () {
      expect(step(positionMs: 199000, seconds: 0).fade, 1.0);
    });

    test('no fade for live streams', () {
      expect(step(positionMs: 199000, live: true, armed: true).fade, 1.0);
    });

    test('no fade for unknown or zero duration', () {
      expect(step(positionMs: 1000, durationMs: null, armed: true).fade, 1.0);
      expect(step(positionMs: 1000, durationMs: 0, armed: true).fade, 1.0);
    });

    test('clamps position beyond duration to zero', () {
      expect(step(positionMs: 250000).fade, 0.0);
    });
  });

  group('shouldApplyFade', () {
    test('ignores tiny changes', () {
      expect(shouldApplyFade(0.5, 0.51), isFalse);
    });

    test('applies meaningful changes', () {
      expect(shouldApplyFade(0.5, 0.6), isTrue);
    });

    test('always settles on exactly 0 or 1', () {
      expect(shouldApplyFade(0.99, 1.0), isTrue);
      expect(shouldApplyFade(0.01, 0.0), isTrue);
      expect(shouldApplyFade(1.0, 1.0), isFalse);
    });
  });
}
