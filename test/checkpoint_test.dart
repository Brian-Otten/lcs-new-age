import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart' show console;
import 'package:lcs_new_age/gamestate/game_mode.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/items/clothing.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/sitemode/map_specials.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

class _Input extends Console {
  @override
  Future<String> getkey() async => ' ';
}

void main() {
  setUpAll(ensureGameDataLoaded);

  late SiteTile door;
  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    final position = (locx, locy, locz);
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
      locx = position.$1;
      locy = position.$2;
      locz = position.$3;
      resetSiteMap();
      reseedRNG();
    });
    gameState = GameState();
    console = _Input();
    reseedRNG(seed: 11);
    mode = GameMode.site;
    final city = City('Washington', 'DC', '');
    cities.add(city);
    city.addDistrict('Central', '').addSites([SiteType.courthouse]);
    activeSite = sites.single;
    squads.add(Squad());
    activeSquad = squads.single;
    // A guard on the inside lets the squad use employee badges.
    pool.add(
      Creature()
        ..typeId = CreatureTypeIds.cop
        ..sleeperAgent = true
        ..base = activeSite,
    );
    resetSiteMap();
    locx = locy = 5;
    locz = 0;
    door = currentTile.down!..door = true;
  });

  test('a badge cannot admit a human without clothes', () async {
    squad.add(
      Creature()
        ..typeId = CreatureTypeIds.officeWorker
        ..birthDate = DateTime(1990),
    );
    await specialSecurity(true);
    expect(door.door, isTrue);
    expect(door.locked, isTrue);
    expect(door.cantUnlock, isTrue);
  });

  test('a guard dog is not treated as an unclothed human', () async {
    squad.addAll([
      Creature()
        ..typeId = CreatureTypeIds.officeWorker
        ..birthDate = DateTime(1990)
        ..equippedClothing = Clothing('CLOTHING_CLOTHES'),
      Creature()..typeId = CreatureTypeIds.guardDog,
    ]);
    await specialSecurity(true);
    expect(door.door, isFalse);
  });
}
