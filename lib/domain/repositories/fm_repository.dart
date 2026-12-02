import 'package:wave/domain/entities/fm_station.dart';

/// How FM can be played: hardware tuner, stream fallback, or not at all.
enum FmCapability { hardware, streamFallback, unsupported }

/// FM tuner access, presets, and RDS updates.
abstract interface class FmRepository {
  Future<FmCapability> capability();
  Future<bool> isHeadsetConnected();
  Future<void> powerOn();
  Future<void> powerOff();
  Future<void> tune(int frequencyKhz);
  Future<FmStation?> seek({required bool up});
  Future<List<FmStation>> scan();
  Future<List<FmStation>> presets();

  /// Finds a known station (preset first, then last scan) for [frequencyKhz].
  Future<FmStation?> lookup(int frequencyKhz);
  Future<void> savePreset(FmStation station);
  Future<void> removePreset(int frequencyKhz);
  Stream<FmStation> rdsUpdates();
}
