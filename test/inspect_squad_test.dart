import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/review_mode.dart';
import 'package:lcs_new_age/common_display/print_creature_info.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/creature/creature.dart';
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
  final screens = <String>[];

  @override
  Future<String> getkey() async {
    screens.add(buffer.map((row) => row.map((c) => c.glyph).join()).join('\n'));
    return keys.removeAt(0);
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);
  late Squad team;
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
    city.addDistrict('Center', '').addSites([SiteType.warehouse]);
    team = Squad()..name = 'Test team';
    squads.add(team);
    activeSquad = team;
    for (final name in ['Leader', 'Driver']) {
      pool.add(
        Creature()
          ..name = name
          ..align = Alignment.liberal
          ..base = sites.first
          ..location = sites.first
          ..squad = team,
      );
    }
  });

  test(
    'inspecting the leader never rewrites the squad or consumes an ID',
    () async {
      final nextId = gameState.nextSquadId;
      final input = _Input(['v', 'a', 'Enter', 'Enter']);
      console = input;
      await assembleSquad(team);
      expect(input.screens[2], contains('Profile of a Liberal'));
      expect(input.screens[2], isNot(contains('Other Liberals')));
      expect(team.members, orderedEquals(pool));
      expect(activeSquad, same(team));
      expect(gameState.nextSquadId, nextId);
    },
  );

  test('an unassigned member can be inspected with no active squad', () async {
    pool.first.squad = null;
    activeSquad = null;
    final input = _Input(['v', 'a', 'Enter', 'Enter']);
    console = input;
    await assembleSquad(null);
    expect(input.screens[2], contains('Profile of a Liberal'));
    expect(pool.first.squad, isNull);
    expect(activeSquad, isNull);
    expect(squads, [team]);
  });

  test('normal profile browsing still switches to the next member', () async {
    final input = _Input(['Right', 'Enter']);
    console = input;
    await fullCreatureInfoScreen(pool.first);
    expect(input.screens.first, contains('Leader'));
    expect(input.screens.last, contains('Driver'));
  });
}
