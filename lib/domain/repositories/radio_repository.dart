import 'package:wave/domain/entities/radio_country.dart';
import 'package:wave/domain/entities/radio_language.dart';
import 'package:wave/domain/entities/radio_station.dart';
import 'package:wave/domain/entities/radio_tag.dart';

/// Internet radio browsing, search, favorites, and history.
abstract interface class RadioRepository {
  Future<List<RadioStation>> topStations({int limit = 50});
  Future<List<RadioStation>> search(String query, {int limit = 50});
  Future<List<RadioStation>> byCountry(String countryCode, {int limit = 50});
  Future<List<RadioStation>> byLanguage(String language, {int limit = 50});
  Future<List<RadioStation>> byTag(String tag, {int limit = 50});
  Future<List<RadioCountry>> countries();
  Future<List<RadioLanguage>> languages();
  Future<List<RadioTag>> tags();
  Future<List<RadioStation>> favorites();
  Future<List<RadioStation>> history({int limit = 50});
  Future<void> addFavorite(RadioStation station);
  Future<void> removeFavorite(String uuid);
  Future<void> markPlayed(RadioStation station);
  Future<void> addCustomStation({required String name, required String url});
  Future<RadioStation?> stationByUuid(String uuid);
  Future<Uri> resolvePlayUrl(String stationUuid);
}
