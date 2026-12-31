import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/district.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';

import 'test_support.dart';

class _World extends GameState {
  int copies = 0;
  @override
  List<Site> get sites {
    copies++;
    return super.sites;
  }

  @override
  List<District> get districts {
    copies++;
    return super.districts;
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    final prior = gameState;
    addTearDown(() => gameState = prior);
  });

  _World world(String name) {
    final state = _World();
    gameState = state;
    final city = City(name, name, '');
    cities.add(city);
    city.addDistrict('Central', '').addSites([
      SiteType.bank,
      SiteType.warehouse,
    ]);
    city.addDistrict('Outer', '').addSites([SiteType.nursingHome]);
    state.copies = 0;
    return state;
  }

  test('each location index belongs to the campaign being read', () {
    final preview = world('Old');
    final active = world('New');
    final storedCity = preview.cities.single;
    final expected = [...storedCity.sites, ...storedCity.districts, storedCity];
    expect(preview.locationMap.values, orderedEquals(expected));
    expect(preview.siteMap.values, orderedEquals(storedCity.sites));
    expect(active.locationMap[storedCity.idString], same(active.cities.single));
    expect(gameState, same(active));
    gameState = preview;
    expect(locationMap.values, orderedEquals(expected));
  });

  test(
    'constructing both indexes skips intermediate district and site lists',
    () {
      final state = world('Home');
      expect(state.locationMap, hasLength(6));
      expect(state.siteMap, hasLength(3));
      expect(state.copies, 0);
      expect(allLocations, orderedEquals(state.locationMap.values));
      expect(state.copies, 0);
    },
  );

  test('a flattened world list remains an independent snapshot', () {
    final state = world('Home');
    final old = state.sites;
    state.cities.single.districts.last.addSites([SiteType.barAndGrill]);
    expect(old, hasLength(3));
    expect(state.sites, hasLength(4));
    old.clear();
    expect(state.sites, hasLength(4));
  });
}
