import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/review_mode.dart';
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
  @override
  Future<String> getkey() async => keys.removeAt(0);
}

void main() {
  setUpAll(ensureGameDataLoaded);

  test(
    'a death in squad review counts as one martyr and no enemy kills',
    () async {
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
        SiteType.whiteHouse,
        SiteType.ceoHouse,
      ]);
      Creature member(String name) => Creature()
        ..name = name
        ..align = Alignment.liberal
        ..base = sites.first
        ..location = sites.first;
      final leader = member('Leader');
      final second = member('Second')..hireId = leader.id;
      pool.addAll([leader, second]);
      console = _Input(['b', 'k', 'c', ...List.filled(8, 'Enter')]);
      await reviewMode(ReviewMode.liberals);
      expect(second.alive, isFalse);
      expect(stats.martyrs, 1);
      expect(stats.kills, 0);
    },
  );
}
