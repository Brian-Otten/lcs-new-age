import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/common_actions/equipment.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/items/ammo.dart';
import 'package:lcs_new_age/items/item.dart';
import 'package:lcs_new_age/items/weapon.dart';

import 'test_support.dart';

class _Input extends Console {
  _Input(this.keys);
  final List<String> keys;

  @override
  Future<String> getkey() async => keys.removeAt(0);
}

void main() {
  setUpAll(ensureGameDataLoaded);
  late Squad team;

  setUp(() {
    final previous = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = previous;
      console = oldConsole;
    });
    gameState = GameState();
    team = Squad()
      ..members.add(Creature()..equippedWeapon = Weapon('WEAPON_22_REVOLVER'))
      ..loot.add(Ammo('AMMO_22', stackSize: 10));
    squads.add(team);
    activeSquad = team;
  });

  test('Escape at the amount prompt leaves ammo in the pile', () async {
    console = _Input(['a', 'Escape', 'Enter']);
    await equip(team.loot);
    expect(team.members.single.spareAmmo, isNull);
    expect(team.loot.single.stackSize, 10);
  });

  test('Escape discards a typed transfer amount before Done', () async {
    final destination = <Item>[];
    console = _Input(['a', '3', 'Escape', 'Enter']);
    await moveLoot(destination, team.loot);
    expect(destination, isEmpty);
    expect(team.loot.single.stackSize, 10);
  });

  test('Enter keeps the full-stack default and caps typed amounts', () async {
    console = _Input(['Enter', '4', 'Enter', '9', '9', 'Enter']);
    expect(await promptAmount(0, 10), 10);
    expect(await promptAmount(0, 10), 4);
    expect(await promptAmount(0, 10), 10);
  });

  test('normal name entry still returns the text when Escape is used', () async {
    console = _Input(['A', 'b', 'Escape']);
    expect(await enterName(1, 0, 'Default'), 'Ab');
  });
}
