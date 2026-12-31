import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/daily/hostages/tend_hostage.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/ledger.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/politics/alignment.dart';

import 'test_support.dart';

class _PlanConsole extends Console {
  _PlanConsole(this.keys);
  final List<String> keys;

  @override
  Future<String> getkey() async => keys.isEmpty ? ' ' : keys.removeAt(0);
}

void main() {
  setUpAll(ensureGameDataLoaded);
  late InterrogationSession session;

  setUp(() {
    final old = console;
    addTearDown(() => console = old);
    gameState = GameState();
    final city = City('Test', 'T', '');
    cities.add(city);
    city.addDistrict('A', 'A').addSites([SiteType.warehouse]);
    final hostage = Creature()
      ..location = sites.single
      ..align = Alignment.conservative;
    final lead = Creature()
      ..location = sites.single
      ..align = Alignment.liberal
      ..activity = Activity(ActivityType.interrogation, idInt: hostage.id);
    pool.addAll([hostage, lead]);
    session = InterrogationSession(hostage.id);
    session.techniques[Technique.restrain] = true;
    interrogationSessions.add(session);
  });

  test('unaffordable props cannot clear another selected plan', () async {
    ledger.forceSetFunds(249);
    console = _PlanConsole(['c', 'b', 'Enter']);
    await tendHostage(session);
    expect(session.techniques[Technique.recruit], isTrue);
    expect(ledger.funds, 249);
  });

  test('a disabled second ransom cannot replace a paid plan', () async {
    ledger.forceSetFunds(250);
    session.ransomDemanded = true;
    session.daysUntilRansomResponse = 2;
    console = _PlanConsole(['b', 'e', 'Enter']);
    await tendHostage(session);
    expect(session.techniques[Technique.props], isTrue);
    expect(session.techniques[Technique.ransom], isFalse);
    expect(ledger.expense[Expense.hostageTending], 250);
    expect(session.daysUntilRansomResponse, 1);
  });
}
