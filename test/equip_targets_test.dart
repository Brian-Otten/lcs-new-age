import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/common_actions/equipment.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/items/weapon.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/sitemode/shop.dart';

import 'test_support.dart';

class _Input extends Console {
  _Input(this.events);
  final List<Object> events;

  @override
  Future<String> getkey() async {
    final event = events.removeAt(0);
    if (event case (int y, int x)) {
      handleMouseClick(y, x);
      return checkkey();
    }
    return event as String;
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);

  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
    });
    gameState = GameState();
    final city = City('Seattle', 'SEA', '');
    cities.add(city);
    city.addDistrict('Downtown', '').addSites([SiteType.warehouse]);
    squads.add(Squad());
    activeSquad = squads.single;
    Creature()
      ..name = 'One'
      ..location = sites.first
      ..base = sites.first
      ..squad = activeSquad;
    Creature()
      ..name = 'Two'
      ..location = sites.first
      ..base = sites.first
      ..squad = activeSquad;
  });

  test('a shop buyer can click another squad member to equip them', () async {
    sites.single.loot.add(Weapon('WEAPON_22_REVOLVER'));
    console = _Input(['2', 'e', (10, 1), (2, 0), 'Enter', 'Enter']);
    await shopTypes['PAWNSHOP']!.enter(squads.single);

    expect(squads.single.members.first.weapon.typeName, 'WEAPON_22_REVOLVER');
    expect(sites.single.loot, isEmpty);
    expect(activeSquadMember, same(squads.single.members.last));
  });

  test('member rows can drop gear while one member is selected', () async {
    final team = squads.single;
    activeSquadMember = team.members.first;
    team.members.last.equippedWeapon = Weapon('WEAPON_22_REVOLVER');
    console = _Input([(3, 0), 'Enter']);
    await equip(team.loot);

    expect(team.members.last.equippedWeapon, isNull);
    expect(team.loot.single.typeName, 'WEAPON_22_REVOLVER');
    expect(activeSquadMember, same(team.members.first));
  });
}
