import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/daily/hostages/tend_hostage.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/siege.dart';
import 'package:lcs_new_age/politics/alignment.dart';

import 'test_support.dart';

class _AutoConsole extends Console {
  @override
  Future<String> getkey() async => ' ';
}

void main() {
  setUpAll(ensureGameDataLoaded);
  late Creature hostage;
  late Creature lead;
  late InterrogationSession session;
  late InterrogationSession unrelated;

  setUp(() {
    final old = console;
    addTearDown(() => console = old);
    console = _AutoConsole();
    gameState = GameState();
    final city = City('Test', 'T', '');
    cities.add(city);
    city.addDistrict('A', 'A').addSites([
      SiteType.policeStation,
      SiteType.warehouse,
    ]);
    hostage = Creature()
      ..location = sites.last
      ..workLocation = sites.first
      ..missing = true
      ..kidnapped = true
      ..align = Alignment.conservative;
    lead = Creature()
      ..align = Alignment.liberal
      ..location = sites.last
      ..activity = Activity(ActivityType.interrogation, idInt: hostage.id);
    final other = Creature()..location = sites.last;
    pool.addAll([hostage, lead, other]);
    session = InterrogationSession(hostage.id);
    session.techniques[Technique.restrain] = true;
    session.techniques[Technique.free] = true;
    unrelated = InterrogationSession(other.id);
    interrogationSessions.addAll([session, unrelated]);
  });

  for (final underSiege in [true, false]) {
    test(
      'release clears custody and its session (siege: $underSiege)',
      () async {
        if (underSiege) sites.last.siege.activeSiegeType = SiegeType.police;
        await tendHostage(session);
        expect(interrogationSessions, [unrelated]);
        expect(pool, isNot(contains(hostage)));
        expect(hostage.location, same(sites.first));
        expect(hostage.formerHostage, isTrue);
        expect(hostage.missing, isFalse);
        expect(hostage.kidnapped, isFalse);
        expect(lead.activity.type, ActivityType.none);
        expect(sites.last.siege.underSiege, underSiege);
      },
    );
  }

  test(
    'release into sleeper service keeps the new agent on the roster',
    () async {
      session.rapport[lead.id] = 100;
      await tendHostage(session);
      expect(interrogationSessions, [unrelated]);
      expect(pool, contains(hostage));
      expect(hostage.sleeperAgent, isTrue);
      expect(hostage.location, same(sites.first));
    },
  );

  test('an unattended escape leaves no dangling hostage ID', () async {
    lead.activity = Activity.none();
    hostage.daysSinceJoined = 500;
    await tendHostage(session);
    expect(interrogationSessions, [unrelated]);
    expect(pool, isNot(contains(hostage)));
  });

  test('removing a hostage without a location closes its session', () async {
    hostage.location = null;
    await tendHostage(session);
    expect(interrogationSessions, [unrelated]);
    expect(pool, isNot(contains(hostage)));
    expect(lead.activity.type, ActivityType.none);
  });
}
