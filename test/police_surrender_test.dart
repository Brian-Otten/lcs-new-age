import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/daily/hostages/tend_hostage.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/justice/crimes.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/siege.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/politics/alignment.dart';

import 'test_support.dart';

class _AutoConsole extends Console {
  @override
  Future<String> getkey() async => ' ';
}

void main() {
  setUpAll(ensureGameDataLoaded);
  late Site home;
  late Site station;
  late Creature member;

  Creature resident(Alignment alignment) {
    final person = Creature()
      ..location = home
      ..align = alignment;
    pool.add(person);
    return person;
  }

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
    station = sites.first;
    home = sites.last..siege.activeSiegeType = SiegeType.police;
    member = resident(Alignment.liberal);
  });

  test('a dead hostage is evidence but never announced as rescued', () async {
    final victim = resident(Alignment.conservative)
      ..name = 'Victim'
      ..missing = true
      ..alive = false;
    final unrelated = resident(Alignment.conservative)..alive = false;
    final caretaker = resident(Alignment.liberal)
      ..location = station
      ..activity = Activity(ActivityType.interrogation, idInt: victim.id);
    interrogationSessions.add(InterrogationSession(victim.id));

    await surrenderToAuthorities(home);

    expect(member.wantedForCrimes[Crime.kidnapping], 1);
    expect(member.wantedForCrimes[Crime.murder], 1);
    expect(member.location, same(station));
    expect(pool, isNot(contains(victim)));
    expect(pool, contains(unrelated));
    expect(interrogationSessions, isEmpty);
    expect(caretaker.activity.type, ActivityType.none);
    expect(
      console.buffer.expand((row) => row).map((cell) => cell.glyph).join(),
      isNot(contains('rehabilitated')),
    );
  });

  test('a live hostage and an unrelated body do not trigger murder', () async {
    final hostage = resident(Alignment.conservative)..missing = true;
    resident(Alignment.conservative).alive = false;
    await surrenderToAuthorities(home);
    expect(member.wantedForCrimes[Crime.kidnapping], 1);
    expect(member.wantedForCrimes[Crime.murder], 0);
    expect(pool, isNot(contains(hostage)));
  });

  test(
    'harboring still applies only to members without illegal entry',
    () async {
      final other = resident(Alignment.liberal);
      other.wantedForCrimes[Crime.illegalEntry] = 1;
      await surrenderToAuthorities(home);
      expect(member.wantedForCrimes[Crime.harboring], 1);
      expect(other.wantedForCrimes[Crime.harboring], 0);
      expect(member.location, same(station));
      expect(other.location, same(station));
    },
  );
}
