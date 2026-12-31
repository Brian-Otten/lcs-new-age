import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_mode.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/items/weapon.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/sitemode/fight.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

class _Input extends Console {
  @override
  Future<String> getkey() async => ' ';
}

void main() {
  setUpAll(ensureGameDataLoaded);
  late Creature member;
  late Creature target;
  setUp(() {
    final previous = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = previous;
      console = oldConsole;
    });
    gameState = GameState();
    mode = GameMode.footChase;
    console = _Input();
    squads.add(Squad());
    activeSquad = squads.single;
    member = Creature()
      ..align = Alignment.liberal
      ..squad = activeSquad
      ..equippedWeapon = Weapon('WEAPON_MOLOTOV');
    target = Creature()..rawSkill[Skill.dodge] = 100;
    reseedRNG(seed: 25);
  });

  test(
    'throwing one of three equipped items leaves the other two ready',
    () async {
      final stack = member.equippedWeapon!..stackSize = 3;
      expect(await attack(member, target, false), isTrue);
      expect(member.equippedWeapon, same(stack));
      expect(stack.stackSize, 2);
      expect(await attack(member, target, false), isTrue);
      expect(stack.stackSize, 1);
      expect(await attack(member, target, false), isTrue);
      expect(member.equippedWeapon, isNull);
    },
  );

  test('a separately carried spare still takes a turn to ready', () async {
    member.spareAmmo = Weapon('WEAPON_MOLOTOV');
    expect(await attack(member, target, false), isTrue);
    expect(member.equippedWeapon, isNull);
    expect(member.hasThrownWeapon, isTrue);
    expect(await attack(member, target, false), isFalse);
    expect(member.equippedWeapon, isNotNull);
    expect(member.spareAmmo, isNull);
  });
}
