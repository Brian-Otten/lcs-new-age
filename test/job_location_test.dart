import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    final old = gameState;
    addTearDown(() => gameState = old);
    gameState = GameState();
    for (final name in ['Home', 'Work']) {
      final city = City(name, name, '');
      cities.add(city);
      city.addDistrict('Center', '').addSites([SiteType.warehouse]);
    }
  });

  test('a district workplace stays in its own city after moving', () {
    final person = Creature()
      ..workLocation = districts.last
      ..location = sites.first;
    expect(person.workLocation, same(districts.last));
    expect(person.workLocation.city, same(cities.last));
    expect(person.workSite, isNull);
  });

  test('city, site and missing workplaces keep their distinct fallbacks', () {
    final person = Creature()
      ..workLocation = cities.last
      ..location = sites.first;
    expect(person.workLocation, same(cities.last));
    person.workLocation = sites.last;
    expect(person.workSite, same(sites.last));
    person.workLocationId = 'unknown';
    expect(person.workLocation, same(cities.first));
  });
}
