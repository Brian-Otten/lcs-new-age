import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart' show console;
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/items/loot_type.dart';
import 'package:lcs_new_age/justice/crimes.dart';
import 'package:lcs_new_age/monthly/lcs_monthly.dart';
import 'package:lcs_new_age/newspaper/run_news_cycle.dart';
import 'package:lcs_new_age/politics/alignment.dart';

import 'test_support.dart';

class _TestConsole extends Console {
  @override
  Future<String> getkey() async => ' ';
}

void main() {
  setUpAll(ensureGameDataLoaded);
  late Creature writer, streamer, absent;
  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
    });
    gameState = GameState();
    console = _TestConsole();
    Creature member(ActivityType assignment) => Creature()
      ..align = Alignment.liberal
      ..activity = Activity(assignment);
    writer = member(ActivityType.writeGuardian);
    streamer = member(ActivityType.streamGuardian);
    absent = member(ActivityType.streamGuardian)..hidingDaysLeft = 5;
    pool.addAll([writer, streamer, absent]);
  });

  test('one special edition charges each active publisher once', () async {
    await printNews(lootTypes[LootTypeIds.intHqDisk]!);
    for (final person in [writer, streamer]) {
      expect(person.wantedForCrimes[Crime.treason], 1);
      expect(person.offendedCIA, 1);
      expect(person.juice, 50);
    }
  });

  test('a streamer in hiding gets no charges or credit for a leak', () async {
    await printNews(lootTypes[LootTypeIds.secretDocuments]!);
    expect(absent.wantedForCrimes[Crime.treason], 0);
    expect(absent.offendedCIA, 0);
    expect(absent.juice, 0);
  });

  test('daily publishing trains each active member in the right skill', () {
    assignPublicationsToNewspaperStories();
    expect(writer.skillXP(Skill.writing), 10);
    expect(writer.skillXP(Skill.persuasion), 0);
    expect(streamer.skillXP(Skill.persuasion), 10);
    expect(streamer.skillXP(Skill.writing), 0);
    expect(absent.skillXP(Skill.persuasion), 0);
  });
}
