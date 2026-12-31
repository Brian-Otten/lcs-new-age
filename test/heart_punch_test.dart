import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/creature/dice.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart' show console;
import 'package:lcs_new_age/gamestate/game_mode.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/siege.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/newspaper/news_story.dart';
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

  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
      reseedRNG();
    });
    gameState = GameState()..mode = GameMode.site;
    console = _Input();
    squads.add(Squad());
    activeSquad = squads.single;
    member = Creature()
      ..typeId = CreatureTypeIds.officeWorker
      ..align = Alignment.liberal
      ..squad = activeSquad
      ..rawSkill[Skill.martialArts] = 25;
    sitestory = NewsStory.unpublished(NewsStories.squadSiteAction);
  });

  Future<void> landPunch(String type) async {
    final target = Creature()
      ..typeId = type
      ..align = Alignment.conservative;
    encounter.add(target);
    // A mythic martial arts roll is followed by a choice of nine moves.
    final seed = List.generate(128, (i) => i).firstWhere((candidate) {
      reseedRNG(seed: candidate);
      Dice.r2d6.roll();
      return lcsRandom(9) == 8;
    });
    reseedRNG(seed: seed);
    expect(await attack(member, target, false), isTrue);
    expect(target.justConverted, isTrue);
    expect(target.align, Alignment.liberal);
    expect(target.alive, isTrue);
    expect(sitestory!.drama, isNot(contains(Drama.musicalRampage)));
  }

  test(
    'converting a CCS leader with a Bleeding Heart punch wins the raid',
    () async {
      activeSite = Site(SiteType.bunker)..controller = SiteController.ccs;
      await landPunch(CreatureTypeIds.ccsArchConservative);
      expect(ccsBossConverts, 1);
      expect(ccsSiegeConverts, 1);
      expect(ccsBossKills, 0);
    },
  );

  test('converting an attacker counts towards ending a siege', () async {
    activeSite = Site(SiteType.warehouse)
      ..siege.activeSiegeType = SiegeType.police;
    await landPunch(CreatureTypeIds.cop);
    expect(activeSite!.siege.kills, 1);
    expect(ccsBossConverts, 0);
    expect(ccsSiegeConverts, 0);
  });
}
