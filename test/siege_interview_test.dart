import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/attributes.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/daily/siege.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/politics/alignment.dart';

import 'test_support.dart';

void main() {
  setUpAll(ensureGameDataLoaded);
  late Site home;
  Creature resident() {
    final person = Creature()
      ..location = home
      ..align = Alignment.liberal;
    pool.add(person);
    return person;
  }

  setUp(() {
    gameState = GameState();
    home = Site(SiteType.homelessEncampment);
  });

  test('the incumbent retains the same juice bonus as challengers', () {
    final known = resident()..juice = 200;
    final challenger = resident()..rawSkill[Skill.persuasion] = 8;
    final result = chooseSiegeInterviewee(home)!;
    expect(result.speaker, same(known));
    expect(result.skill, known.attribute(Attribute.intelligence));

    pool.setAll(0, [challenger, known]);
    expect(chooseSiegeInterviewee(home)!.speaker, same(known));
  });

  test('ties favor the first living local Liberal', () {
    resident().alive = false;
    resident().location = null;
    final first = resident();
    resident();
    expect(chooseSiegeInterviewee(home)!.speaker, same(first));
  });

  test('with no surviving candidates a distant person cannot speak', () {
    resident().location = null;
    resident().alive = false;
    resident().align = Alignment.conservative;
    expect(chooseSiegeInterviewee(home), isNull);
  });
}
