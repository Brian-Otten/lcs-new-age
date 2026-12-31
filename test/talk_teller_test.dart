import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/creature/creature.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_mode.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/squad.dart';
import 'package:lcs_new_age/items/money.dart';
import 'package:lcs_new_age/justice/crimes.dart';
import 'package:lcs_new_age/location/city.dart';
import 'package:lcs_new_age/location/location_type.dart';
import 'package:lcs_new_age/talk/talk_outside_combat.dart';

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
    final city = City('Seattle', 'SEA', '');
    cities.add(city);
    city.addDistrict('Downtown', '').addSites([SiteType.bank]);
    activeSite = sites.single;
    squads.add(Squad());
    activeSquad = squads.single;
  });

  test(
    'unrecognized keys neither dismiss the teller nor commit a crime',
    () async {
      final input = _Input(['1', 'z', 'c']);
      console = input;
      final speaker = Creature()..squad = activeSquad;
      final teller = Creature();
      expect(await talkToBankTeller(speaker, teller), isFalse);
      expect(input.keys, isEmpty);
      expect(gameState.potentialCrimes, isEmpty);
      expect(teller.isWillingToTalk, isTrue);
    },
  );

  for (final highSecurity in [false, true]) {
    test(
      'a valid note after an invalid choice resolves once (high security: $highSecurity)',
      () async {
        final input = _Input(['z', 'a', ' ', ' ']);
        console = input;
        final speaker = Creature()..squad = activeSquad;
        final teller = Creature();
        activeSite!.highSecurity = highSecurity ? 1 : 0;
        expect(await talkToBankTeller(speaker, teller), isTrue);
        expect(input.keys, isEmpty);
        expect(gameState.potentialCrimes.single.crime, Crime.bankRobbery);
        expect(siteCrime, 30);
        expect(teller.isWillingToTalk, isFalse);
        if (highSecurity) {
          expect(siteAlarm, isTrue);
          expect(encounter, hasLength(4));
          expect(activeSquad!.loot, isEmpty);
        } else {
          expect((activeSquad!.loot.single as Money).stackSize, 5000);
          expect(encounter, isEmpty);
        }
      },
    );
  }
}
