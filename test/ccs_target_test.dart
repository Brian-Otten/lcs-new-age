import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/newspaper/ccs_storyline.dart';

import 'test_support.dart';

class _CountingCity extends City {
  _CountingCity() : super('City', 'City', '');
  int scans = 0;

  @override
  Iterable<Site> get sites {
    scans++;
    return super.sites;
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    final oldState = gameState;
    addTearDown(() => gameState = oldState);
    gameState = GameState();
  });

  _CountingCity addCity() {
    final city = _CountingCity();
    cities.add(city);
    city
        .addDistrict('Central', '')
        .addSites(List.filled(20, SiteType.courthouse));
    city.scans = 0;
    return city;
  }

  test('CCS target selection checks presence once per city', () {
    final other = addCity();
    final active = addCity();
    active.districts.first.sites.last.controller = SiteController.ccs;
    other.scans = 0;
    ccsStrikesStory();
    expect(active.scans, 1);
    expect(other.scans, 1);
    expect(newsStories.single.loc?.city, same(active));
    expect(newsStories.single.loc?.controller, SiteController.unaligned);
  });

  test('without an eligible local target, any unaligned site can be used', () {
    final city = addCity();
    ccsStrikesStory();
    expect(newsStories.single.loc?.city, same(city));
  });

  test('without a target there is no locationless attack to render', () {
    final city = addCity();
    for (final site in city.sites) {
      site.controller = SiteController.ccs;
    }
    ccsStrikesStory();
    expect(newsStories, isEmpty);
  });
}
