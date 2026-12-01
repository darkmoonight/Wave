import 'package:wave/domain/entities/fm_station.dart';

enum FmCapability { hardware, streamFallback, unsupported }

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
