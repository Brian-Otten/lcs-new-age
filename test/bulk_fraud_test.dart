import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/activate_regulars.dart';
import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/skills.dart';
import 'package:lcs_new_age/daily/activities/solo_activities.dart';
import 'package:lcs_new_age/daily/advance_day.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/politics/alignment.dart';

import 'test_support.dart';

class _Input extends Console {
  _Input(this.keys);
  final List<String> keys;
  final firstRowKeys = <String?>[];

  @override
  Future<String> getkey() async {
    firstRowKeys.add(buffer[2][0].mouseClickKey);
    return keys.removeAt(0);
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);
  late Creature member;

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
    city.addDistrict('Center', '').addSites([
      SiteType.warehouse,
      SiteType.warehouse,
    ]);
    sites.first.compound.hackerDen = true;
    member = Creature()
      ..name = 'Tester'
      ..align = Alignment.liberal
      ..base = sites.first
      ..location = sites.first
      ..activity = Activity(ActivityType.donations);
    pool.add(member);
  });

  Future<String?> assignInBulk() async {
    final input = _Input(['z', '7', 'a', 'Enter', 'Enter']);
    console = input;
    await activateRegulars();
    return input.firstRowKeys[2];
  }

  test('a hacker den alone does not enable fraud in either menu', () async {
    member.rawSkill[Skill.computers] = 0;
    console = _Input(['c', '3', 'Enter']);
    await assignTask(member);
    expect(member.activity.type, isNot(ActivityType.ccfraud));
    final prior = member.activity;

    final shortcut = await assignInBulk();
    expect(member.activity, same(prior));
    expect(shortcut, isNull);
  });

  test('the bulk shortcut still requires the den for a skilled member', () async {
    member.rawSkill[Skill.computers] = 1;
    sites.first.compound.hackerDen = false;
    expect(await assignInBulk(), isNull);
    expect(member.activity.type, ActivityType.donations);

    sites.first.compound.hackerDen = true;
    expect(await assignInBulk(), 'A');
    expect(member.activity.type, ActivityType.ccfraud);
  });

  test('relocation to a base without a den cancels the existing order',
      () async {
    member.rawSkill[Skill.computers] = 1;
    await assignInBulk();
    expect(member.activity.type, ActivityType.ccfraud);
    final funds = ledger.funds;
    member.base = sites.last;
    moveSquadlessToBases();
    console = _Input([' ']);
    await soloActivities(false);
    expect(member.activity.type, ActivityType.none);
    expect(member.skillXP(Skill.computers), 0);
    expect(ledger.funds, funds);
  });

  test('an order at a base that still has its den remains active', () async {
    member.rawSkill[Skill.computers] = 1;
    await assignInBulk();
    console = _Input([' ']);
    await soloActivities(false);
    expect(member.activity.type, ActivityType.ccfraud);
  });
}
