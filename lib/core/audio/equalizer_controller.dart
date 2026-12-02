import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:wave/core/di/core_providers.dart';

/// One equalizer band, decoupled from just_audio types.
class EqualizerBandView {
  const EqualizerBandView._(this._band);

  final AndroidEqualizerBand _band;

  int get index => _band.index;
  double get centerFrequencyHz => _band.centerFrequency;

  /// Current gain in dB.
  double get gain => _band.gain;
  Stream<double> get gainStream => _band.gainStream;

  Future<void> setGain(double gain) => _band.setGain(gain);
}

/// Band layout of the device equalizer; available once a source was loaded.
class EqualizerBands {
  const EqualizerBands._(this.bands, this.minDecibels, this.maxDecibels);

  final List<EqualizerBandView> bands;
  final double minDecibels;
  final double maxDecibels;

  List<double> get gains => [for (final b in bands) b.gain];
}

/// Thin wrapper over the engine's [AndroidEqualizer] so UI code never
/// touches just_audio or `StreamEngine`.
class EqualizerController {
  EqualizerController(this._equalizer);

  final AndroidEqualizer? _equalizer;
  Future<EqualizerBands?>? _bands;

  /// False on platforms without an equalizer (everything but Android).
  bool get isAvailable => _equalizer != null;

  Stream<bool> get enabledStream =>
      _equalizer?.enabledStream ?? const Stream<bool>.empty();

  Future<void> setEnabled(bool enabled) async =>
      _equalizer?.setEnabled(enabled);

  /// Loads band info; band parameters only exist once the player has loaded
  /// a source, so this may complete late. The future is cached so rebuilds
  /// do not restart it.
  Future<EqualizerBands?> loadBands() => _bands ??= _loadBands();

  Future<EqualizerBands?> _loadBands() async {
    final eq = _equalizer;
    if (eq == null) return null;
    final p = await eq.parameters;
    return EqualizerBands._(
      [for (final b in p.bands) EqualizerBandView._(b)],
      p.minDecibels,
      p.maxDecibels,
    );
  }
}

/// Equalizer controller bound to the stream engine's equalizer.
final equalizerControllerProvider = Provider<EqualizerController>((ref) {
  final engine = ref.watch(audioHandlerProvider).streamEngine;
  return EqualizerController(engine.equalizer);
});
