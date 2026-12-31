import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/activities.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/daily/advance_day.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/site.dart';

import 'test_support.dart';

class _Input extends Console {
  bool chose = false;

  @override
  Future<String> getkey() async {
    final row = buffer[8].map((cell) => cell.glyph).join();
    if (!row.contains('Why is the squad here?')) return ' ';
    expect(chose, isFalse);
    chose = true;
    for (final (label, key) in [
      ('Safe House', 'S'),
      ('Trouble', 'T'),
      ('Both', 'B'),
    ]) {
      final x = row.indexOf(label);
      expect(x, greaterThan(0), reason: label);
      expect(buffer[8][x].mouseClickKey, key);
    }
    handleMouseClick(8, row.indexOf('Safe House'));
    return checkkey();
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);

  setUp(() {
    final oldState = gameState;
    final oldConsole = console;
    addTearDown(() {
      gameState = oldState;
      console = oldConsole;
    });
    gameState = GameState();
    final city = City('Seattle', 'SEA', '');
    cities.add(city);
    city.addDistrict('Downtown', '').addSites([SiteType.warehouse]);
    city.districts.single.addSites([SiteType.apartment]);
    sites.last.controller = SiteController.lcs;
    squads.add(Squad());
    activeSquad = squads.single;
    Creature()
      ..name = 'One'
      ..location = sites.first
      ..base = sites.first
      ..squad = activeSquad;
  });

  test('clicking Safe House on arrival moves the squad into the rental',
      () async {
    final input = _Input();
    console = input;
    final team = squads.single;
    team.activity = Activity(ActivityType.visit, idString: sites.last.idString);
    await advanceSquads();
    expect(input.chose, isTrue);
    expect(team.members.single.base, same(sites.last));
    expect(team.site, same(sites.last));
  });
}
