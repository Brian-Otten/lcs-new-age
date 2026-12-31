import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/monthly/advance_month.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/politics/laws.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    final oldState = gameState;
    addTearDown(() => gameState = oldState);
    gameState = GameState();
    laws.updateAll((_, _) => DeepAlignment.moderate);
    final city = City('City', 'City', '');
    cities.add(city);
    city.addDistrict('Central', '').addSites([
      SiteType.nuclearPlant,
      SiteType.ceoHouse,
      SiteType.fireStation,
    ]);
  });

  void changeLaw(Law law, DeepAlignment next) {
    final before = Map.of(laws);
    laws[law] = next;
    renameBuildingsAfterLawChanges(laws, before);
  }

  test('a plant tracks both a nuclear ban and its repeal', () {
    final plant = sites.first;
    changeLaw(Law.nuclearPower, DeepAlignment.liberal);
    changeLaw(Law.nuclearPower, DeepAlignment.eliteLiberal);
    expect(plant.name, 'Nuclear Waste Center');
    changeLaw(Law.nuclearPower, DeepAlignment.liberal);
    expect(plant.name, 'Nuclear Power Plant');
  });

  test('labor alone can trigger or end corporate feudalism', () {
    final house = sites[1];
    changeLaw(Law.corporate, DeepAlignment.archConservative);
    changeLaw(Law.taxes, DeepAlignment.archConservative);
    expect(house.name, 'CEO Mansion');
    changeLaw(Law.labor, DeepAlignment.archConservative);
    expect(house.name, 'CEO Castle');
    changeLaw(Law.labor, DeepAlignment.conservative);
    expect(house.name, 'CEO Mansion');
  });

  test('a law change updates public sites but preserves a player base', () {
    sites.first.controller = SiteController.lcs;
    sites.first.name = 'Base';
    changeLaw(Law.nuclearPower, DeepAlignment.eliteLiberal);
    expect(sites.first.name, 'Base');
    expect(sites.last.hidden, isTrue);
    changeLaw(Law.freeSpeech, DeepAlignment.archConservative);
    expect(sites.last.hidden, isFalse);
  });
}
