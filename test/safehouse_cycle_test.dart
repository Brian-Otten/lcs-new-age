import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/base_mode.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';
import 'package:lcs_new_age/politics/alignment.dart';

import 'test_support.dart';

class _Cycle extends Console {
  final shown = <Site?>[];
  @override
  Future<String> getkey() async {
    shown.add(activeSafehouse);
    if (shown.length == 4) throw this;
    return 'z';
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);

  late _Cycle input;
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
    city.addDistrict('Central', '').addSites([
      SiteType.warehouse,
      SiteType.bank,
      SiteType.homelessEncampment,
    ]);
    final member = Creature()
      ..align = Alignment.liberal
      ..location = sites.first
      ..base = sites.first;
    pool.add(member);
    final team = Squad()..members.add(member);
    squads.add(team);
    activeSquad = team;
    input = _Cycle();
    console = input;
  });

  test('Next Location starts at the first safehouse from squad view', () async {
    await expectLater(baseMode(), throwsA(same(input)));
    expect(input.shown, [null, sites.first, sites.last, sites.first]);
    expect(activeSquad, isNull);
  });

  test('Next Location wraps after the final safehouse', () async {
    activeSquad = null;
    activeSafehouse = sites.last;
    await expectLater(baseMode(), throwsA(same(input)));
    expect(input.shown, [sites.last, sites.first, sites.last, sites.first]);
  });
}
