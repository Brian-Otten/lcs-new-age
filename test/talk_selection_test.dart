import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart' show console;
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/newspaper/news_story.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/sitemode/sitemode.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

class _Input extends Console {
  _Input(this.targets, this.keys);
  final List<Creature> targets;
  final List<String> keys;
  late List<String?> choices;
  final messages = <String>[];
  int step = 0;

  @override
  Future<String> getkey() async {
    switch (step++) {
      case 0:
        siteAlarm = true;
        encounter.addAll(targets);
        return '0';
      case 1:
        return 't';
      case 2:
        choices = [
          for (int i = 0; i < targets.length; i++)
            buffer[12 + i][0].mouseClickKey,
        ];
    }
    messages.add(buffer[9].map((cell) => cell.glyph).join());
    if (keys.isNotEmpty) return keys.removeAt(0);
    if (siteAlarm) {
      // End the encounter and leave once the player has cancelled.
      encounter.clear();
      siteAlarm = false;
      return '0';
    }
    if (step > 12) fail('Did not leave the site');
    return 'w';
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);

  Future<_Input> openChoices(List<String> keys) async {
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
      SiteType.whiteHouse,
      SiteType.ceoHouse,
    ]);
    squads.add(Squad());
    activeSquad = squads.single;
    pool.add(
      Creature()
        ..name = 'Speaker'
        ..align = Alignment.liberal
        ..squad = activeSquad
        ..base = sites[1]
        ..location = sites[1],
    );
    sitestory = NewsStory.unpublished(NewsStories.squadSiteAction)
      ..loc = sites.first;
    Creature npc(String name, String type, Alignment align) => Creature()
      ..name = name
      ..typeId = type
      ..align = align
      ..isWillingToTalk = true;
    final input = _Input([
      npc('First officer', CreatureTypeIds.cop, Alignment.conservative),
      npc('Second officer', CreatureTypeIds.cop, Alignment.conservative)
        ..isWillingToTalk = false,
      npc('Bystander', CreatureTypeIds.officeWorker, Alignment.moderate),
      npc('Worker', CreatureTypeIds.sweatshopWorker, Alignment.moderate),
    ], keys);
    console = input;
    await siteMode(sites.first);
    return input;
  }

  test('an alerted officer still reachable by keyboard is clickable', () async {
    final input = await openChoices(['b', 'e']);
    expect(
      input.messages.any((s) => s.contains('talks to Second officer')),
      isTrue,
    );
    expect(input.choices.take(2), ['A', 'B']);
  });

  test(
    'bystanders behind an enemy do not offer invalid click targets',
    () async {
      final input = await openChoices(['c', ' ', 'Enter']);
      expect(
        input.messages.any((s) => s.contains('deal with the enemies')),
        isTrue,
      );
      expect(input.choices.skip(2), [null, null]);
    },
  );
}
