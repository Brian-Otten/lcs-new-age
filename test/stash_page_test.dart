import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/common_actions/equipment.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/items/weapon.dart';
import 'package:lcs_new_age/items/weapon_type.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';

import 'test_support.dart';

class _Input extends Console {
  _Input(this.keys);
  final List<String> keys;
  final screens = <String>[];

  @override
  Future<String> getkey() async {
    screens.add(buffer.map((row) => row.map((c) => c.glyph).join()).join('\n'));
    return keys.removeAt(0);
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);

  late Creature member;
  late Squad team;

  setUp(() {
    final previous = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = previous;
      console = oldConsole;
    });
    gameState = GameState();
    member = Creature()..equippedWeapon = Weapon('WEAPON_22_REVOLVER');
    team = Squad()..members.add(member);
    squads.add(team);
    activeSquad = team;
  });

  test(
    'stashing the last item on page two returns to the first page',
    () async {
      final city = City('Test', 'T', '');
      cities.add(city);
      city.addDistrict('Center', '').addSites([SiteType.warehouse]);
      activeSite = city.sites.single;
      team.loot.addAll(weaponTypes.keys.take(19).map((id) => Weapon(id)));
      final input = _Input(['Right', 'z', 'Right', 'a', 'Enter', 'Enter']);
      console = input;
      await equip(team.loot);
      expect(team.loot, hasLength(18));
      expect(activeSite!.loot, hasLength(1));
      expect(
        input.screens.last,
        contains('A - ${team.loot.first.equipTitle()}'),
      );
      expect(input.screens.last, isNot(contains('Previous')));
    },
  );

  test(
    'stashing one of two items on page two keeps that page selected',
    () async {
      final city = City('Test', 'T', '');
      cities.add(city);
      city.addDistrict('Center', '').addSites([SiteType.warehouse]);
      activeSite = city.sites.single;
      team.loot.addAll(weaponTypes.keys.take(20).map((id) => Weapon(id)));
      final input = _Input(['Right', 'z', 'Right', 'a', 'Enter', 'Enter']);
      console = input;
      await equip(team.loot);
      expect(team.loot, hasLength(19));
      expect(
        input.screens.last,
        contains('A - ${team.loot.last.equipTitle()}'),
      );
      expect(input.screens.last, contains('Previous'));
    },
  );
}
