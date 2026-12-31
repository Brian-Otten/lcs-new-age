import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/common_actions/equipment.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/items/ammo.dart';
import 'package:lcs_new_age/items/weapon.dart';

import 'test_support.dart';

class _Click extends Console {
  _Click(this.label);
  final String label;
  bool clicked = false;
  @override
  Future<String> getkey() async {
    if (clicked) return 'Enter';
    clicked = true;
    final row = buffer[22];
    final index = row.map((c) => c.glyph).join().toLowerCase().indexOf(label);
    expect(index, greaterThanOrEqualTo(0));
    return row[index].mouseClickKey!;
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
    'the increase control takes a magazine instead of selecting item C',
    () async {
      final amount = member.weapon.type.ammoCapacity;
      team.loot.add(Ammo('AMMO_22', stackSize: amount + 1));
      console = _Click('increase');
      await equip(team.loot);
      expect(member.spareAmmo?.stackSize, amount);
      expect(team.loot.single.stackSize, 1);
    },
  );

  test('the decrease control drops spare rounds into inventory', () async {
    member.spareAmmo = Ammo('AMMO_22', stackSize: 2);
    console = _Click('decrease');
    await equip(team.loot);
    expect(member.spareAmmo, isNull);
    expect(team.loot.single.stackSize, 2);
  });
}
