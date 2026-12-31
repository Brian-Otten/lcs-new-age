import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/base_mode.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/politics/alignment.dart';

import 'test_support.dart';

class _Input extends Console {
  final keys = <String>[];
  final selected = <Creature?>[];

  @override
  Future<String> getkey() async {
    selected.add(activeSquadMember);
    if (keys.isEmpty) throw this;
    return keys.removeAt(0);
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);

  late _Input input;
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
      SiteType.homelessEncampment,
    ]);
    for (final site in sites) {
      final team = Squad();
      squads.add(team);
      final member = Creature()
        ..align = Alignment.liberal
        ..name = 'Member ${site.id}'
        ..location = site
        ..base = site
        ..squad = team;
      pool.add(member);
    }
    activeSquad = squads.first;
    input = _Input();
    console = input;
  });

  test('a number key in a new squad first selects the member', () async {
    input.keys.addAll(['1', 'n', '1']);
    await expectLater(baseMode(), throwsA(same(input)));
    expect(input.selected, [null, pool.first, null, pool.last]);
  });

  test('switching through a safehouse clears the old selection', () async {
    input.keys.addAll(['1', 'z', 'n']);
    await expectLater(baseMode(), throwsA(same(input)));
    expect(input.selected, [null, pool.first, null, null]);
    expect(activeSquadMemberIndex, -1);
  });

  test('pressing next with one squad leaves the current selection', () async {
    squads.removeLast();
    input.keys.addAll(['1', 'n']);
    await expectLater(baseMode(), throwsA(same(input)));
    expect(input.selected, [null, pool.first, pool.first]);
  });
}
