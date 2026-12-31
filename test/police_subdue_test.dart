import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart' show console;
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/items/loot.dart';
import 'package:lcs_new_age/items/loot_type.dart';
import 'package:lcs_new_age/items/money.dart';
import 'package:lcs_new_age/justice/crimes.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/newspaper/news_story.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/sitemode/sitemode.dart';
import 'package:lcs_new_age/talk/talk_in_combat.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

class _Surrender extends Console {
  @override
  Future<String> getkey() async => 'd';
}

class _Fight extends Console {
  _Fight(this.officer);
  final Creature officer;
  int presses = 0;
  @override
  Future<String> getkey() async {
    switch (presses++) {
      case 0:
        siteAlarm = true;
        encounter.addAll([
          officer,
          Creature()
            ..typeId = CreatureTypeIds.gangMember
            ..align = Alignment.conservative,
        ]);
        return '0';
      case 1:
        return 'f';
      default:
        // Stop at the first response to Fight, before further combat.
        throw this;
    }
  }

  bool get subdued =>
      buffer[9].map((cell) => cell.glyph).join().contains('subdue and arrest');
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
    final city = City('Washington', 'DC', '');
    cities.add(city);
    city.addDistrict('Central', '').addSites([
      SiteType.bank,
      SiteType.homelessEncampment,
      SiteType.policeStation,
      SiteType.whiteHouse,
      SiteType.ceoHouse,
    ]);
    squads.add(Squad());
    activeSquad = squads.single;
    sitestory = NewsStory.unpublished(NewsStories.squadSiteAction)
      ..loc = sites.first;
  });

  Creature member(int blood) {
    final person = Creature()
      ..align = Alignment.liberal
      ..squad = activeSquad
      ..base = sites[1]
      ..location = sites[1]
      ..blood = blood
      ..alive = blood > 0;
    pool.add(person);
    return person;
  }

  Future<bool> fight({bool converted = false}) async {
    final input = _Fight(
      Creature()
        ..typeId = CreatureTypeIds.cop
        ..align = converted ? Alignment.liberal : Alignment.conservative
        ..justConverted = converted,
    );
    console = input;
    await expectLater(siteMode(sites.first), throwsA(same(input)));
    return input.subdued;
  }

  test('an officer converted to the squad’s side cannot subdue them', () async {
    final patient = member(40);
    expect(await fight(converted: true), isFalse);
    expect(patient.squad, same(activeSquad));
  });

  test('a casualty in front cannot hide a healthy remaining member', () async {
    member(0);
    final survivor = member(90);
    expect(await fight(), isFalse);
    expect(survivor.squad, same(activeSquad));
  });

  test('the police can still subdue a squad at the injury threshold', () async {
    final patient = member(40);
    expect(await fight(), isTrue);
    expect(patient.squad, isNull);
    expect(patient.site, same(sites[2]));
  });

  test('voluntary surrender still counts every item in a stack', () async {
    final patient = member(40)..wantedForCrimes[Crime.theft] = 2;
    activeSite = sites.first;
    activeSquad!.loot.add(Loot(LootTypeIds.expensiveJewelry, stackSize: 3));
    final officer = Creature()
      ..typeId = CreatureTypeIds.cop
      ..align = Alignment.conservative;
    console = _Surrender();
    expect(await talkInCombat(patient, officer), isTrue);
    expect(patient.wantedForCrimes[Crime.theft], 5);
  });

  for (final stacked in [true, false]) {
    test('police count stolen pieces on arrest (stacked: $stacked)', () async {
      final patient = member(40)..wantedForCrimes[Crime.theft] = 2;
      activeSquad!.loot.addAll([
        if (stacked)
          Loot(LootTypeIds.expensiveJewelry, stackSize: 3)
        else
          for (int i = 0; i < 3; i++) Loot(LootTypeIds.expensiveJewelry),
        Money(1000),
      ]);

      expect(await fight(), isTrue);
      expect(patient.wantedForCrimes[Crime.theft], 5);
    });
  }
}
