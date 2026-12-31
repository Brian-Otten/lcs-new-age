import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/daily/activities/hacking.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/items/loot_type.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/politics/views.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

class _AutoConsole extends Console {
  @override
  Future<String> getkey() async => ' ';
}

void main() {
  setUpAll(ensureGameDataLoaded);
  test('the seventh major result awards judicial corruption files', () async {
    final oldConsole = console;
    addTearDown(() => console = oldConsole);
    console = _AutoConsole();
    gameState = GameState();
    final city = City('Test', 'T', '');
    cities.add(city);
    city.addDistrict('A', 'A').addSites([SiteType.homelessEncampment]);
    final home = sites.single;
    final member = Creature()
      ..location = home
      ..rawSkill[Skill.computers] = 30;

    // The skill check rolls two dice, then the activity picks an issue.
    final seed = List.generate(100, (i) => i).firstWhere((seed) {
      final rng = Random(seed)
        ..nextInt(6)
        ..nextInt(6)
        ..nextInt(View.issues.length);
      return rng.nextInt(7) == 6;
    });
    reseedRNG(seed: seed);
    await doActivityHacking([member]);

    expect(home.loot.single.typeName, LootTypeIds.judgeFiles);
    expect(member.juice, 10);
    expect(
      console.buffer[8].map((cell) => cell.glyph).join(),
      contains('judicial corruption'),
    );
  });
}
