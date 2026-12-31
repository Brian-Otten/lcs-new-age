import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/daily/activities/graffiti.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/items/weapon.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

class _AutoConsole extends Console {
  @override
  Future<String> getkey() async => ' ';
}

void main() {
  setUpAll(ensureGameDataLoaded);
  setUp(() {
    final old = console;
    addTearDown(() => console = old);
    console = _AutoConsole();
    gameState = GameState();
    final city = City('Test', 'T', '');
    cities.add(city);
    city.addDistrict('A', 'A').addSites([SiteType.homelessEncampment]);
    ledger.forceSetFunds(0);
  });

  test('no usable paint means no activity, rewards or police roll', () async {
    final home = sites.single;
    home.loot.add(Weapon('WEAPON_SPRAYCAN', stackSize: 0));
    final artist = Creature()
      ..base = home
      ..activity = Activity(ActivityType.graffiti);
    reseedRNG(seed: 27);
    await doActivityGraffiti([artist]);
    expect(artist.activity.type, ActivityType.none);
    expect(artist.skillXP(Skill.art), 0);
    expect(artist.juice, 0);
    expect(nextRngSeed, Random(27).nextInt(0x7fffffff));
  });

  test('a cancelled job does not stop another artist with supplies', () async {
    final first = Creature()..activity = Activity(ActivityType.graffiti);
    final second = Creature()
      ..base = sites.single
      ..activity = Activity(ActivityType.graffiti)
      ..rawSkill[Skill.streetSmarts] = 15;
    final can = Weapon('WEAPON_SPRAYCAN');
    sites.single.loot.add(can);
    reseedRNG(seed: 12);
    await doActivityGraffiti([first, second]);
    expect(first.activity.type, ActivityType.none);
    expect(first.skillXP(Skill.art), 0);
    expect(second.equippedWeapon, same(can));
    expect(second.skillXP(Skill.art), greaterThan(0));
  });
}
