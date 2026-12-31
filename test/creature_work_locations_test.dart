import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/creature/creature_work_locations.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

class _CountingCity extends City {
  _CountingCity() : super('Test', 'Test', '');

  int visits = 0;

  @override
  Iterable<Site> get sites sync* {
    for (final site in super.sites) {
      visits++;
      yield site;
    }
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);
  late _CountingCity city;
  late Creature worker;

  setUp(() {
    gameState = GameState();
    city = _CountingCity();
    cities.add(city);
    city.addDistrict('A', 'A').addSites([SiteType.warehouse, SiteType.bank]);
    city.addDistrict('B', 'B').addSites([SiteType.publicPark, SiteType.bank]);
    activeSite = city.districts.first.sites.first;
    worker = Creature();
    city.visits = 0;
  });

  test('an eligible current site takes priority without a scan or roll', () {
    activeSite = city.districts.last.sites.last;
    reseedRNG(seed: 41);
    giveWorkLocation(worker, creatureTypes[CreatureTypeIds.bankTeller]!);
    expect(worker.workLocationId, activeSite!.idString);
    expect(city.visits, 0);
    expect(nextRngSeed, Random(41).nextInt(0x7fffffff));
  });

  test('each matching site is selectable in city order in one pass', () {
    final banks = city.districts
        .map((district) => district.sites.last)
        .toList();
    for (var seed = 0; seed < 10; seed++) {
      final expected = Random(seed);
      reseedRNG(seed: seed);
      city.visits = 0;
      giveWorkLocation(worker, creatureTypes[CreatureTypeIds.janitor]!);
      expect(worker.workLocationId, banks[expected.nextInt(2)].idString);
      expect(city.visits, 4);
      expect(nextRngSeed, expected.nextInt(0x7fffffff));
    }
  });

  test('no local workplace falls back to the district without a roll', () {
    reseedRNG(seed: 42);
    giveWorkLocation(worker, creatureTypes[CreatureTypeIds.bouncer]!);
    expect(worker.workLocationId, city.districts.first.idString);
    expect(nextRngSeed, Random(42).nextInt(0x7fffffff));
  });
}
