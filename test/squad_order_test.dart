import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/review_mode.dart';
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
  _Input(this.keys);
  final List<String> keys;

  @override
  Future<String> getkey() async => keys.removeAt(0);
}

void main() {
  setUpAll(ensureGameDataLoaded);
  late Squad original;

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
    original = Squad();
    squads.add(original);
    activeSquad = original;
    for (final name in ['Leader', 'Driver', 'Medic', 'Guard']) {
      pool.add(Creature()
        ..name = name
        ..align = Alignment.liberal
        ..base = sites.first
        ..location = sites.first
        ..squad = original);
    }
    activeSquadMember = pool[2];
  });

  test('toggling a borrowed leader off restores the original order', () async {
    console = _Input(['a', 'a', 'Enter']);
    await assembleSquad(null);
    expect(squads, [original]);
    expect(original.members, orderedEquals(pool));
    expect(activeSquadMember, same(pool[2]));
  });

  test('dissolving a draft returns different rows to their places', () async {
    console = _Input(['a', 'c', 'b', '9', 'Enter']);
    await assembleSquad(null);
    expect(squads, [original]);
    expect(original.members, orderedEquals(pool));
    expect(pool.every((member) => member.squad == original), isTrue);
  });

  test('keeping one transfer preserves other rows and selection', () async {
    console = _Input(['a', 'b', 'a', 'Enter', 'Enter']);
    await assembleSquad(null);
    expect(original.members, [pool[0], pool[2], pool[3]]);
    expect(squads.last.members, [pool[1]]);
    expect(activeSquadMember, same(pool[2]));
  });

  test('removing the selected member clears the selection', () async {
    console = _Input(['c', 'Enter']);
    await assembleSquad(original);
    expect(pool[2].squad, isNull);
    expect(activeSquadMember, isNull);
    expect(activeSquadMemberIndex, -1);
  });
}
