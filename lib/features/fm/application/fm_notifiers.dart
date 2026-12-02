import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wave/core/di/core_providers.dart';
import 'package:wave/domain/entities/fm_station.dart';
import 'package:wave/domain/repositories/fm_repository.dart';

/// Frequency band for a region (kHz).
class FmBand {
  const FmBand(this.id, this.minKhz, this.maxKhz, this.defaultStepKhz);

  final String id;
  final int minKhz;
  final int maxKhz;
  final int defaultStepKhz;

  static const europe = FmBand('europe', 87500, 108000, 100);
  static const usa = FmBand('usa', 87900, 107900, 200);
  static const japan = FmBand('japan', 76000, 95000, 100);
  static const oirt = FmBand('oirt', 65800, 74000, 30);

  static const all = [europe, usa, japan, oirt];

  static FmBand byId(String id) =>
      all.firstWhere((b) => b.id == id, orElse: () => europe);

  /// Snaps [khz] into the band on a multiple of [step].
  int snap(int khz, int step) {
    final s = step <= 0 ? defaultStepKhz : step;
    final clamped = khz.clamp(minKhz, maxKhz);
    final snapped = minKhz + ((clamped - minKhz) / s).round() * s;
    return snapped.clamp(minKhz, maxKhz);
  }

  int divisions(int step) {
    final s = step <= 0 ? defaultStepKhz : step;
    return ((maxKhz - minKhz) / s).round().clamp(1, 100000);
  }
}

/// Formats a frequency like `101.7` (or `101.75` for 50 kHz steps).
String formatFmMhz(int khz) =>
    (khz / 1000).toStringAsFixed(khz % 100 == 0 ? 1 : 2);

/// Whether FM uses hardware, a stream fallback, or is unsupported.
final fmCapabilityProvider = FutureProvider<FmCapability>(
  (ref) => ref.watch(fmRepositoryProvider).capability(),
);

/// Saved FM presets.
final fmPresetsProvider = FutureProvider<List<FmStation>>(
  (ref) => ref.watch(fmRepositoryProvider).presets(),
);
