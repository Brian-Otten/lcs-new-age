import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart' show console;
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/justice/crimes.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/newspaper/news_story.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/sitemode/sitemode.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

const _backgrounds = {
  CreatureTypeIds.thief,
  CreatureTypeIds.bum,
  CreatureTypeIds.gangMember,
  CreatureTypeIds.crackhead,
  CreatureTypeIds.sexWorker,
  CreatureTypeIds.teenager,
  CreatureTypeIds.highschoolDropout,
};

class _Rescue extends Console {
  int step = 0;
  late Creature rescued;

  @override
  Future<String> getkey() async {
    switch (step++) {
      case 0:
        rescued = Creature.fromId(
          CreatureTypeIds.prisoner,
          align: Alignment.liberal,
        );
        encounter
          ..clear()
          ..add(rescued);
        return '0';
      case 1:
        return 'r';
    }
    if (step > 15) fail('Did not leave the site');
    siteAlarm = false;
    encounter.clear();
    return 'w';
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    final oldChase = chaseSequence;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
      chaseSequence = oldChase;
      reseedRNG();
    });
    gameState = GameState();
    reseedRNG(seed: 11);
  });

  test('one prisoner uses exactly one identity', () {
    final next = gameState.nextCreatureId;
    final person = Creature.fromId(CreatureTypeIds.prisoner);
    expect(person.id, next);
    expect(gameState.nextCreatureId, next + 1);
  });

  test('prison appearance covers a real background with its own skills', () {
    final seen = <String>{};
    for (var i = 0; i < 128; i++) {
      final person = Creature.fromId(CreatureTypeIds.prisoner);
      expect(_backgrounds, contains(person.typeId));
      seen.add(person.typeId);
      expect(person.name, 'Prisoner');
      expect(person.clothing.type.idName, 'CLOTHING_PRISONER');
      expect(person.weapon.type.idName, anyOf('WEAPON_NONE', 'WEAPON_SHANK'));
      expect(person.spareAmmo, isNull);
      expect(person.money, 0);
      expect(person.juice, -5);
      expect(person.align, isNot(Alignment.conservative));
      if (person.typeId == CreatureTypeIds.thief) {
        for (final skill in [Skill.disguise, Skill.stealth, Skill.security]) {
          expect(
            person.skill(skill),
            greaterThanOrEqualTo(min(3, person.skillCap(skill))),
          );
        }
      }
    }
    expect(seen, _backgrounds);
  });

  test('rescuing a prisoner retains the background through a save', () async {
    final city = City('Washington', 'DC', '');
    cities.add(city);
    city.addDistrict('Central', '').addSites([
      SiteType.prison,
      SiteType.homelessEncampment,
      SiteType.whiteHouse,
      SiteType.ceoHouse,
    ]);
    squads.add(Squad());
    activeSquad = squads.single;
    final recruiter = Creature()
      ..name = 'Leader'
      ..align = Alignment.liberal
      ..squad = activeSquad
      ..base = sites[1]
      ..location = sites[1];
    pool.add(recruiter);
    sitestory = NewsStory.unpublished(NewsStories.squadSiteAction)
      ..loc = sites.first;
    final input = _Rescue();
    console = input;
    await siteMode(sites.first);
    final recruit = input.rescued;
    expect(pool, contains(same(recruit)));
    expect(recruit.hireId, recruiter.id);
    expect(recruit.name, isNot('Prisoner'));
    expect(recruit.wantedForCrimes[Crime.escapingPrison], 1);
    expect(_backgrounds, contains(recruit.typeId));
    final saved = Creature.fromJson(jsonDecode(jsonEncode(recruit)));
    expect(saved.typeId, recruit.typeId);
    expect(saved.rawSkill, recruit.rawSkill);
    expect(saved.name, recruit.name);
  });
}
