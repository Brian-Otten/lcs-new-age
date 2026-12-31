import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/common_actions/equipment.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/items/weapon.dart';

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

  test('Up moves a matching throwable to the equipped stack', () async {
    member.equippedWeapon = Weapon('WEAPON_MOLOTOV');
    team.loot.addAll([Weapon('WEAPON_22_REVOLVER'), Weapon('WEAPON_MOLOTOV')]);
    console = _Input(['Up', 'Enter']);
    await equip(team.loot);
    expect(member.weapon.stackSize, 2);
    expect(team.loot.single.typeName, 'WEAPON_22_REVOLVER');
  });

  test('Down returns an extra item and keeps the last one equipped', () async {
    member.equippedWeapon = Weapon('WEAPON_MOLOTOV', stackSize: 2);
    console = _Input(['Down', 'Down', 'Enter']);
    await equip(team.loot);
    expect(member.weapon.stackSize, 1);
    expect(member.equippedWeapon, isNotNull);
    expect(team.loot.single.typeName, 'WEAPON_MOLOTOV');
    expect(team.loot.single.stackSize, 1);
  });

  test('Up leaves the pile alone when the stack is already full', () async {
    member.equippedWeapon = Weapon('WEAPON_MOLOTOV', stackSize: 10);
    team.loot.add(Weapon('WEAPON_MOLOTOV'));
    console = _Input(['Up', 'Enter']);
    await equip(team.loot);
    expect(member.weapon.stackSize, 10);
    expect(team.loot.single.stackSize, 1);
  });
}
