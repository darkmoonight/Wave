import 'dart:async';

import 'package:just_audio/just_audio.dart';
import 'package:wave/core/utils/debug_log.dart';

/// Wraps the optional [AndroidEqualizer] for [StreamEngine]. All methods are
/// no-ops on platforms without an equalizer and never throw.
class EngineEqualizer {
  EngineEqualizer(this._equalizer);

  final AndroidEqualizer? _equalizer;
  bool _enabled = false;
  List<double> _gains = const [];
  int _generation = 0;

  /// Android equalizer, or `null` on platforms without support.
  AndroidEqualizer? get equalizer => _equalizer;

  /// Makes sure the equalizer is ready to receive settings.
  Future<void> ensure() async {
    final eq = _equalizer;
    if (eq == null) return;
    try {
      await eq.setEnabled(_enabled);
    } catch (e) {
      Log.w('StreamEngine', 'equalizer init failed', e);
    }
  }

  /// Applies the enabled flag and per-band [gains] (in dB, by band index).
  ///
  /// Band parameters only exist once the platform player is active (after the
  /// first source is loaded), so gains are applied lazily and never block.
  Future<void> apply({
    required bool enabled,
    required List<double> gains,
  }) async {
    final eq = _equalizer;
    if (eq == null) return;
    _enabled = enabled;
    _gains = List<double>.of(gains);
    final generation = ++_generation;
    try {
      await eq.setEnabled(enabled);
    } catch (e) {
      Log.w('StreamEngine', 'equalizer enable failed', e);
    }
    unawaited(_applyBands(eq, generation));
  }

  Future<void> _applyBands(AndroidEqualizer eq, int generation) async {
    try {
      final params = await eq.parameters;
      // Skip if newer settings arrived while waiting for the platform.
      if (generation != _generation) return;
      for (final band in params.bands) {
        if (band.index >= _gains.length) continue;
        final gain = _gains[band.index].clamp(
          params.minDecibels,
          params.maxDecibels,
        );
        await band.setGain(gain);
      }
    } catch (e) {
      Log.w('StreamEngine', 'equalizer bands failed', e);
    }
  }
}
