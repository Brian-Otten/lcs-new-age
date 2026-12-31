import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/review_mode.dart';
import 'package:lcs_new_age/creature/attributes.dart';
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
    city.addDistrict('Center', '').addSites([
      SiteType.warehouse,
      SiteType.whiteHouse,
      SiteType.ceoHouse,
    ]);
    Creature atBase(String name) => Creature()
      ..name = name
      ..align = Alignment.liberal
      ..base = sites.first
      ..location = sites.first;
    final leader = atBase('Leader');
    leader.rawAttributes[Attribute.heart] = 12;
    leader.rawAttributes[Attribute.wisdom] = 1;
    pool.add(leader);
    pool.add(atBase('Second')..hireId = leader.id);
  });

  for (final choice in ['k', 'r']) {
    test(
      'review refreshes without stale or duplicate entries after $choice',
      () async {
        final input = _Input(['b', choice, 'c', ...List.filled(6, 'Enter')]);
        console = input;
        await reviewMode(ReviewMode.liberals);
        final roster = input.screens.last;
        expect(roster, contains('A - Leader'));
        expect(roster, isNot(contains('B - ')));
        expect(roster, isNot(contains('Second')));
        expect(pool.where((p) => p.isActiveLiberal), hasLength(1));
      },
    );
  }
}
