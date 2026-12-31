import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/creature/attributes.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/daily/hostages/tend_hostage.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/politics/alignment.dart';

import 'test_support.dart';

class _AutoConsole extends Console {
  @override
  Future<String> getkey() async => ' ';
}

void main() {
  setUpAll(ensureGameDataLoaded);
  late Creature hostage;
  late InterrogationSession session;

  setUp(() {
    final old = console;
    addTearDown(() => console = old);
    console = _AutoConsole();
    gameState = GameState();
    final city = City('Test', 'T', '');
    cities.add(city);
    city.addDistrict('A', 'A').addSites([
      SiteType.ceoHouse,
      SiteType.whiteHouse,
      SiteType.homelessEncampment,
    ]);
    hostage = Creature.fromId(CreatureTypeIds.lawyer)
      ..location = sites.last
      ..align = Alignment.conservative;
    final lead = Creature()
      ..align = Alignment.liberal
      ..location = sites.last
      ..juice = 50
      ..activity = Activity(ActivityType.interrogation, idInt: hostage.id);
    lead.rawAttributes[Attribute.wisdom] = 1;
    pool.addAll([hostage, lead]);
    session = InterrogationSession(hostage.id);
    session.techniques[Technique.restrain] = true;
    interrogationSessions.add(session);
  });

  test('an execution counts a conservative death once', () async {
    session.techniques[Technique.kill] = true;
    await tendHostage(session);
    expect(hostage.alive, isFalse);
    expect(stats.kills, 1);
    expect(interrogationSessions, isEmpty);
  });

  test('a death from blood loss is counted once', () async {
    hostage.blood = 0;
    await tendHostage(session);
    expect(hostage.alive, isFalse);
    expect(stats.kills, 1);
    expect(interrogationSessions, isEmpty);
  });

  test('a moderate death does not increase conservatives killed', () async {
    hostage.align = Alignment.moderate;
    session.techniques[Technique.kill] = true;
    await tendHostage(session);
    expect(hostage.alive, isFalse);
    expect(stats.kills, 0);
  });
}
