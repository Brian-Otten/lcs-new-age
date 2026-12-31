import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_mode.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/items/clothing.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/sitemode/miscactions.dart';
import 'package:lcs_new_age/sitemode/sitemap.dart';
import 'package:lcs_new_age/talk/drop_a_pickup_line.dart';

import 'test_support.dart';

class _Input extends Console {
  @override
  Future<String> getkey() async => ' ';
}

void main() {
  setUpAll(ensureGameDataLoaded);
  late Creature speaker;
  late Creature target;
  late City home;
  late City visited;

  Creature adult() => Creature()
    ..typeId = CreatureTypeIds.officeWorker
    ..align = Alignment.liberal
    ..birthDate = DateTime(1994)
    ..equippedClothing = Clothing('CLOTHING_CLOTHES');

  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
    });
    gameState = GameState()..mode = GameMode.site;
    console = _Input();
    home = City('Seattle', 'SEA', '');
    visited = City('Washington', 'DC', '');
    cities.addAll([home, visited]);
    home.addDistrict('Central', '').addSites([SiteType.warehouse]);
    visited.addDistrict('Central', '').addSites([SiteType.policeStation]);
    activeSite = visited.sites.single;
    speaker = adult()
      ..base = home.sites.single
      ..rawSkill[Skill.seduction] = 20;
    pool.add(speaker);
    target = adult()..workLocation = activeSite;
    encounter.add(target);
  });

  test('a rescued member can make plans in the city being visited', () async {
    squads.add(Squad());
    activeSquad = squads.single;
    // The rescuer is already carrying someone so the freed member joins on foot.
    final rescuer = adult()
      ..base = home.sites.single
      ..squad = activeSquad
      ..prisoner = adult();
    pool.add(rescuer);
    speaker.location = activeSite;
    await partyrescue(TileSpecial.policeStationLockup);
    expect(squad, contains(speaker));
    expect(speaker.location, isNull);

    await doYouComeHereOften(speaker, target);

    expect(datingSessions.single.city, same(visited));
    expect(datingSessions.single.dates, [target]);
    expect(speaker.location, isNull);
  });

  test(
    'an existing speaker location takes precedence over the visit',
    () async {
      speaker.location = home.sites.single;
      await doYouComeHereOften(speaker, target);
      expect(datingSessions.single.city, same(home));
    },
  );

  test('a speaker away from any site can use their home city', () async {
    activeSite = null;
    mode = GameMode.base;
    await doYouComeHereOften(speaker, target);
    expect(datingSessions.single.city, same(home));
  });
}
