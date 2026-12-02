/// Country with its radio station count.
class RadioCountry {
  const RadioCountry({
    required this.name,
    required this.stationCount,
    this.isoCode,
  });

  final String name;
  final int stationCount;
  final String? isoCode;
}
