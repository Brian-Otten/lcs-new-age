import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/justice/crimes.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/monthly/advance_month.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);
  late Creature boss, informant;
  setUp(() {
    final oldState = gameState;
    addTearDown(() => gameState = oldState);
    gameState = GameState();
    final city = City('City', 'City', '');
    cities.add(city);
    city.addDistrict('Central', '').addSites([
      SiteType.homelessEncampment,
      SiteType.prison,
    ]);
    boss = Creature();
    informant = Creature()
      ..boss = boss
      ..base = sites.first;
    pool.addAll([informant, boss]);
  });

  test('a second confession can follow the boss leaving the pool', () {
    pool.remove(boss);
    applyConfession(informant);
    expect(sites.first.heat, 300);
    expect(boss.confessions, 0);
  });

  test('a current boss receives a racketeering charge and testimony', () {
    applyConfession(informant);
    expect(sites.first.heat, 300);
    expect(boss.wantedForCrimes[Crime.racketeering], 1);
    expect(boss.confessions, 1);
  });

  test('an imprisoned boss remains exempt from testimony', () {
    boss.location = sites.last;
    applyConfession(informant);
    expect(sites.first.heat, 300);
    expect(boss.confessions, 0);
    expect(boss.wantedForCrimes[Crime.racketeering], 0);
  });
}
