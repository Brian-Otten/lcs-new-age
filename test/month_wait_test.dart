import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/basemode/base_mode.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/daily/recruitment.dart';
import 'package:lcs_new_age/daily/siege.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/items/clothing.dart';
import 'package:lcs_new_age/justice/trial.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/siege.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/monthly/sleeper_update.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/saveload/save_recovery.dart';
import 'package:lcs_new_age/title_screen/world.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';
import 'package:lcs_new_age/utils/month_wait.dart';

import 'test_support.dart';

class _Input extends Console {
  final keys = <String>[];
  final prompts = <String>[];
  int? cancelOnDay;
  String get screen =>
      buffer.map((r) => r.map((c) => c.glyph).join()).join('\n');

  @override
  Future<String> getkey() async {
    prompts.add(screen);
    if (keys.isEmpty) throw this;
    return keys.removeAt(0);
  }

  @override
  String checkkey() {
    if (cancelOnDay == day && screen.contains('Esc - Stop at headquarters')) {
      cancelOnDay = null;
      return 'Escape';
    }
    return '';
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);
  late _Input input;
  late Creature founder, student;
  late CampaignAutosave saves;
  late List<DateTime> checkpoints;
  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
      reseedRNG();
    });
    reseedRNG(seed: 9);
    gameState = GameState()..date = DateTime(2024, 2, 1);
    console = input = _Input();
    makeWorld();
    final home = sites.firstWhere((s) => s.type == SiteType.homelessEncampment)
      ..controller = SiteController.lcs;
    Creature member(String name) => Creature()
      ..align = Alignment.liberal
      ..name = name
      ..base = home
      ..location = home
      ..birthDate = DateTime(1999, 6, 8)
      ..equippedClothing = Clothing('CLOTHING_CLOTHES')
      ..rawAttributes.updateAll((attr, value) => 10);
    founder = member('Founder')..activity = Activity(ActivityType.donations);
    student = member('Student')
      ..boss = founder
      ..activity = Activity(ActivityType.study, skill: Skill.dodge);
    pool.addAll([founder, student]);
    activeSafehouse = home;
    ledger.forceSetFunds(1000);
    checkpoints = [];
    saves = CampaignAutosave(
      save: () async {
        checkpoints.add(date);
      },
    );
  });

  Future<void> play(List<String> keys) async {
    input.keys.addAll(keys);
    await expectLater(baseMode(saves: saves), throwsA(same(input)));
    expect(MonthWait.current, isNull);
    expect(input.keys, isEmpty);
  }

  test('T uses the usual W style and hit region, without overlapping exit', () {
    baseModeOptionsDisplay(activeSafehouse);
    final row = input.buffer[23];
    expect(row[19].mouseClickKey, 'T');
    expect(row[19].foreground, row[1].foreground);
    expect(row[19].background, row[1].background);
    expect(row[22].foreground, row[4].foreground);
    expect(row[40].mouseClickKey, 'X');
  });

  test('a leap February keeps work, training and daily checkpoints', () async {
    await play(['t', 'Enter']);
    expect(
      input.prompts,
      hasLength(3),
      reason: input.prompts.map((s) => s.split('\n').first).join(', '),
    );
    expect(input.prompts[1], contains('MONTH COMPLETE'));
    expect(input.prompts[1], contains('29 / 29 days'));
    expect(input.prompts[1], contains('Net: +\$${ledger.funds - 1000}'));
    expect(input.prompts[1], contains('XP'));
    expect(checkpoints, List.generate(29, (i) => DateTime(2024, 2, 1 + i)));
    expect(date, DateTime(2024, 3, 1));
    expect(founder.activity.type, ActivityType.donations);
    expect(student.activity.skill, Skill.dodge);
    expect(student.skill(Skill.dodge), greaterThan(0));
    expect(ledger.funds, greaterThan(1000));
  });

  test(
    'T honors a recruitment decision without replaying the first day',
    () async {
      gameState.date = DateTime(2024, 12, 30);
      recruitmentSessions.add(
        RecruitmentSession(
          Creature()
            ..align = Alignment.liberal
            ..name = 'Candidate'
            ..location = founder.location,
          founder,
        ),
      );
      await play(['t', 'd', 'Enter']);
      expect(input.prompts[1], contains('Break off the meetings'));
      expect(input.prompts[2], contains('MONTH COMPLETE'));
      expect(recruitmentSessions, isEmpty);
      expect(date, DateTime(2025, 1, 1));
      expect(student.skillXP(Skill.dodge), 10);
      expect(checkpoints, hasLength(2));
    },
  );

  test('routine laundry is recorded without another prompt', () async {
    gameState.date = DateTime(2024, 2, 29);
    founder.activity = Activity.none();
    founder.clothing.bloody = true;
    await play(['t', 'Enter']);
    expect(input.prompts, hasLength(3));
    expect(input.prompts[1], contains('MONTH COMPLETE'));
    expect(input.prompts[1], contains('Founder washes'));
    expect(founder.clothing.bloody, isFalse);
    expect(date, DateTime(2024, 3, 1));
  });

  test('Esc stops at day boundary and the next W advances one day', () async {
    input.cancelOnDay = 3;
    await play(['t', 'Enter', 'w']);
    expect(input.prompts[1], contains('FAST-FORWARD STOPPED'));
    expect(date, DateTime(2024, 2, 4));
    expect(checkpoints, hasLength(3));
  });

  test('a queued trip or occupied siege cannot start a month wait', () async {
    final squad = Squad()..activity = Activity(ActivityType.visit);
    squads.add(squad);
    await play(['t']);
    expect(input.screen, isNot(contains('T - To next month')));
    squads.clear();
    founder.site!.siege.activeSiegeType = SiegeType.police;
    await play(['t']);
    expect(input.screen, isNot(contains('T - To next month')));
    expect(checkpoints, isEmpty);
  });

  test(
    'sleeper leak delivers the evidence and reports the drop without a key',
    () async {
      final station = founder.base!.city.sites.firstWhere(
        (s) => s.type == SiteType.policeStation,
      );
      final agent = Creature()
        ..name = 'Maya'
        ..typeId = CreatureTypeIds.cop
        ..workLocation = station
        ..infiltration = 1
        ..sleeperAgent = true;
      final run = MonthWait(date, 0, 0, 0);
      final count = founder.base!.loot.length;
      await run.runDay(() => sleeperSpy(agent, {}));
      run.update([]);
      expect(input.prompts, isEmpty);
      expect(founder.base!.loot, hasLength(count + 1));
      expect(run.rows.join(' '), contains('Maya leaked secret police records'));
      expect(run.rows.join(' '), contains('homeless camp'));
      expect(agent.infiltration, closeTo(0.8, 0.001));
      expect(station.mapped, isTrue);
      agent.infiltration = 1;
      input.keys.add(' ');
      await sleeperSpy(agent, {});
      expect(input.prompts.single, contains('dead drop'));
    },
  );

  test(
    'a trial still waits at the defense choice, with charges visible',
    () async {
      final run = MonthWait(date, 0, 0, 0);
      await expectLater(run.runDay(() => trial(founder)), throwsA(same(input)));
      expect(
        input.prompts.single,
        contains('How will you conduct the defense?'),
      );
      expect(input.screen, contains('charged with'));
    },
  );

  test(
    'long events wrap, repeated notices count and the last page is reachable',
    () {
      final wait = MonthWait(date, 0, 0, 0);
      for (int i = 0; i < 13; i++) {
        wait.note('Event $i');
      }
      wait.note('Event 0');
      wait.note('${"detail " * 16}last word');
      wait.update([]);
      expect(wait.pages, 2);
      expect(wait.rows, contains('Event 0 (x2)'));
      expect(wait.rows.every((s) => s.length <= 77), isTrue);
      final lines = <String>[];
      wait.draw(
        write: (_, _, s) => lines.add(s),
        date: '',
        target: '',
        funds: 0,
        income: 0,
        expense: 0,
        page: 1,
      );
      expect(lines.join(' '), contains('last word'));
    },
  );

  test(
    'advance raid warning goes to report but the raid itself demands input',
    () async {
      final home = founder.base!;
      final station = home.city.sites.firstWhere(
        (s) => s.type == SiteType.policeStation,
      );
      pool.add(
        Creature()
          ..typeId = CreatureTypeIds.cop
          ..location = station
          ..sleeperAgent = true,
      );
      home.siege.timeUntilCops = 2;
      final run = MonthWait(date, 0, 0, 0);
      await run.runDay(siegeCheck);
      run.update([]);
      expect(run.rows.join(' '), contains('Police raid planned on'));
      expect(input.prompts, isEmpty);
      await expectLater(run.runDay(siegeCheck), throwsA(same(input)));
      expect(input.prompts.single, contains('police'));
      expect(home.siege.timeUntilCops, -gameState.rules[Rule.policeCooldown]);
    },
  );

  test('failed autosave returns to base without advancing', () async {
    saves = CampaignAutosave(
      save: () async {
        throw StateError('storage unavailable');
      },
    );
    await play(['t', 'Enter']);
    expect(input.prompts[1], contains('Could not finish saving'));
    expect(day, 1);
    expect(input.screen, contains('T - To next month'));
  });
}
