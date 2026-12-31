import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/attributes.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_mode.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/newspaper/news_story.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/sitemode/map_specials.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

class _Input extends Console {
  final keys = ['y', ' ', 'c', ' '];

  @override
  Future<String> getkey() async {
    // At the unlock message, seed the next rolls for a single monster.
    if (keys.length == 3) reseedRNG(seed: 5);
    return keys.removeAt(0);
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
    gameState = GameState()..mode = GameMode.site;
    final city = City('Seattle', 'SEA', '');
    cities.add(city);
    city.addDistrict('Downtown', '').addSites([SiteType.geneticsLab]);
    activeSite = sites.single;
    sitestory = NewsStory();
    siteAlarmTimer = -1;
    console = _Input();
    squads.add(Squad());
    activeSquad = squads.single;
  });

  for (final friendly in [true, false]) {
    test(
      'a bystander does not replace the freed monster in dialogue (friendly: $friendly)',
      () async {
        Creature()
          ..typeId = CreatureTypeIds.cop
          ..name = 'Rescuer'
          ..squad = activeSquad
          ..rawSkill[Skill.security] = 30
          ..rawAttributes[Attribute.heart] = friendly ? 25 : 1;
        final bystander = Creature()
          ..typeId = CreatureTypeIds.gangMember
          ..name = 'Bystander'
          ..align = friendly ? Alignment.conservative : Alignment.liberal;
        encounter.add(bystander);

        await specialLabGeneticCagedAnimals();

        expect(encounter, hasLength(2));
        expect(encounter.first, same(bystander));
        final monster = encounter.last;
        expect(monster.type.id, CreatureTypeIds.genetic);
        expect(
          monster.align,
          friendly ? Alignment.liberal : Alignment.conservative,
        );
        expect(siteAlarm, !friendly);
        if (friendly) expect(siteAlarmTimer, 1);
      },
    );
  }
}
