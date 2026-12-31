import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/sitemode/shop.dart';

import 'test_support.dart';

class _Input extends Console {
  final keys = ['2', '6', '0', 'Enter'];
  final selections = <int>[];

  @override
  Future<String> getkey() async {
    selections.add(activeSquadMemberIndex);
    return keys.removeAt(0);
  }
}

void main() {
  setUpAll(ensureGameDataLoaded);

  test(
    'the pawn menu accepts the same status keys as the buying screen',
    () async {
      final oldState = gameState;
      final oldConsole = console;
      addTearDown(() {
        gameState = oldState;
        console = oldConsole;
      });
      final input = _Input();
      console = input;
      gameState = GameState();
      final city = City('Seattle', 'SEA', '');
      cities.add(city);
      city.addDistrict('Downtown', '').addSites([SiteType.warehouse]);
      squads.add(Squad());
      activeSquad = squads.single;
      for (final name in ['One', 'Two']) {
        Creature()
          ..name = name
          ..base = sites.single
          ..location = sites.single
          ..squad = activeSquad;
      }

      await shopTypes['PAWNSHOP']!.sellLoot(squads.single);

      expect(input.selections, [-1, 1, 1, -1]);
      expect(input.keys, isEmpty);

      final buying = _Input();
      console = buying;
      await shopTypes['PAWNSHOP']!.browseHalfscreen(squads.single, null);
      expect(buying.selections, input.selections);
    },
  );
}
