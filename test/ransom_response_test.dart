import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/daily/hostages/tend_hostage.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/ledger.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/utils/lcsrandom.dart';

import 'test_support.dart';

class _Plan extends Console {
  _Plan(this.choice);
  final String choice;
  int presses = 0;

  @override
  Future<String> getkey() async {
    switch (presses++) {
      case 0:
        return choice;
      case 1:
        return 'Enter';
      case 2:
        // At the response prompt, fix the family's reply and pickup rolls.
        reseedRNG(seed: 6);
    }
    return ' ';
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);

  late InterrogationSession session;
  late Creature hostage;

  Creature assign() {
    final member = Creature()
      ..location = sites.first
      ..base = sites.first
      ..align = Alignment.liberal
      ..activity = Activity(ActivityType.interrogation, idInt: hostage.id);
    pool.add(member);
    return member;
  }

  setUp(() {
    final previous = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = previous;
      console = oldConsole;
    });
    gameState = GameState();
    final city = City('Test', 'T', '');
    cities.add(city);
    city.addDistrict('A', 'A').addSites([
      SiteType.warehouse,
      SiteType.policeStation,
    ]);
    hostage = Creature()
      ..location = sites.first
      ..align = Alignment.conservative;
    pool.add(hostage);
    session = InterrogationSession(hostage.id)
      ..ransomDemanded = true
      ..ransomAmount = 1000;
    session.techniques[Technique.restrain] = true;
    interrogationSessions.add(session);
    ledger.forceSetFunds(500);
    console = _Plan('b');
  });

  test(
    'a paid ransom releases the hostage without charging for unused props',
    () async {
      final member = assign();
      member.rawSkill[Skill.streetSmarts] = 10;
      await tendHostage(session);
      expect(session.ransomPaid, isTrue);
      expect(member.activity.type, ActivityType.none);
      expect(ledger.income[Income.ransom], 1000);
      expect(ledger.funds, 1500);
      expect(ledger.expense[Expense.hostageTending] ?? 0, 0);
    },
  );

  test('using props while waiting charges exactly once', () async {
    assign();
    session.daysUntilRansomResponse = 2;
    await tendHostage(session);
    expect(session.daysUntilRansomResponse, 1);
    expect(ledger.funds, 250);
    expect(ledger.expense[Expense.hostageTending], 250);
  });

  test('an arrest leaves no one to carry out the paid plan', () async {
    final lead = assign();
    await tendHostage(session);
    expect(lead.location, sites.last);
    expect(lead.activity.type, ActivityType.none);
    expect(lead.skillXP(Skill.psychology), 0);
    expect(session.rapport, isEmpty);
    expect(ledger.funds, 500);
    expect(pool, contains(hostage));
  });

  test(
    'the best remaining member takes over after the lead is arrested',
    () async {
      final lead = assign();
      lead.rawSkill[Skill.psychology] = 3;
      final assistant = assign();
      final replacement = assign();
      replacement.rawSkill[Skill.psychology] = 1;
      console = _Plan('d');
      await tendHostage(session);
      expect(lead.location, sites.last);
      expect(session.rapport, {replacement.id: -1.0});
      expect(lead.skillXP(Skill.psychology), 0);
      expect(assistant.skillXP(Skill.psychology), 10);
      expect(replacement.skillXP(Skill.psychology), 30);
    },
  );

  test('an arrested helper does not train with the remaining team', () async {
    final helper = assign();
    final lead = assign();
    lead.rawSkill[Skill.psychology] = 1;
    console = _Plan('d');
    await tendHostage(session);
    expect(helper.location, sites.last);
    expect(session.rapport, {lead.id: -1.0});
    expect(helper.skillXP(Skill.psychology), 0);
    expect(lead.skillXP(Skill.psychology), 30);
  });
}
