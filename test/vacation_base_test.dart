import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/attributes.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/daily/dating.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/siege.dart';
import 'package:lcs_new_age/politics/alignment.dart';

import 'test_support.dart';

class _Input extends Console {
  @override
  Future<String> getkey() async => 'Enter';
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
    console = _Input();
    final city = City('Test', 'T', '');
    cities.add(city);
    city.addDistrict('Center', '').addSites([
      SiteType.warehouse,
      SiteType.homelessEncampment,
    ]);
    member = Creature()
      ..align = Alignment.liberal
      ..base = sites.first
      ..vacationDaysLeft = 1;
    pool.add(member);
    final companion = Creature()..align = Alignment.moderate;
    companion.rawAttributes[Attribute.wisdom] = 50;
    datingSessions.add(
      DatingSession(member.id, city)
        ..timeLeft = 1
        ..dates.add(companion),
    );
  });

  test('returning from vacation keeps an available base', () async {
    await doDates();
    expect(member.vacationDaysLeft, 0);
    expect(member.base, same(sites.first));
    expect(member.location, same(sites.first));
  });

  test('a besieged base is avoided on return', () async {
    sites.first.siege.activeSiegeType = SiegeType.police;
    await doDates();
    expect(member.base, same(sites.last));
    expect(member.location, same(sites.last));
  });

  test('the local camp is also used when the base disappeared', () async {
    member.base = null;
    await doDates();
    expect(member.base, same(sites.last));
    expect(member.location, same(sites.last));
  });
}
