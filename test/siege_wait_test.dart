import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/base_mode.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/location/siege.dart';
import 'package:lcs_new_age/politics/alignment.dart';

import 'test_support.dart';

class _Input extends Console {
  final keys = <String?>[];
  final labels = <String>[];
  String get waitLabel => buffer[23].map((c) => c.glyph).join();
  @override
  Future<String> getkey() async {
    labels.add(waitLabel);
    keys.add(buffer[23][1].mouseClickKey);
    if (labels.length == 2) throw this;
    return 'w';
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

  test('a besieged squad can jump to an attack elsewhere', () async {
    sites.first.siege.activeSiegeType = SiegeType.police;
    sites.last.siege
      ..activeSiegeType = SiegeType.police
      ..underAttack = true;
    await expectLater(baseMode(), throwsA(same(input)));
    expect(input.labels.first, contains('W - Select Siege Location'));
    expect(input.keys.first, 'W');
    expect(activeSquad, isNull);
    expect(activeSafehouse, same(sites.last));
    expect(input.labels.last, contains('Cannot Wait'));
    expect(input.keys.last, isNull);
    expect(day, 1);
  });

  test('a siege without an attack still offers to wait it out', () {
    sites.first.siege.activeSiegeType = SiegeType.police;
    baseModeOptionsDisplay(sites.first);
    expect(input.waitLabel, contains('W - Wait out the siege'));
    expect(input.buffer[23][1].mouseClickKey, 'W');
  });
}
