/// Language with its radio station count.
class RadioLanguage {
  const RadioLanguage({
    required this.name,
    required this.stationCount,
    this.isoCode,
  });

  final String name;
  final int stationCount;
  final String? isoCode;
}
