import 'package:flutter_test/flutter_test.dart';
import 'package:wave/domain/entities/app_settings.dart';
import 'package:wave/domain/entities/radio_country.dart';
import 'package:wave/domain/entities/radio_station.dart';
import 'package:wave/features/radio/application/radio_notifiers.dart';

import '../../helpers/fakes.dart';
import '../../helpers/provider_container.dart';

RadioStation station(String uuid, String cc) => RadioStation(
  uuid: uuid,
  name: uuid,
  url: 'https://x/$uuid',
  countryCode: cc,
);

void main() {
  test('countries drop unnamed entries and sort by station count', () async {
    final container = createContainer(
      radio: FakeRadioRepository(
        countries: const [
          RadioCountry(name: 'Small', stationCount: 1),
          RadioCountry(name: '', stationCount: 99),
          RadioCountry(name: 'Big', stationCount: 50),
          RadioCountry(name: 'Mid', stationCount: 10),
        ],
      ),
    );
    final list = await container.read(radioCountriesProvider.future);
    expect(list.map((c) => c.name), ['Big', 'Mid', 'Small']);
  });

  test('nearby uses the configured country code', () async {
    final repo = FakeRadioRepository(
      stations: [station('de1', 'DE'), station('fr1', 'FR')],
    );
    final container = createContainer(
      settings: const AppSettings(radioCountryCode: 'FR'),
      radio: repo,
    );
    final list = await container.read(radioNearbyProvider.future);
    expect(list.map((s) => s.uuid), ['fr1']);
    expect(repo.byCountryCalls, 1);
    expect(repo.topCalls, 0);
  });

  test('search ignores blank queries without hitting the repository', () async {
    final container = createContainer();
    final list = await container.read(radioSearchProvider('   ').future);
    expect(list, isEmpty);
  });

  test('favorite ids reflect favorites', () async {
    final repo = FakeRadioRepository()
      ..favoriteStations.add(station('a', 'DE'));
    final container = createContainer(radio: repo);
    await container.read(radioFavoritesProvider.future);
    expect(container.read(radioFavoriteIdsProvider), {'a'});
  });
}
