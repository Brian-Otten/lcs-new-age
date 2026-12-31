import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_mode.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/items/clothing.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/talk/talk_outside_combat.dart';

import 'test_support.dart';

class _Input extends Console {
  final keys = [' ', ' ', 'Enter'];
  final shoppers = <Creature>[];

  @override
  Future<String> getkey() async {
    if (keys.length == 1) shoppers.addAll(squad);
    return keys.removeAt(0);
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
    gameState = GameState()..mode = GameMode.site;
    final city = City('Seattle', 'SEA', '');
    cities.add(city);
    city.addDistrict('Downtown', '').addSites([SiteType.warehouse]);
    activeSite = sites.single;
    squads.add(Squad());
    activeSquad = squads.single;
  });

  Creature shopper() => Creature()
    ..name = 'Speaker'
    ..base = activeSite
    ..location = activeSite
    ..equippedClothing = Clothing('CLOTHING_CLOTHES');

  test(
    'visiting an arms dealer in person leaves the actual site name intact',
    () async {
      final input = _Input();
      console = input;
      final speaker = shopper()..squad = activeSquad;
      activeSite!.name = 'The Warehouse';

      await heyINeedAGun(speaker, Creature());

      expect(input.shoppers, [speaker]);
      expect(activeSite!.name, 'The Warehouse');
      expect(squad, [speaker]);
      expect(speaker.location, same(activeSite));
    },
  );

  test('an interrupted shop restores the original squad and status', () async {
    final input = _Input()..keys.removeLast();
    console = input;
    gameState.mode = GameMode.base;
    final original = activeSquad!;
    final selected = shopper()..squad = original;
    activeSquadMember = selected;
    final speaker = shopper();
    await expectLater(heyINeedAGun(speaker, Creature()), throwsRangeError);
    expect(squads, [original]);
    expect(activeSquad, same(original));
    expect(activeSquadMember, same(selected));
    expect(speaker.squadId, isNull);
  });

  for (final selected in [true, false]) {
    test(
      'a lone recruiter shops personally and restores squad selection (selected: $selected)',
      () async {
        final input = _Input();
        console = input;
        gameState.mode = GameMode.base;
        final other = shopper()..squad = activeSquad;
        if (!selected) activeSquad = null;
        final previous = activeSquad;
        final speaker = shopper();
        final seller = Creature()..name = 'Seller';

        await heyINeedAGun(speaker, seller);

        expect(input.shoppers, [speaker]);
        expect(activeSquad, same(previous));
        expect(squads.single.members, [other]);
        expect(speaker.squadId, isNull);
        expect(seller.squadId, isNull);
        expect(seller.location, isNull);
      },
    );
  }
}
