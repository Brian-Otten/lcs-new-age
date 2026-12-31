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
import 'package:lcs_new_age/utils/colors.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

class _Input extends Console {
  _Input(this.targets, this.alarm);
  final List<Creature> targets;
  final bool alarm;
  int presses = 0;
  late bool talkEnabled;

  String row(int y) => buffer[y].map((cell) => cell.glyph).join();

  @override
  Future<String> getkey() async {
    switch (presses++) {
      case 0:
        siteAlarm = alarm;
        encounter.addAll(targets);
        return '0';
      case 1:
        talkEnabled = buffer[24][row(24).indexOf('Talk')].foreground == blue;
        return 't';
      default:
        // Inspect the first screen following T, before any action is chosen.
        throw this;
    }
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);

  Future<_Input> inspect(
    String type, {
    bool alarm = true,
    bool willing = false,
    bool fallenOfficer = false,
  }) async {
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
    final input = _Input([
      if (fallenOfficer)
        Creature()
          ..typeId = CreatureTypeIds.cop
          ..align = Alignment.conservative
          ..alive = false
          ..blood = 0,
      Creature()
        ..typeId = type
        ..name = type == CreatureTypeIds.officeWorker ? 'Worker' : 'Guard'
        ..align = type == CreatureTypeIds.officeWorker
            ? Alignment.moderate
            : Alignment.conservative
        ..isWillingToTalk = willing,
    ], alarm);
    console = input;
    await expectLater(siteMode(sites.first), throwsA(same(input)));
    return input;
  }

  test('a lone alerted officer offers surrender but not a bluff', () async {
    final screen = await inspect(CreatureTypeIds.cop);
    expect(screen.talkEnabled, isTrue);
    expect(screen.row(9), contains('Speaker talks to Guard'));
    expect(screen.buffer[13][1].mouseClickKey, isNull);
    expect(screen.buffer[14][1].mouseClickKey, 'D');
  });

  test(
    'a lone unwilling animal cannot be talked to by skipping the chooser',
    () async {
      final screen = await inspect(CreatureTypeIds.guardDog);
      expect(screen.talkEnabled, isFalse);
      expect(screen.row(9), isNot(contains('Speaker:')));
    },
  );

  test('without an alarm an unwilling officer still refuses', () async {
    final screen = await inspect(CreatureTypeIds.cop, alarm: false);
    expect(screen.talkEnabled, isFalse);
    expect(screen.row(9), isNot(contains('Speaker talks to Guard')));
  });

  test('a willing animal still starts its normal interaction', () async {
    final screen = await inspect(CreatureTypeIds.guardDog, willing: true);
    expect(screen.talkEnabled, isTrue);
    expect(screen.row(9), contains('Speaker:'));
  });

  test('a fallen enemy does not block the sole living bystander', () async {
    final screen = await inspect(
      CreatureTypeIds.officeWorker,
      willing: true,
      fallenOfficer: true,
    );
    expect(screen.talkEnabled, isTrue);
    expect(screen.row(9), contains('Speaker talks to Worker'));
    expect(screen.row(11), contains('conversation about politics'));
  });
}
