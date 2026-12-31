import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/monthly/sleeper_update.dart';
import 'package:lcs_new_age/politics/views.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    final oldState = gameState;
    addTearDown(() => gameState = oldState);
    gameState = GameState();
    publicOpinion[View.ccsHated] = 50;
  });

  test(
    'a CCS sleeper influences opposition to the CCS and one other issue',
    () {
      final power = {for (final view in View.values) view: 0};
      final agent = Creature()
        ..typeId = CreatureTypeIds.ccsVigilante
        ..sleeperAgent = true
        ..infiltration = 1
        ..rawSkill[Skill.persuasion] = 30;
      sleeperInfluence(agent, power);

      expect(power[View.ccsHated], greaterThan(50));
      expect(publicOpinion[View.ccsHated], greaterThan(50));
      final otherIssues = View.issues.where((view) => power[view]! > 0);
      expect(otherIssues, hasLength(1));
      expect(power[otherIssues.single], power[View.ccsHated]);
    },
  );

  test('unrelated sleepers do not change opposition to the CCS', () {
    final power = {for (final view in View.values) view: 0};
    final agent = Creature()
      ..typeId = CreatureTypeIds.lawyer
      ..sleeperAgent = true
      ..infiltration = 1;
    sleeperInfluence(agent, power);

    expect(power[View.justices], greaterThan(0));
    expect(power[View.ccsHated], 0);
    expect(publicOpinion[View.ccsHated], 50);
  });
}
