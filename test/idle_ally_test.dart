import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/creature/creature_type.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_mode.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/politics/alignment.dart';
import 'package:lcs_new_age/sitemode/fight.dart';

import 'test_support.dart';

class _Input extends Console {
  _Input(this.keys);
  final List<String> keys;

  @override
  Future<String> getkey() async => keys.removeAt(0);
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
    gameState = GameState()..mode = GameMode.site;
    final city = City('Washington', 'DC', '');
    cities.add(city);
    city.addDistrict('Downtown', '').addSites([SiteType.warehouse]);
    activeSite = sites.single;
    squads.add(Squad());
    activeSquad = squads.single;
    Creature()..squad = activeSquad;
  });

  for (final allyFirst in [true, false]) {
    test(
      'a bystander flees with a converted ally acting first: $allyFirst',
      () async {
        final bystander = Creature()
          ..align = Alignment.conservative
          ..nonCombatant = true;
        final ally = Creature()
          ..typeId = CreatureTypeIds.gangMember
          ..align = Alignment.liberal
          ..justConverted = true;
        // Classic initiative processes the encounter in reverse order.
        encounter.addAll(allyFirst ? [bystander, ally] : [ally, bystander]);
        console = _Input([' ']);

        await enemyattack(encounter);

        expect(encounter, [ally]);
      },
    );
  }
}
