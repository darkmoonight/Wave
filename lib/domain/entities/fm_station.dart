import 'package:freezed_annotation/freezed_annotation.dart';

part 'fm_station.freezed.dart';

/// FM frequency with optional RDS data and a bound stream URL.
@freezed
abstract class FmStation with _$FmStation {
  const factory FmStation({
    required int frequencyKhz,
    String? name,
    String? rdsPi,
    String? rdsPs,
    String? radioBrowserUuid,
    String? streamUrl,
  }) = _FmStation;

  const FmStation._();

  /// Human-readable MHz label, e.g. `101.7`.
  String get frequencyMhzLabel {
    final mhz = frequencyKhz / 1000.0;
    return mhz.toStringAsFixed(1);
  }
}
