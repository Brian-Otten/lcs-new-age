import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/items/weapon.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/title_screen/questions.dart';
import 'package:lcs_new_age/title_screen/world.dart';

import 'test_support.dart';

class _Input extends Console {
  _Input(this.answers);
  final List<String> answers;

  @override
  Future<String> getkey() async => answers.removeAt(0);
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
    makeWorld();
  });

  Future<Creature> chooseOrigin(String birthday) async {
    final home = sites.firstWhere((s) => s.type == SiteType.homelessEncampment);
    final founder = Creature.fromId(CreatureTypeIds.politicalActivist)
      ..location = home
      ..base = home;
    pool.add(founder);
    // Choose the pair of swords in middle school, then the birthday reward.
    console = _Input(['a', 'a', 'a', 'a', 'b', 'a', 'a', 'a', birthday, 'c']);
    await characterCreationQuestions(founder, true);
    return founder;
  }

  test('the birthday rifle leaves the earlier swords at home', () async {
    final founder = await chooseOrigin('b');
    expect(founder.weapon.type.idName, 'WEAPON_AK102');
    expect(founder.spareAmmo, isNotNull);
    final stored = founder.base!.loot.whereType<Weapon>().single;
    expect(stored.type.idName, 'WEAPON_DAISHO');
    expect(stored.stackSize, 1);
  });

  test('a non-weapon birthday reward keeps the swords equipped', () async {
    final founder = await chooseOrigin('c');
    expect(founder.weapon.type.idName, 'WEAPON_DAISHO');
    expect(founder.base!.loot.whereType<Weapon>(), isEmpty);
  });
}
