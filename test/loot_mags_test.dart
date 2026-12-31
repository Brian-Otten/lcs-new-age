import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart' show console;
import 'package:lcs_new_age/gamestate/game_mode.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/items/ammo.dart';
import 'package:lcs_new_age/items/weapon.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/newspaper/news_story.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/sitemode/map_specials.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

class _Input extends Console {
  @override
  Future<String> getkey() async => 'y';
}

void main() {
  setUpAll(ensureGameDataLoaded);

  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    final previous = currentTile.special;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
      currentTile.special = previous;
      reseedRNG();
    });
    gameState = GameState();
    mode = GameMode.site;
    console = _Input();
    reseedRNG(seed: 11);
    final city = City('Washington', 'DC', '');
    cities.add(city);
    city.addDistrict('Central', '').addSites([
      SiteType.ceoHouse,
      SiteType.armyBase,
    ]);
    squads.add(Squad());
    activeSquad = squads.single;
    pool.add(
      Creature()
        ..align = Alignment.liberal
        ..squad = activeSquad
        ..rawSkill[Skill.security] = 25,
    );
    sitestory = NewsStory.unpublished(NewsStories.squadSiteAction);
  });

  void expectLoadedWithSpares(String id, int magazines) {
    final items = activeSquad!.loot;
    final weapon = items.whereType<Weapon>().firstWhere(
      (w) => w.typeName == id,
    );
    final spare = items[items.indexOf(weapon) + 1] as Ammo;
    expect(weapon.ammo, weapon.type.ammoCapacity);
    expect(spare.type, weapon.loadedAmmoType);
    expect(spare.stackSize, magazines * weapon.type.ammoCapacity);
  }

  test(
    'the CEO safe includes nine spare magazines for the loaded pistol',
    () async {
      activeSite = sites.first;
      lcsGotDeagle = false;
      await specialCEOSafe();
      expectLoadedWithSpares('WEAPON_DESERT_EAGLE', 9);
    },
  );

  test(
    'the army armory supplies the machine gun with nine spare magazines',
    () async {
      activeSite = sites.last;
      lcsGotM249 = false;
      await specialArmory();
      expectLoadedWithSpares('WEAPON_M250_MACHINEGUN', 9);
    },
  );
}
